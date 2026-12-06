#pragma once

#include <map>
#include <memory>
#include <mutex>
#include <unordered_map>
#include <vector>
#include <embed/shaders.h>
#include "../../utils/state.hpp"
#include "../../utils/pipeline_layout.hpp"
#include "frame_generation.hpp"
#include "shared.h"

namespace endfield::full_gtao {
using namespace reshade::api;
static float enabled = 0.f;
static ShaderInjectData* settings = nullptr;
static thread_local bool internal_work = false;
static std::atomic<const char*> status = "Native resolution";
static std::atomic<uint64_t> last_active_ms = 0;

struct Texture {
  device* owner;
  resource image = {};
  resource_view srv = {};
  std::vector<resource_view> uavs;
  uint32_t width = 0, height = 0;
  uint64_t epoch = 0;
  ~Texture() {
    for (auto v : uavs) if (v.handle) owner->destroy_resource_view(v);
    if (srv.handle) owner->destroy_resource_view(srv);
    if (image.handle) owner->destroy_resource(image);
  }
};
struct Pass {
  // Borrow the game's actual augmented layout, including dynamic CBV bindings.
  // Recreating it from ReShade's generic ranges loses Vulkan descriptor types.
  pipeline_layout layout = {};
  pipeline shader = {};
  uint32_t push_index = 0;
  shader_stage push_stages = {};
};
struct Descriptor { resource_view view = {}; sampler sample = {}; };
struct __declspec(uuid("a0dc073e-d28a-4547-b064-2dba1d55d506")) DeviceData {
  std::recursive_mutex mutex;
  std::map<std::pair<uint64_t, uint32_t>, Descriptor> descriptors;
  std::unordered_map<uint64_t, std::shared_ptr<Texture>> textures;
  std::map<std::pair<uint64_t, uint32_t>, Pass> passes;
  std::vector<Pass> retired_passes;
  uint64_t epoch = 1;
  bool was_enabled = false;
  bool reported = false;
  std::array<const char*, 6> last_failure = {};
};
struct Table { pipeline_layout layout; descriptor_table table; pipeline shader; };
struct __declspec(uuid("de4ff164-2efc-42ea-9332-70e966432b8d")) CommandData {
  std::vector<Table> tables;
  size_t used_tables = 0;
  std::vector<std::shared_ptr<Texture>> retained;
  std::unordered_map<uint64_t, std::shared_ptr<Texture>> current;
  uint32_t width = 0, height = 0, stage = 0;
  bool failed = false;
};

static bool Fallback(DeviceData* data, CommandData* command, uint32_t phase, const char* reason) {
  command->stage = 0;
  command->failed = true;
  status = reason;
  const std::lock_guard lock(data->mutex);
  if (data->last_failure[phase] != reason) {
    data->last_failure[phase] = reason;
    static constexpr const char* names[] = {"depth preparation", "AO", "temporal", "blur 1", "blur 2", "resolve"};
    reshade::log::message(reshade::log::level::warning,
        (std::string("Endfield GTAO: ") + names[phase] + ": " + reason).c_str());
  }
  return true;
}

static bool OnUpdate(device* dev, uint32_t count, const descriptor_table_update* updates) {
  if (internal_work) return false;
  auto* data = dev->get_private_data<DeviceData>();
  if (!data) return false;
  const std::lock_guard lock(data->mutex);
  for (uint32_t i = 0; i < count; ++i) {
    const auto& u = updates[i];
    descriptor_heap heap = {}; uint32_t offset = 0;
    dev->get_descriptor_heap_offset(u.table, u.binding, u.array_offset, &heap, &offset);
    if (!heap.handle || !u.descriptors) continue;
    for (uint32_t j = 0; j < u.count; ++j) {
      Descriptor d;
      if (u.type == descriptor_type::texture_shader_resource_view || u.type == descriptor_type::texture_unordered_access_view)
        d.view = static_cast<const resource_view*>(u.descriptors)[j];
      else if (u.type == descriptor_type::sampler) d.sample = static_cast<const sampler*>(u.descriptors)[j];
      else if (u.type == descriptor_type::sampler_with_resource_view) {
        d.view = static_cast<const sampler_with_resource_view*>(u.descriptors)[j].view;
        d.sample = static_cast<const sampler_with_resource_view*>(u.descriptors)[j].sampler;
      }
      if (d.view.handle || d.sample.handle) data->descriptors[{heap.handle, offset + j}] = d;
      else data->descriptors.erase({heap.handle, offset + j});
    }
  }
  return false;
}
static bool OnCopy(device* dev, uint32_t count, const descriptor_table_copy* copies) {
  if (internal_work) return false;
  auto* data = dev->get_private_data<DeviceData>(); if (!data) return false;
  const std::lock_guard lock(data->mutex);
  for (uint32_t i = 0; i < count; ++i) {
    const auto& c = copies[i];
    descriptor_heap src = {}, dst = {}; uint32_t a = 0, b = 0;
    dev->get_descriptor_heap_offset(c.source_table, c.source_binding, c.source_array_offset, &src, &a);
    dev->get_descriptor_heap_offset(c.dest_table, c.dest_binding, c.dest_array_offset, &dst, &b);
    if (!src.handle || !dst.handle) continue;
    for (uint32_t j = 0; j < c.count; ++j) {
      const auto it = data->descriptors.find({src.handle, a + j});
      if (it != data->descriptors.end()) data->descriptors[{dst.handle, b + j}] = it->second;
      else data->descriptors.erase({dst.handle, b + j});
    }
  }
  return false;
}

static std::shared_ptr<Texture> GetTexture(device* dev, DeviceData* data, resource original, uint32_t w, uint32_t h) {
  auto it = data->textures.find(original.handle);
  if (it != data->textures.end() && it->second->width == w && it->second->height == h) return it->second;
  const auto native = dev->get_resource_desc(original);
  if (native.type != resource_type::texture_2d || native.texture.samples != 1 || native.texture.depth_or_layers != 1
      || native.texture.levels > 5 || native.texture.levels == 0) return {};
  auto t = std::make_shared<Texture>(); t->owner = dev; t->width = w; t->height = h;
  const resource_desc desc(w, h, 1, native.texture.levels, native.texture.format, 1, memory_heap::gpu_only,
                            resource_usage::shader_resource | resource_usage::unordered_access);
  if (!dev->create_resource(desc, nullptr, resource_usage::undefined, &t->image)
      || !dev->create_resource_view(t->image, resource_usage::shader_resource,
          resource_view_desc(resource_view_type::texture_2d, native.texture.format, 0, native.texture.levels, 0, 1), &t->srv)) return {};
  t->uavs.resize(native.texture.levels);
  for (uint32_t mip = 0; mip < native.texture.levels; ++mip)
    if (!dev->create_resource_view(t->image, resource_usage::unordered_access,
          resource_view_desc(resource_view_type::texture_2d, native.texture.format, mip, 1, 0, 1), &t->uavs[mip])) return {};
  data->textures[original.handle] = t;
  return t;
}

// Discarding contents does not remove synchronization with earlier readers.
// This also initializes newly allocated UNDEFINED images on the recording queue,
// without ReShade's immediate-queue submission or a CPU-side fence wait.
static void DiscardToWrite(command_list* cmd, resource image, bool color_attachment) {
  const VkImageMemoryBarrier barrier{
      .sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER,
      .srcAccessMask = VK_ACCESS_MEMORY_READ_BIT | VK_ACCESS_MEMORY_WRITE_BIT,
      .dstAccessMask = static_cast<VkAccessFlags>(color_attachment ? VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT : VK_ACCESS_SHADER_READ_BIT | VK_ACCESS_SHADER_WRITE_BIT),
      .oldLayout = VK_IMAGE_LAYOUT_UNDEFINED,
      .newLayout = color_attachment ? VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL : VK_IMAGE_LAYOUT_GENERAL,
      .srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
      .dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED,
      .image = reinterpret_cast<VkImage>(image.handle),
      .subresourceRange = {VK_IMAGE_ASPECT_COLOR_BIT, 0, VK_REMAINING_MIP_LEVELS, 0, 1}};
  frame_generation::pipeline_barrier(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), VK_PIPELINE_STAGE_ALL_COMMANDS_BIT,
      color_attachment ? VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT : VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,
      0, 0, nullptr, 0, nullptr, 1, &barrier);
}

