#pragma once

#include "full_gtao.hpp"

namespace endfield::full_dof {
using namespace reshade::api;
static float enabled = 0.f;
static std::atomic<const char*> status = "Waiting for a supported DoF scene";
static std::atomic<uint64_t> last_active_ms = 0;

struct Texture {
  device* owner;
  resource image = {};
  resource_view srv = {}, rtv = {};
  uint32_t width = 0, height = 0;
  ~Texture() {
    if (rtv.handle) owner->destroy_resource_view(rtv);
    if (srv.handle) owner->destroy_resource_view(srv);
    if (image.handle) owner->destroy_resource(image);
  }
};
struct Pipeline {
  device* owner;
  pipeline shader = {};
  pipeline_layout layout = {}; // Borrowed, including native dynamic CBVs.
  ~Pipeline() { if (shader.handle) owner->destroy_pipeline(shader); }
};
struct __declspec(uuid("a0ecb314-137f-4e16-bd97-7e4471749eb1")) DeviceData {
  std::recursive_mutex mutex;
  std::unordered_map<uint64_t, std::shared_ptr<Texture>> textures;
  std::map<std::pair<uint64_t, uint64_t>, std::shared_ptr<Pipeline>> pipelines;
};
struct Pending {
  std::shared_ptr<Pipeline> pass;
  descriptor_table table = {};
  frame_generation::GraphicsBindings bindings = {.valid = false};
  std::vector<std::shared_ptr<Texture>> targets;
  std::vector<resource> inputs;
  pipeline source_pipeline = {};
  viewport area = {};
  rect clip = {};
  bool ended = false;
};
struct Table { std::shared_ptr<Pipeline> pass; descriptor_table table = {}; };
struct __declspec(uuid("da88967d-1c71-43c6-b891-b84e5642946e")) CommandData {
  std::vector<resource_view> targets;
  bool compatible_targets = false, viewport_known = false, scissor_known = false, in_render_pass = false;
  viewport area = {};
  rect scissor = {};
  std::unordered_map<uint64_t, std::shared_ptr<Texture>> images;
  std::vector<std::shared_ptr<Texture>> retained;
  std::vector<Table> tables;
  size_t used_tables = 0;
  uint32_t width = 0, height = 0;
  Pending pending;
  frame_generation::GraphicsBindings restore = {.valid = false};
};

static frame_generation::GraphicsBindings Bindings(command_list* cmd) {
  const std::lock_guard lock(frame_generation::mutex);
  const auto it = frame_generation::commands.find(cmd->get_native());
  if (it == frame_generation::commands.end() || !it->second.graphics_bindings.valid) return {.valid = false};
  const auto& b = it->second.graphics_bindings;
  return {.layout = b.layout, .batches = {b.batches.begin(), b.batches.begin() + b.batch_count},
          .batch_count = b.batch_count, .valid = true};
}

// A barrier after the native end-render-pass is a safe replay point. A
// next-subpass event is not: it has no intervening outside-pass barrier.
static void OnBarrier(command_list* cmd, uint32_t count, const resource* resources, const resource_usage*, const resource_usage* next) {
  if (full_gtao::internal_work) return;
  auto* s = cmd->get_private_data<CommandData>();
  if (!s || s->in_render_pass) return;
  if (s->pending.pass) {
    auto work = std::move(s->pending); s->pending = {};
    const auto* original = renodx::utils::state::GetBoundPipelineInfo(cmd, pipeline_stage::pixel_shader);
    const auto restore = Bindings(cmd);
    bool inputs_readable = true;
    // ReShade reports barriers after recording them. Do not sample an input
    // which the game has already transitioned for reuse by a later pass.
    for (uint32_t i = 0; i < count; ++i)
      if ((next[i] & resource_usage::shader_resource) == resource_usage::undefined
          && std::find(work.inputs.begin(), work.inputs.end(), resources[i]) != work.inputs.end()) inputs_readable = false;
    if (enabled >= .5f && work.ended && inputs_readable && original && original->pipeline == work.source_pipeline && restore.valid && s->viewport_known && s->scissor_known) {
      full_gtao::internal_work = true;
      const bool forwarding = frame_generation::forwarding; frame_generation::forwarding = true;
      std::vector<render_pass_render_target_desc> rt;
      for (const auto& t : work.targets) {
        // These targets are completely rewritten; initialize on this queue.
        full_gtao::DiscardToWrite(cmd, t->image, true);
        rt.push_back({t->rtv, render_pass_load_op::discard, render_pass_store_op::store});
      }
      cmd->begin_render_pass(static_cast<uint32_t>(rt.size()), rt.data(), nullptr);
      cmd->bind_pipeline(pipeline_stage::all_graphics, work.pass->shader);
      work.bindings.Restore(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), frame_generation::bind_descriptor_sets, VK_PIPELINE_BIND_POINT_GRAPHICS);
      cmd->bind_viewports(0, 1, &work.area);
      cmd->bind_scissor_rects(0, 1, &work.clip);
      cmd->draw(3, 1, 0, 0); // Verified vertex-ID fullscreen triangle in these shader families.
      cmd->end_render_pass();
      for (const auto& t : work.targets) cmd->barrier(t->image, resource_usage::render_target, resource_usage::shader_resource);
      cmd->bind_pipeline(pipeline_stage::all_graphics, original->pipeline);
      restore.Restore(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), frame_generation::bind_descriptor_sets, VK_PIPELINE_BIND_POINT_GRAPHICS);
      cmd->bind_viewports(0, 1, &s->area); cmd->bind_scissor_rects(0, 1, &s->scissor);
      frame_generation::forwarding = forwarding; full_gtao::internal_work = false;
    } else {
      s->images.clear(); status = "Native DoF fallback: render-pass replay unavailable";
    }
  }
}
static void OnBegin(command_list* cmd, uint32_t count, const render_pass_render_target_desc* targets,
                    const render_pass_depth_stencil_desc* depth) {
  if (full_gtao::internal_work || cmd->get_device()->get_api() != device_api::vulkan) return;
  auto* s = cmd->get_private_data<CommandData>();
  if (!s && enabled >= .5f) s = cmd->create_private_data<CommandData>();
  if (!s) return;
  if (s->pending.pass) {
    s->pending = {}; s->images.clear();
    status = "Native DoF fallback: no safe barrier between passes";
  }
  s->in_render_pass = true;
  s->targets.clear();
  s->compatible_targets = count >= 1 && count <= 3 && targets && (!depth || !depth->view.handle);
  if (s->compatible_targets) for (uint32_t i = 0; i < count; ++i) s->targets.push_back(targets[i].view);
}
static void OnEnd(command_list* cmd) {
  if (!full_gtao::internal_work) if (auto* s = cmd->get_private_data<CommandData>()) { s->pending.ended = true; s->in_render_pass = false; }
}
static void OnViewport(command_list* cmd, uint32_t first, uint32_t count, const viewport* areas) {
  if (full_gtao::internal_work || enabled < .5f || first != 0) return;
  auto* s = cmd->get_private_data<CommandData>();
  if (!s) s = cmd->create_private_data<CommandData>();
  s->viewport_known = count == 1 && areas;
  if (s->viewport_known) s->area = areas[0];
}
static void OnScissor(command_list* cmd, uint32_t first, uint32_t count, const rect* clips) {
  if (full_gtao::internal_work || enabled < .5f || first != 0) return;
  auto* s = cmd->get_private_data<CommandData>();
  if (!s) s = cmd->create_private_data<CommandData>();
  s->scissor_known = count == 1 && clips;
  if (s->scissor_known) s->scissor = clips[0];
}

