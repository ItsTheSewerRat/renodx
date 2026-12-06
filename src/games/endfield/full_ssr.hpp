#pragma once

#include "full_gtao.hpp"

namespace endfield::full_ssr {
using namespace reshade::api;
static float enabled = 0.f;
static std::atomic<const char*> status = "Waiting for SSR passes";
static std::atomic<uint64_t> last_active_ms = 0;

struct __declspec(uuid("5f50859a-7406-433c-a2d9-09aef066c9d9")) CommandData {
  std::unordered_map<uint64_t, resource_view> depth_sources;
  std::unordered_map<uint64_t, std::shared_ptr<full_gtao::Texture>> images;
  uint32_t width = 0, height = 0, stage = 0;
};

// Shares the established GTAO descriptor tracker, pipeline retirement and
// command-buffer lifetime management. These images never alias GTAO images.
static bool OnPass(command_list* cmd, uint32_t hash) {
  if (full_gtao::internal_work || enabled < .5f) return true;
  auto* dev = cmd->get_device();
  if (dev->get_api() != device_api::vulkan || !frame_generation::installed.load()) {
    status = "Unavailable: requires Vulkan and Frame Gen Support";
    return true;
  }
  auto* data = dev->get_private_data<full_gtao::DeviceData>();
  if (!data) return true;
  auto* state = cmd->get_private_data<CommandData>();
  if (!state) state = cmd->create_private_data<CommandData>();
  auto* pool = cmd->get_private_data<full_gtao::CommandData>();
  if (!pool) pool = cmd->create_private_data<full_gtao::CommandData>();
  const bool prepare = hash == 0x9579B7EEu || hash == 0x2A79586Au;
  const bool trace = hash == 0xDF77B714u;
  const bool gather = hash == 0x09411DC1u;
  const bool denoise = hash == 0x6DABE597u;
  const bool resolve = hash == 0x102BAE1Fu;
  if (prepare) { state->images.clear(); state->stage = 0; }
  if ((trace && state->stage != 1) || (gather && state->stage != 2)
      || (denoise && state->stage != 3) || (resolve && state->stage != 4)) return true;

  const auto tables = renodx::utils::state::CopyBoundDescriptorTables(cmd, renodx::utils::state::PipelineBindPoint::COMPUTE);
  const auto* original = renodx::utils::state::GetBoundPipelineInfo(cmd, pipeline_stage::compute_shader);
  if (!tables || !tables->tables.has(0) || !tables->tables.has(1) || !original) {
    status = "Native SSR fallback: descriptor bindings unavailable"; state->stage = 0; return true;
  }
  frame_generation::GraphicsBindings bindings = {.valid = false};
  {
    const std::lock_guard binding_lock(frame_generation::mutex);
    const auto it = frame_generation::commands.find(cmd->get_native());
    if (it != frame_generation::commands.end() && it->second.compute_bindings.valid) {
      const auto& b = it->second.compute_bindings;
      bindings = {.layout = b.layout, .batches = {b.batches.begin(), b.batches.begin() + b.batch_count},
                  .batch_count = b.batch_count, .valid = true};
    }
  }
  if (!bindings.valid || !frame_generation::bind_descriptor_sets
      || tables->layout.handle != reinterpret_cast<uint64_t>(bindings.layout)) {
    status = "Native SSR fallback: native layout unavailable"; state->stage = 0; return true;
  }

  const std::lock_guard lock(data->mutex);
  std::array<full_gtao::Descriptor, 18> source = {};
  const uint32_t slots = hash == 0x940B4A4Cu ? 3 : prepare ? (hash == 0x2A79586Au ? 18 : 11)
                                  : trace ? 9 : gather ? 5 : 6;
  for (uint32_t slot = 0; slot < slots; ++slot) {
    descriptor_heap heap = {}; uint32_t offset = 0;
    dev->get_descriptor_heap_offset(tables->tables.get(0), slot, 0, &heap, &offset);
    if (const auto it = data->descriptors.find({heap.handle, offset}); it != data->descriptors.end()) source[slot] = it->second;
  }
  if (hash == 0x940B4A4Cu) {
    // This is the game's merged opaque/water depth, before downsampling.
    if (source[1].view.handle && source[2].view.handle)
      state->depth_sources[dev->get_resource_from_view(source[2].view).handle] = source[1].view;
    return true;
  }
  std::array<resource_view, 18> views = {};
  std::vector<std::shared_ptr<full_gtao::Texture>> written;
  if (prepare) {
    const auto desc = dev->get_resource_desc(dev->get_resource_from_view(source[5].view));
    if (desc.type != resource_type::texture_2d || desc.texture.samples != 1 || desc.texture.width < 32 || desc.texture.height < 32) {
      status = "Native SSR fallback: scene dimensions unavailable"; return true;
    }
    state->width = desc.texture.width; state->height = desc.texture.height;
  }
  const uint32_t outputs = prepare || trace ? 3u : 1u;
  bool ok = false;
  full_gtao::internal_work = true;
  const bool forwarding = frame_generation::forwarding;
  frame_generation::forwarding = true;
  do {
    for (uint32_t slot = 0; slot < slots; ++slot) {
      if (!source[slot].view.handle) continue;
      const auto res = dev->get_resource_from_view(source[slot].view);
      views[slot] = source[slot].view;
      if (slot < outputs && (prepare || trace)) {
        const auto desc = dev->get_resource_desc(res);
        const auto expected = prepare ? (slot == 2 ? format::r10g10b10a2_unorm : format::r8_unorm)
                                      : (slot == 2 ? format::r8_unorm : format::r16g16_unorm);
        if (desc.texture.format != expected || desc.texture.levels != 1) { views[slot] = {}; break; }
        auto texture = full_gtao::GetTexture(dev, data, res, state->width, state->height);
        if (!texture) { views[slot] = {}; break; }
        // The trace updates the exact confidence image initialized by preparation.
        if (trace && slot == 2 && !state->images.contains(res.handle)) { views[slot] = {}; break; }
        state->images[res.handle] = texture;
        pool->retained.push_back(texture);
        views[slot] = texture->uavs[0]; written.push_back(texture);
      } else if (slot >= outputs) {
        if (const auto it = state->images.find(res.handle); it != state->images.end()) views[slot] = it->second->srv;
        // Both shaders sample mip zero; use full merged depth, including water.
        if ((prepare && slot == 6) || (trace && slot == 4)) {
          const auto it = state->depth_sources.find(res.handle);
          views[slot] = it == state->depth_sources.end() ? resource_view{} : it->second;
        }
      }
    }
    const uint32_t required = prepare ? 3u : trace ? 3u : 1u;
    if (std::any_of(views.begin(), views.begin() + required, [](auto v) { return !v.handle; })
        || (prepare && !views[6].handle) || (trace && (!views[4].handle || !views[6].handle || !views[7].handle))) {
      status = "Native SSR fallback: full-resolution inputs unavailable"; break;
    }
    if (!prepare && !trace) {
      const uint32_t input = gather ? 2 : denoise ? 3 : 1;
      if (!state->images.contains(dev->get_resource_from_view(source[input].view).handle)) {
        status = "Native SSR fallback: incomplete trace chain"; break;
      }
      const auto desc = dev->get_resource_desc(dev->get_resource_from_view(views[0]));
      if (desc.texture.width != state->width || desc.texture.height != state->height) {
        status = "Native SSR fallback: output dimensions differ"; break;
      }
    }
    auto& pass = data->passes[{tables->layout.handle, hash}];
    std::vector<descriptor_table_copy> copies;
    renodx::utils::pipeline_layout::GetPipelineLayoutData(tables->layout, [&](const auto* layout) {
      if (layout->params.empty() || layout->params[0].type != pipeline_layout_param_type::descriptor_table) return;
      const auto& table = layout->params[0].descriptor_table;
      for (uint32_t i = 0; i < table.count; ++i) {
        const auto& r = table.ranges[i];
        if (r.count == 0 || r.count > 64) { copies.clear(); return; }
        copies.push_back({tables->tables.get(0), r.binding, 0, {}, r.binding, 0, r.count});
      }
      if (pass.shader.handle) return;
      pass.push_stages = {};
      for (uint32_t i = 0; i < layout->params.size(); ++i) {
        if (layout->params[i].type != pipeline_layout_param_type::push_constants) continue;
        const auto& r = layout->params[i].push_constants;
        if (!r.count || r.binding >= sizeof(ShaderInjectData) / 4) continue;
        if (r.binding != 0 || r.count < sizeof(ShaderInjectData) / 4) { pass.push_stages = {}; return; }
        pass.push_stages |= r.visibility;
        if ((r.visibility & shader_stage::compute) != shader_stage{}) pass.push_index = i;
      }
    });
    if (copies.empty() || ((!prepare && !gather) && (pass.push_stages & shader_stage::compute) == shader_stage{})) {
      status = "Native SSR fallback: descriptor layout unsupported"; break;
    }
    if (!pass.shader.handle) {
      std::span<const uint8_t> code;
      if (prepare) code = hash == 0x9579B7EEu ? std::span<const uint8_t>(__ssr_full_prepare_basic) : std::span<const uint8_t>(__ssr_full_prepare_weather);
      else if (trace) code = __ssr_full_trace;
      else if (gather) code = __ssr_full_gather;
      else if (denoise) code = __ssr_full_denoise;
      else code = __ssr_full_resolve;
      status = "Preparing full-resolution SSR pipeline";
      pass.layout = tables->layout;
      shader_desc shader = {.code = code.data(), .code_size = code.size(), .entry_point = "main"};
      const pipeline_subobject sub = {pipeline_subobject_type::compute_shader, 1, &shader};
      if (!dev->create_pipeline(pass.layout, 1, &sub, &pass.shader)) {
        status = "Native SSR fallback: pipeline creation failed"; break;
      }
      renodx::utils::log::i("Endfield SSR: full-resolution pipeline ready for ", renodx::utils::log::AsHex(hash),
                            " at ", state->width, "x", state->height);
    }
    const size_t index = pool->used_tables++;
    if (index >= pool->tables.size()) pool->tables.push_back({});
    auto& table = pool->tables[index];
    if (table.shader != pass.shader) {
      if (table.table.handle) dev->free_descriptor_table(table.table);
      table = {pass.layout, {}, pass.shader};
    }
    if (!table.table.handle && !dev->allocate_descriptor_table(pass.layout, 0, &table.table)) {
      status = "Native SSR fallback: descriptor allocation failed"; break;
    }
    for (auto& copy : copies) copy.dest_table = table.table;
    dev->copy_descriptor_tables(static_cast<uint32_t>(copies.size()), copies.data());
    std::vector<descriptor_table_update> updates;
    for (uint32_t slot = 0; slot < slots; ++slot)
      if (views[slot].handle && views[slot] != source[slot].view)
        updates.push_back({table.table, slot, 0, 1, slot < outputs ? descriptor_type::texture_unordered_access_view : descriptor_type::texture_shader_resource_view, &views[slot]});
    dev->update_descriptor_tables(static_cast<uint32_t>(updates.size()), updates.data());
    // Allocation must not submit an initial transition to ReShade's immediate
    // queue while the game's render thread is still recording. Initialize on
    // this command buffer; only trace confidence preserves preparation's data.
    for (size_t i = 0; i < written.size(); ++i) {
      if (trace && i == 2) cmd->barrier(written[i]->image, resource_usage::shader_resource, resource_usage::unordered_access);
      else full_gtao::DiscardToWrite(cmd, written[i]->image, false);
    }
    bindings.Restore(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), frame_generation::bind_descriptor_sets, VK_PIPELINE_BIND_POINT_COMPUTE);
    cmd->bind_pipeline(pipeline_stage::compute_shader, pass.shader);
    cmd->bind_descriptor_tables(shader_stage::compute, pass.layout, 0, 1, &table.table);
    if (!prepare && !gather) cmd->push_constants(pass.push_stages, pass.layout, pass.push_index, 0, sizeof(ShaderInjectData) / 4, full_gtao::settings);
    cmd->dispatch((state->width + 7) / 8, (state->height + 7) / 8, 1);
    for (const auto& t : written) cmd->barrier(t->image, resource_usage::unordered_access, resource_usage::shader_resource);
    ok = true;
  } while (false);
  cmd->bind_pipeline(pipeline_stage::compute_shader, original->pipeline);
  bindings.Restore(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), frame_generation::bind_descriptor_sets, VK_PIPELINE_BIND_POINT_COMPUTE);
  frame_generation::forwarding = forwarding;
  full_gtao::internal_work = false;
  if (!ok) { state->stage = 0; return true; }
  ++state->stage;
  if (resolve) { status = "Full internal-resolution SSR tracing active"; last_active_ms = GetTickCount64(); }
  // Keep the native half-resolution coverage/roughness chain valid. The color
  // gather, temporal color history and final resolve are already full size.
  return prepare || trace;
}
static void OnReset(command_list* cmd) {
  if (auto* s = cmd->get_private_data<CommandData>()) { s->depth_sources.clear(); s->images.clear(); s->stage = 0; }
}
static void OnDestroy(command_list* cmd) { cmd->destroy_private_data<CommandData>(); }
static void Use(DWORD reason) {
#define SSR_EVENT(event, callback) \
  if (reason == DLL_PROCESS_ATTACH) reshade::register_event<reshade::addon_event::event>(callback); \
  else if (reason == DLL_PROCESS_DETACH) reshade::unregister_event<reshade::addon_event::event>(callback)
  SSR_EVENT(reset_command_list, OnReset);
  SSR_EVENT(destroy_command_list, OnDestroy);
#undef SSR_EVENT
}
} // namespace endfield::full_ssr