// Only the captured Vulkan sequence is intercepted. The native half-resolution
// chain stays valid as a fallback until the full-resolution final resolve succeeds.
static bool OnPass(command_list* cmd, uint32_t phase, bool depth_normals = false) {
  if (internal_work || enabled < .5f || !settings) return true;
  if (settings->disable_game_ao >= .5f) { status = "AO disabled"; return true; }
  if (cmd->get_device()->get_api() != device_api::vulkan || !frame_generation::installed.load()) {
    status = "Unavailable: requires Vulkan and Frame Gen Support";
    return true;
  }
  auto* dev = cmd->get_device(); auto* data = dev->get_private_data<DeviceData>(); if (!data) return true;
  auto* command = cmd->get_private_data<CommandData>();
  if (!command) command = cmd->create_private_data<CommandData>();
  if (phase == 0) { command->stage = 0; command->failed = false; command->current.clear(); }
  else if (command->stage != phase) {
    // Keep the initiating failure visible instead of hiding it with later misses.
    if (command->failed) return true;
    return Fallback(data, command, phase, "Native GTAO fallback: incomplete chain");
  }
  const auto tables = renodx::utils::state::CopyBoundDescriptorTables(cmd, renodx::utils::state::PipelineBindPoint::COMPUTE);
  const auto* original = renodx::utils::state::GetBoundPipelineInfo(cmd, pipeline_stage::compute_shader);
  frame_generation::GraphicsBindings bindings = {.valid = false};
  {
    const std::lock_guard lock(frame_generation::mutex);
    const auto it = frame_generation::commands.find(cmd->get_native());
    if (it != frame_generation::commands.end() && it->second.compute_bindings.valid) {
      const auto& source = it->second.compute_bindings;
      bindings = {.layout = source.layout, .batches = {source.batches.begin(), source.batches.begin() + source.batch_count},
                  .batch_count = source.batch_count, .valid = true};
    }
  }
  if (!bindings.valid) return Fallback(data, command, phase, "Native GTAO fallback: compute bindings unavailable");
  if (!frame_generation::bind_descriptor_sets || !tables || !tables->tables.has(0) || !tables->tables.has(1) || !original)
    return Fallback(data, command, phase, "Native GTAO fallback: descriptor bindings unavailable");
  if (tables->layout.handle != reinterpret_cast<uint64_t>(bindings.layout))
    return Fallback(data, command, phase, "Native GTAO fallback: descriptor layout mismatch");
  const std::lock_guard lock(data->mutex);
  std::array<Descriptor, 7> source;
  const uint32_t slots = phase == 0 ? 7 : phase == 1 ? (depth_normals ? 4 : 5) : phase == 2 ? 6 : phase == 5 ? 3 : 4;
  const uint32_t outputs = phase == 0 ? 5 : phase == 1 ? 2 : 1;
  for (uint32_t i = 0; i < slots; ++i) {
    descriptor_heap heap = {}; uint32_t offset = 0;
    dev->get_descriptor_heap_offset(tables->tables.get(0), i, 0, &heap, &offset);
    const auto it = data->descriptors.find({heap.handle, offset});
    if (it == data->descriptors.end()) return Fallback(data, command, phase, "Waiting for GTAO inputs");
    source[i] = it->second;
  }
  for (uint32_t i = 0; i < outputs; ++i) {
    const auto target = dev->get_resource_desc(dev->get_resource_from_view(source[i].view));
    const auto expected = phase == 0 ? format::r32_float : phase == 2 ? format::r16g16b16a16_float : format::r8_unorm;
    if (target.texture.format != expected) return Fallback(data, command, phase, "Native GTAO fallback: target format");
  }
  if (phase == 0) {
    const auto desc = dev->get_resource_desc(dev->get_resource_from_view(source[5].view));
    if (desc.type != resource_type::texture_2d || desc.texture.samples != 1 || desc.texture.width < 32 || desc.texture.height < 32)
      return Fallback(data, command, phase, "Native GTAO fallback: scene depth dimensions");
    command->width = desc.texture.width; command->height = desc.texture.height;
  }
  internal_work = true;
  const bool was_forwarding = frame_generation::forwarding;
  frame_generation::forwarding = true;
  bool ok = false;
  const char* failure = "Native GTAO fallback: full-resolution inputs unavailable";
  std::vector<std::shared_ptr<Texture>> written;
  do {
    const auto key = std::make_pair(tables->layout.handle, phase * 2u + uint32_t(depth_normals));
    auto& pass = data->passes[key];
    if (!pass.shader.handle) {
      pass.push_stages = {};
      renodx::utils::pipeline_layout::GetPipelineLayoutData(tables->layout, [&](const auto* layout) {
        // The native two descriptor sets are followed by RenoDX's push constants
        // and optional descriptor sets. Reuse the exact layout so dynamic CBV
        // types, offsets and descriptor-set compatibility remain unchanged.
        for (uint32_t i = 0; i < layout->params.size(); ++i) {
          const auto& param = layout->params[i];
          if (param.type != pipeline_layout_param_type::push_constants) continue;
          const auto& range = param.push_constants;
          if (!range.count || range.binding >= sizeof(ShaderInjectData) / 4) continue;
          if (range.binding != 0 || range.count < sizeof(ShaderInjectData) / 4) {
            pass.push_stages = {};
            return; // A partially overlapping range cannot accept this update.
          }
          pass.push_stages |= range.visibility;
          if ((range.visibility & shader_stage::compute) != shader_stage{}) pass.push_index = i;
        }
      });
      if ((pass.push_stages & shader_stage::compute) == shader_stage{}) {
        failure = "Native GTAO fallback: settings push-constant range unavailable";
        break;
      }
      pass.layout = tables->layout;
      std::span<const uint8_t> code;
      switch (phase) {
        case 0: code = __gtao_full_depth; break;
        case 1: code = depth_normals ? std::span<const uint8_t>(__gtao_full_main_depth) : std::span<const uint8_t>(__gtao_full_main); break;
        case 2: code = __gtao_full_temporal; break;
        case 3: code = __gtao_full_blur1; break;
        case 4: code = __gtao_full_blur2; break;
        default: code = __gtao_full_resolve; break;
      }
      shader_desc shader = {.code = code.data(), .code_size = code.size(), .entry_point = "main"};
      const pipeline_subobject sub = {pipeline_subobject_type::compute_shader, 1, &shader};
      if (!dev->create_pipeline(pass.layout, 1, &sub, &pass.shader)) {
        failure = "Native GTAO fallback: compute pipeline creation failed";
        break;
      }
    }
    std::array<resource_view, 7> views = {};
    for (uint32_t i = 0; i < slots - 1; ++i) {
      if (!source[i].view.handle) break;
      const auto res = dev->get_resource_from_view(source[i].view);
      if (!res.handle) break;
      if (i < outputs && phase != 5) {
        auto texture = GetTexture(dev, data, res, command->width, command->height);
        if (!texture) break;
        const auto mip = dev->get_resource_view_desc(source[i].view).texture.first_level;
        if (mip >= texture->uavs.size()) break;
        views[i] = texture->uavs[mip];
        command->current[res.handle] = texture;
        command->retained.push_back(texture);
        if (std::find(written.begin(), written.end(), texture) == written.end()) written.push_back(texture);
      } else {
        views[i] = source[i].view;
        auto it = command->current.find(res.handle);
        if (it != command->current.end()) views[i] = it->second->srv;
        else if (phase == 2 && i == 4) {
          auto history = data->textures.find(res.handle);
          if (history != data->textures.end() && history->second->epoch == data->epoch
              && history->second->width == command->width && history->second->height == command->height) {
            views[i] = history->second->srv;
            command->retained.push_back(history->second);
          }
        } else if ((phase == 1 && i == (depth_normals ? 2u : 3u)) || (phase >= 2 && phase <= 4 && i <= 2) || (phase == 5 && i == 1)) {
          // These must come from this exact full-resolution chain.
          views[i] = {};
        }
      }
    }
    if (std::any_of(views.begin(), views.begin() + slots - 1, [](auto v) { return !v.handle; }) || !source[slots - 1].sample.handle) break;
    if (phase == 5) {
      const auto target = dev->get_resource_desc(dev->get_resource_from_view(views[0]));
      if (target.texture.width != command->width || target.texture.height != command->height) {
        failure = "Native GTAO fallback: resolve target dimensions";
        break;
      }
    }
    const size_t index = command->used_tables++;
    if (index >= command->tables.size()) command->tables.push_back({});
    auto& table = command->tables[index];
    // Retired pipelines stay alive, so this also distinguishes a destroyed native
    // layout from a new layout that happens to reuse the same Vulkan handle.
    if (table.shader != pass.shader) {
      if (table.table.handle) dev->free_descriptor_table(table.table);
      table = {pass.layout, {}, pass.shader};
    }
    if (!table.table.handle && !dev->allocate_descriptor_table(pass.layout, 0, &table.table)) {
      failure = "Native GTAO fallback: descriptor allocation failed";
      break;
    }
    std::vector<descriptor_table_update> updates;
    for (uint32_t i = 0; i < slots; ++i)
      updates.push_back({table.table, i, 0, 1,
          i < outputs ? descriptor_type::texture_unordered_access_view : i == slots - 1 ? descriptor_type::sampler : descriptor_type::texture_shader_resource_view,
          i == slots - 1 ? static_cast<const void*>(&source[i].sample) : static_cast<const void*>(&views[i])});
    dev->update_descriptor_tables(static_cast<uint32_t>(updates.size()), updates.data());
    // Each output is fully rewritten. Initialize it on the recording queue,
    // including the first activation or a resized texture.
    for (auto& texture : written) DiscardToWrite(cmd, texture->image, false);
    auto custom_bindings = bindings;
    custom_bindings.layout = reinterpret_cast<VkPipelineLayout>(pass.layout.handle);
    custom_bindings.Restore(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), frame_generation::bind_descriptor_sets, VK_PIPELINE_BIND_POINT_COMPUTE);
    cmd->bind_pipeline(pipeline_stage::compute_shader, pass.shader);
    cmd->bind_descriptor_tables(shader_stage::compute, pass.layout, 0, 1, &table.table);
    cmd->push_constants(pass.push_stages, pass.layout, pass.push_index, 0, sizeof(ShaderInjectData) / 4, settings);
    const uint32_t tile_x = phase == 0 || phase == 3 || phase == 4 ? 16u : 8u;
    const uint32_t tile_y = phase == 0 ? 16u : 8u;
    cmd->dispatch((command->width + tile_x - 1) / tile_x, (command->height + tile_y - 1) / tile_y, 1);
    for (auto& texture : written) {
      cmd->barrier(texture->image, resource_usage::unordered_access, resource_usage::shader_resource);
      texture->epoch = data->epoch;
    }
    ok = true;
  } while (false);
  cmd->bind_pipeline(pipeline_stage::compute_shader, original->pipeline);
  bindings.Restore(reinterpret_cast<VkCommandBuffer>(cmd->get_native()), frame_generation::bind_descriptor_sets, VK_PIPELINE_BIND_POINT_COMPUTE);
  frame_generation::forwarding = was_forwarding;
  internal_work = false;
  command->stage = ok ? phase + 1 : 0;
  if (!ok) return Fallback(data, command, phase, failure);
  else if (phase == 5) {
    status = "Full internal resolution active";
    last_active_ms = GetTickCount64();
    if (!data->reported) {
      data->reported = true;
      reshade::log::message(reshade::log::level::info,
          ("Endfield GTAO: full-resolution chain active at " + std::to_string(command->width) + "x" + std::to_string(command->height)).c_str());
    }
  }
  return !(ok && phase == 5);
}