static bool OnDraw(command_list* cmd, uint32_t hash) {
  if (full_gtao::internal_work || enabled < .5f) return true;
  if (cmd->get_device()->get_api() != device_api::vulkan || !frame_generation::installed.load()) {
    status = "Unavailable: requires Vulkan and Frame Gen Support"; return true;
  }
  auto* dev = cmd->get_device(); auto* d = dev->get_private_data<DeviceData>();
  auto* descriptors = dev->get_private_data<full_gtao::DeviceData>();
  auto* s = cmd->get_private_data<CommandData>();
  if (!s || !d || !descriptors || !s->compatible_targets || !s->viewport_known || !s->scissor_known) return true;
  const auto vertex = renodx::utils::state::GetCurrentShaderHash(cmd, pipeline_stage::vertex_shader);
  if (vertex != 0x0065C7A4u) { s->images.clear(); status = "Native DoF fallback: fullscreen vertex shader unsupported"; return true; }
  const bool split = hash == 0xAD355C5Du || hash == 0x90ACB85Fu;
  const bool apply = hash == 0xFC688838u || hash == 0x9E863264u;
  if (split) s->images.clear();
  else if (s->images.empty()) return true;
  if (s->pending.pass) { s->pending = {}; s->images.clear(); status = "Native DoF fallback: multiple draws in one pass"; return true; }
  const auto tables = renodx::utils::state::CopyBoundDescriptorTables(cmd, renodx::utils::state::PipelineBindPoint::GRAPHICS);
  const auto* original = renodx::utils::state::GetBoundPipelineInfo(cmd, pipeline_stage::pixel_shader);
  const auto bindings = Bindings(cmd);
  if (!original || !tables || !tables->tables.has(3) || !bindings.valid
      || tables->layout.handle != reinterpret_cast<uint64_t>(bindings.layout)) {
    s->images.clear(); status = "Native DoF fallback: native descriptor layout unavailable"; return true;
  }
  const std::lock_guard lock(d->mutex);
  const std::lock_guard descriptor_lock(descriptors->mutex);
  std::vector<descriptor_table_copy> copies;
  std::vector<std::pair<uint32_t, resource_view>> inputs;
  renodx::utils::pipeline_layout::GetPipelineLayoutData(tables->layout, [&](const auto* layout) {
    if (layout->params.size() <= 3 || layout->params[3].type != pipeline_layout_param_type::descriptor_table) return;
    const auto& t = layout->params[3].descriptor_table;
    for (uint32_t i = 0; i < t.count; ++i) {
      const auto& r = t.ranges[i];
      if (r.count != 1) { copies.clear(); inputs.clear(); return; }
      copies.push_back({tables->tables.get(3), r.binding, 0, {}, r.binding, 0, 1});
      if (r.type != descriptor_type::texture_shader_resource_view) continue;
      descriptor_heap heap = {}; uint32_t offset = 0;
      dev->get_descriptor_heap_offset(tables->tables.get(3), r.binding, 0, &heap, &offset);
      const auto it = descriptors->descriptors.find({heap.handle, offset});
      if (it != descriptors->descriptors.end()) inputs.push_back({r.binding, it->second.view});
    }
  });
  if (copies.empty() || inputs.empty()) { s->images.clear(); status = "Native DoF fallback: input descriptors unavailable"; return true; }
  if (split) {
    const auto color = std::find_if(inputs.begin(), inputs.end(), [](const auto& v) { return v.first == 3; });
    if (color == inputs.end()) return true;
    const auto desc = dev->get_resource_desc(dev->get_resource_from_view(color->second));
    if (desc.type != resource_type::texture_2d || desc.texture.samples != 1 || desc.texture.width < 32 || desc.texture.height < 32) return true;
    s->width = desc.texture.width; s->height = desc.texture.height;
  }
  size_t replaced = 0;
  for (auto& [slot, view] : inputs) {
    const auto res = dev->get_resource_from_view(view);
    if (const auto it = s->images.find(res.handle); it != s->images.end()) { view = it->second->srv; ++replaced; }
  }
  const size_t required = split ? 0u : apply ? 1u : hash == 0xAFFF0E94u ? 2u
      : (hash == 0xF99F7ADCu || hash == 0x4DE271E2u || hash == 0xDC0F333Du || hash == 0xC7DED937u
         || hash == 0x1BEEE39Cu || hash == 0xA1A223DCu) ? 3u : 1u;
  if (replaced < required) { s->images.clear(); status = "Native DoF fallback: incomplete blur chain"; return true; }
  full_gtao::internal_work = true;
  const bool forwarding = frame_generation::forwarding; frame_generation::forwarding = true;
  bool ok = false;
  do {
    auto& pass = d->pipelines[{tables->layout.handle, original->pipeline.handle}];
    if (!pass) {
      auto candidate = std::make_shared<Pipeline>(); candidate->owner = dev; candidate->layout = tables->layout;
      pipeline_subobject* subs = nullptr;
      uint32_t count = 0;
      renodx::utils::pipeline::GetPipelineInfo(original->pipeline, [&](const auto& info) {
        if (info.details.destroyed) return;
        count = static_cast<uint32_t>(info.details.subobjects.size());
        if (count) subs = renodx::utils::pipeline::ClonePipelineSubObjects(info.details.subobjects.data(), count);
      });
      // Creation raises pipeline callbacks: never do it under the metadata lock.
      bool valid = subs != nullptr;
      for (uint32_t i = 0; valid && i < count; ++i) {
        if (subs[i].type == pipeline_subobject_type::input_layout && subs[i].count != 0) valid = false;
        if (subs[i].type == pipeline_subobject_type::render_target_formats) {
          if (subs[i].count != s->targets.size()) valid = false;
          else for (uint32_t j = 0; j < subs[i].count; ++j)
            static_cast<format*>(subs[i].data)[j] = dev->get_resource_view_desc(s->targets[j]).format;
        }
        if (subs[i].type == pipeline_subobject_type::blend_state && !apply) {
          const auto* blend = static_cast<const blend_desc*>(subs[i].data);
          for (size_t j = 0; j < s->targets.size(); ++j) if (blend->blend_enable[j]) valid = false;
        }
      }
      if (valid) valid = dev->create_pipeline(candidate->layout, count, subs, &candidate->shader);
      if (subs) renodx::utils::pipeline::DestroyPipelineSubobjects(subs, count);
      if (!valid) { status = "Native DoF fallback: fullscreen pipeline unsupported"; break; }
      pass = candidate;
    }
    const size_t index = s->used_tables++;
    if (index >= s->tables.size()) s->tables.push_back({});
    auto& table = s->tables[index];
    if (table.pass != pass) {
      if (table.table.handle) dev->free_descriptor_table(table.table);
      table = {pass, {}};
    }
    if (!table.table.handle && !dev->allocate_descriptor_table(pass->layout, 3, &table.table)) { status = "Native DoF fallback: descriptor allocation failed"; break; }
    for (auto& copy : copies) copy.dest_table = table.table;
    dev->copy_descriptor_tables(static_cast<uint32_t>(copies.size()), copies.data());
    for (const auto& [slot, view] : inputs) {
      const descriptor_table_update update{table.table, slot, 0, 1, descriptor_type::texture_shader_resource_view, &view};
      dev->update_descriptor_tables(1, &update);
    }
    auto rebound = bindings;
    bool replaced_set = false;
    for (size_t i = 0; i < rebound.batch_count; ++i) {
      auto& batch = rebound.batches[i];
      if (batch.first <= 3 && batch.first + batch.sets.size() > 3) {
        batch.sets[3 - batch.first] = reinterpret_cast<VkDescriptorSet>(table.table.handle);
        replaced_set = true;
      }
    }
    if (!replaced_set) { status = "Native DoF fallback: descriptor bind batch unavailable"; break; }
    if (apply) {
      // The final native pass already covers the scene. Only replace its blur input.
      s->restore = bindings;
      rebound.Restore(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), frame_generation::bind_descriptor_sets, VK_PIPELINE_BIND_POINT_GRAPHICS);
      status = "Full internal-resolution DoF chain active";
      last_active_ms = GetTickCount64();
      ok = true; break;
    }
    Pending pending; pending.pass = pass; pending.table = table.table; pending.bindings = std::move(rebound);
    pending.source_pipeline = original->pipeline;
    for (const auto& [slot, view] : inputs) pending.inputs.push_back(dev->get_resource_from_view(view));
    for (const auto view : s->targets) {
      const auto res = dev->get_resource_from_view(view); const auto desc = dev->get_resource_desc(res);
      if (desc.type != resource_type::texture_2d || desc.texture.samples != 1 || desc.texture.levels != 1 || desc.texture.depth_or_layers != 1
          || desc.texture.width > s->width || desc.texture.height > s->height
          || desc.texture.width * 2 + 1 < s->width || desc.texture.height * 2 + 1 < s->height) break;
      auto& t = d->textures[res.handle];
      if (!t || t->width != s->width || t->height != s->height) {
        auto texture = std::make_shared<Texture>(); texture->owner = dev; texture->width = s->width; texture->height = s->height;
        const resource_desc target(s->width, s->height, 1, 1, desc.texture.format, 1, memory_heap::gpu_only, resource_usage::render_target | resource_usage::shader_resource);
        if (!dev->create_resource(target, nullptr, resource_usage::undefined, &texture->image)
            || !dev->create_resource_view(texture->image, resource_usage::shader_resource, resource_view_desc(desc.texture.format), &texture->srv)
            || !dev->create_resource_view(texture->image, resource_usage::render_target, resource_view_desc(desc.texture.format), &texture->rtv)) break;
        t = texture;
      }
      pending.targets.push_back(t); s->retained.push_back(t); s->images[res.handle] = t;
    }
    if (pending.targets.size() != s->targets.size()) { status = "Native DoF fallback: blur targets unsupported"; break; }
    const auto desc = dev->get_resource_desc(dev->get_resource_from_view(s->targets[0]));
    pending.area = s->area;
    const float sx = float(s->width) / desc.texture.width, sy = float(s->height) / desc.texture.height;
    pending.area.x *= sx; pending.area.width *= sx; pending.area.y *= sy; pending.area.height *= sy;
    pending.clip = {
        static_cast<int32_t>(std::floor(std::clamp(s->scissor.left, 0, int(desc.texture.width)) * sx)),
        static_cast<int32_t>(std::floor(std::clamp(s->scissor.top, 0, int(desc.texture.height)) * sy)),
        static_cast<int32_t>(std::ceil(std::clamp(s->scissor.right, 0, int(desc.texture.width)) * sx)),
        static_cast<int32_t>(std::ceil(std::clamp(s->scissor.bottom, 0, int(desc.texture.height)) * sy))};
    s->pending = std::move(pending); ok = true;
  } while (false);
  frame_generation::forwarding = forwarding; full_gtao::internal_work = false;
  if (!ok) { s->pending = {}; s->images.clear(); }
  return true; // Keep native intermediates valid for fallback.
}
static void OnDrawn(command_list* cmd) {
  auto* s = cmd->get_private_data<CommandData>();
  if (!s || !s->restore.valid) return;
  const bool forwarding = frame_generation::forwarding; frame_generation::forwarding = true;
  s->restore.Restore(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), frame_generation::bind_descriptor_sets, VK_PIPELINE_BIND_POINT_GRAPHICS);
  frame_generation::forwarding = forwarding; s->restore.valid = false;
}
static void OnInit(device* dev) { if (dev->get_api() == device_api::vulkan) dev->create_private_data<DeviceData>(); }
static void OnReset(command_list* cmd) {
  if (auto* s = cmd->get_private_data<CommandData>()) {
    s->pending = {}; s->restore.valid = false; s->images.clear(); s->retained.clear(); s->used_tables = 0;
    s->viewport_known = s->scissor_known = s->compatible_targets = s->in_render_pass = false;
  }
}
static void OnDestroyCommand(command_list* cmd) {
  if (auto* s = cmd->get_private_data<CommandData>()) {
    for (const auto& t : s->tables) if (t.table.handle) cmd->get_device()->free_descriptor_table(t.table);
    cmd->destroy_private_data<CommandData>();
  }
}
static void OnDestroyResource(device* dev, resource res) {
  if (full_gtao::internal_work) return;
  if (auto* d = dev->get_private_data<DeviceData>()) { const std::lock_guard lock(d->mutex); full_gtao::internal_work = true; d->textures.erase(res.handle); full_gtao::internal_work = false; }
}
static void OnDestroyPipeline(device* dev, pipeline p) {
  if (full_gtao::internal_work) return;
  if (auto* d = dev->get_private_data<DeviceData>()) {
    const std::lock_guard lock(d->mutex);
    full_gtao::internal_work = true;
    std::erase_if(d->pipelines, [p](const auto& entry) { return entry.first.second == p.handle; });
    full_gtao::internal_work = false;
  }
}
static void OnDestroyLayout(device* dev, pipeline_layout layout) {
  if (full_gtao::internal_work) return;
  if (auto* d = dev->get_private_data<DeviceData>()) {
    const std::lock_guard lock(d->mutex);
    full_gtao::internal_work = true;
    std::erase_if(d->pipelines, [layout](const auto& entry) { return entry.first.first == layout.handle; });
    full_gtao::internal_work = false;
  }
}
static void OnDestroyDevice(device* dev) {
  if (!dev->get_private_data<DeviceData>()) return;
  full_gtao::internal_work = true; dev->destroy_private_data<DeviceData>(); full_gtao::internal_work = false;
}
static void Use(DWORD reason) {
#define DOF_EVENT(event, callback) \
  if (reason == DLL_PROCESS_ATTACH) reshade::register_event<reshade::addon_event::event>(callback); \
  else if (reason == DLL_PROCESS_DETACH) reshade::unregister_event<reshade::addon_event::event>(callback)
  DOF_EVENT(init_device, OnInit); DOF_EVENT(destroy_device, OnDestroyDevice);
  DOF_EVENT(barrier, OnBarrier);
  DOF_EVENT(begin_render_pass, OnBegin); DOF_EVENT(end_render_pass, OnEnd);
  DOF_EVENT(bind_viewports, OnViewport); DOF_EVENT(bind_scissor_rects, OnScissor);
  DOF_EVENT(reset_command_list, OnReset); DOF_EVENT(destroy_command_list, OnDestroyCommand);
  DOF_EVENT(destroy_resource, OnDestroyResource); DOF_EVENT(destroy_pipeline, OnDestroyPipeline);
  DOF_EVENT(destroy_pipeline_layout, OnDestroyLayout);
#undef DOF_EVENT
}
} // namespace endfield::full_dof