static void OnInitDevice(device* dev) { if (dev->get_api() == device_api::vulkan) dev->create_private_data<DeviceData>(); }
static void OnReset(command_list* cmd) {
  if (auto* data = cmd->get_private_data<CommandData>()) {
    internal_work = true;
    data->retained.clear(); data->current.clear(); data->used_tables = 0; data->stage = 0; data->failed = false;
    internal_work = false;
  }
}
static void OnDestroyCommand(command_list* cmd) {
  OnReset(cmd);
  if (auto* data = cmd->get_private_data<CommandData>()) {
    for (const auto& t : data->tables) if (t.table.handle) cmd->get_device()->free_descriptor_table(t.table);
    cmd->destroy_private_data<CommandData>();
  }
}
static void OnDestroyResource(device* dev, resource res) {
  if (internal_work) return;
  if (auto* data = dev->get_private_data<DeviceData>()) {
    const std::lock_guard lock(data->mutex);
    internal_work = true; data->textures.erase(res.handle); internal_work = false;
  }
}
static void OnPresent(command_queue* queue, swapchain*, const rect*, const rect*, uint32_t, const rect*) {
  if (auto* data = queue->get_device()->get_private_data<DeviceData>()) {
    const std::lock_guard lock(data->mutex);
    bool active = enabled >= .5f && settings && settings->disable_game_ao < .5f;
    if (active != data->was_enabled) { ++data->epoch; data->was_enabled = active; }
    if (!active) status = "Native resolution";
  }
}
static void OnDestroyLayout(device* dev, pipeline_layout layout) {
  if (internal_work) return;
  if (auto* data = dev->get_private_data<DeviceData>()) {
    const std::lock_guard lock(data->mutex);
    for (auto it = data->passes.begin(); it != data->passes.end();) {
      if (it->first.first == layout.handle) {
        // Already recorded command lists may still reference this pipeline.
        data->retired_passes.push_back(it->second);
        it = data->passes.erase(it);
      } else ++it;
    }
  }
}
static void OnDestroyDevice(device* dev) {
  if (auto* data = dev->get_private_data<DeviceData>()) {
    internal_work = true;
    data->textures.clear();
    for (auto& [key, p] : data->passes) {
      if (p.shader.handle) dev->destroy_pipeline(p.shader);
    }
    for (auto& p : data->retired_passes) {
      if (p.shader.handle) dev->destroy_pipeline(p.shader);
    }
    dev->destroy_private_data<DeviceData>(); internal_work = false;
  }
}
static void Use(DWORD reason) {
  if (reason == DLL_PROCESS_ATTACH) frame_generation::track_compute_bindings.store(true);
#define GTAO_EVENT(event, callback) \
  if (reason == DLL_PROCESS_ATTACH) reshade::register_event<reshade::addon_event::event>(callback); \
  else if (reason == DLL_PROCESS_DETACH) reshade::unregister_event<reshade::addon_event::event>(callback)
  GTAO_EVENT(init_device, OnInitDevice);
  GTAO_EVENT(destroy_device, OnDestroyDevice);
  GTAO_EVENT(update_descriptor_tables, OnUpdate);
  GTAO_EVENT(copy_descriptor_tables, OnCopy);
  GTAO_EVENT(reset_command_list, OnReset);
  GTAO_EVENT(destroy_command_list, OnDestroyCommand);
  GTAO_EVENT(destroy_resource, OnDestroyResource);
  GTAO_EVENT(destroy_pipeline_layout, OnDestroyLayout);
  GTAO_EVENT(present, OnPresent);
#undef GTAO_EVENT
}
} // namespace endfield::full_gtao
