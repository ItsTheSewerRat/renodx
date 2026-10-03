#pragma once

#include "./native_lut.hpp"
#include "../../utils/descriptor.hpp"
#include "../../utils/state.hpp"

namespace enshrouded::lut_transport {
using namespace reshade::api;

struct Buffer {
  device* owner = nullptr;
  resource handle = {};
  uint64_t size = 0;
  ~Buffer() { if (handle.handle != 0) owner->destroy_resource(handle); }
};

struct Record {
  device* owner = nullptr;
  descriptor_table capture_table = {};
  resource image = {};
  bool checked = false;
  std::shared_ptr<Buffer> buffer;
  std::shared_ptr<Buffer> staging;
  command_queue* submitted = nullptr;
  ~Record() { if (capture_table.handle != 0) owner->free_descriptor_table(capture_table); }
};

struct __declspec(uuid("7dedf92e-5b73-46d5-95b1-d1ef6e9aa742")) DeviceData {
  std::atomic_bool destroying = false;
  std::atomic_flag reported_binding;
  std::atomic_flag reported_missing_view;
  std::mutex mutex;
  std::unordered_map<uint64_t, std::shared_ptr<Record>> records;
  std::shared_ptr<Buffer> fallback;
  pipeline_layout capture_layout = {};
  pipeline capture_pipeline = {};
};

struct Slot {
  descriptor_table table = {};
  pipeline_layout layout = {};
  std::shared_ptr<Buffer> buffer;
};

struct __declspec(uuid("a9dce740-2246-407e-a09b-5e6dd6ae03a8")) CommandData {
  std::vector<Slot> slots;
  std::vector<std::shared_ptr<Record>> captures;
  size_t used = 0;
  descriptor_table original = {};
  pipeline_layout layout = {};
  bool bound = false;
  bool available = false;
};

inline void OnInitDevice(device* dev) { renodx::utils::data::Create<DeviceData>(dev); }
inline void OnDestroyDevice(device* dev) {
  if (auto* data = renodx::utils::data::Get<DeviceData>(dev)) {
    data->destroying = true;
    data->records.clear();
    data->fallback.reset();
    if (data->capture_pipeline.handle != 0) dev->destroy_pipeline(data->capture_pipeline);
    if (data->capture_layout.handle != 0) dev->destroy_pipeline_layout(data->capture_layout);
  }
  renodx::utils::data::Delete<DeviceData>(dev);
}
inline void OnInitCommands(command_list* commands) { renodx::utils::data::Create<CommandData>(commands); }
inline void OnResetCommands(command_list* commands) {
  auto* data = renodx::utils::data::Get<CommandData>(commands);
  if (data == nullptr) return;
  data->used = 0;
  data->bound = false;
  data->available = false;
  // Reset means the application has finished using this recorded command list.
  for (auto& slot : data->slots) slot.buffer.reset();
  if (auto* device_data = renodx::utils::data::Get<DeviceData>(commands->get_device())) {
    std::lock_guard lock(device_data->mutex);
    for (const auto& record : data->captures) {
      if (record->submitted != nullptr) continue;
      const auto found = device_data->records.find(record->image.handle);
      if (found != device_data->records.end() && found->second == record) device_data->records.erase(found);
    }
  }
  data->captures.clear();
}
inline void OnDestroyCommands(command_list* commands) {
  auto* data = renodx::utils::data::Get<CommandData>(commands);
  if (data == nullptr) return;
  OnResetCommands(commands);
  for (const auto& slot : data->slots) {
    if (slot.table.handle != 0) commands->get_device()->free_descriptor_table(slot.table);
  }
  renodx::utils::data::Delete<CommandData>(commands);
}

inline void Invalidate(device* dev, resource image) {
  auto* data = renodx::utils::data::Get<DeviceData>(dev);
  if (data == nullptr || data->destroying) return;
  std::shared_ptr<Record> retired;
  {
    std::lock_guard lock(data->mutex);
    const auto found = data->records.find(image.handle);
    if (found == data->records.end()) return;
    retired = std::move(found->second);
    data->records.erase(found);
  }
}
inline void OnDestroyResource(device* dev, resource image) { Invalidate(dev, image); }
inline bool OnUpdateTexture(device* dev, const subresource_data&, resource dest, uint32_t, const subresource_box*) {
  Invalidate(dev, dest);
  return false;
}
inline bool OnUpdateTextureCommand(command_list* commands, const subresource_data&, resource dest, uint32_t, const subresource_box*) {
  Invalidate(commands->get_device(), dest);
  return false;
}
inline bool OnCopyBuffer(command_list* commands, resource, uint64_t, uint32_t, uint32_t, resource dest, uint32_t, const subresource_box*) {
  Invalidate(commands->get_device(), dest);
  return false;
}
inline bool OnCopyTexture(command_list* commands, resource, uint32_t, const subresource_box*, resource dest, uint32_t, const subresource_box*, filter_mode) {
  Invalidate(commands->get_device(), dest);
  return false;
}

inline void OnExecute(command_queue* queue, command_list* commands) {
  auto* cmd = renodx::utils::data::Get<CommandData>(commands);
  auto* data = renodx::utils::data::Get<DeviceData>(queue->get_device());
  if (!cmd || !data) return;
  std::lock_guard lock(data->mutex);
  for (const auto& record : cmd->captures) record->submitted = queue;
}
inline void OnExecuteSecondary(command_list* commands, command_list* secondary) {
  auto* primary = renodx::utils::data::Get<CommandData>(commands);
  const auto* child = renodx::utils::data::Get<CommandData>(secondary);
  if (!primary || !child) return;
  for (const auto& record : child->captures) {
    if (std::find(primary->captures.begin(), primary->captures.end(), record) == primary->captures.end()) {
      primary->captures.push_back(record);
    }
  }
}

inline bool Prepare(command_list* commands) {
  auto* cmd = renodx::utils::data::Get<CommandData>(commands);
  auto* dev = commands->get_device();
  auto* data = renodx::utils::data::Get<DeviceData>(dev);
  auto* state = renodx::utils::state::GetCurrentState(commands);
  if (!cmd || !data || !state || state->compute_descriptor_tables.empty()) return false;
  cmd->available = false;
  cmd->bound = false;
  const auto original_table = state->compute_descriptor_tables[0];
  const auto layout = state->compute_pipeline_layout;
  if (original_table.handle == 0 || layout.handle == 0) return false;

  resource_view lut_view = {};
  descriptor_heap heap = {};
  uint32_t offset = 0;
  dev->get_descriptor_heap_offset(original_table, 4, 0, &heap, &offset);
  if (auto* descriptors = renodx::utils::data::Get<renodx::utils::descriptor::DeviceData>(dev)) {
    std::shared_lock lock(descriptors->mutex);
    const auto found = descriptors->heaps.find(heap.handle);
    if (found != descriptors->heaps.end() && offset < found->second.size()
        && found->second[offset].type == descriptor_type::texture_shader_resource_view) {
      lut_view = found->second[offset].resource_view;
    }
  }
  std::shared_ptr<Buffer> selected;
  if (lut_view.handle == 0 && !data->reported_missing_view.test_and_set()) {
    renodx::utils::log::w("Enshrouded: scene LUT descriptor not tracked; keeping the original grade.");
  }
  std::shared_ptr<Record> capture;
  if (lut_view.handle != 0) {
    const auto image = dev->get_resource_from_view(lut_view);
    const auto desc = dev->get_resource_desc(image);
    const auto view = dev->get_resource_view_desc(lut_view);
    if (desc.type == resource_type::texture_3d && desc.texture.width == 33
        && desc.texture.height == 33 && desc.texture.depth_or_layers == 33
        && desc.texture.format == format::r16g16b16a16_float && view.texture.first_level == 0) {
      std::lock_guard lock(data->mutex);
      if (data->records.contains(image.handle) || data->records.size() < 16) {
        auto& record = data->records[image.handle];
        if (!record) { record = std::make_shared<Record>(); record->owner = dev; record->image = image; }
        selected = record->buffer;
        if (!record->staging && !record->checked) {
          record->checked = true;
          capture = record;
        }
      }
    }
  }
  if (capture) {
    {
      std::lock_guard lock(data->mutex);
      if (data->capture_pipeline.handle == 0) {
        const descriptor_range ranges[] = {
            {.binding = 0, .count = 1, .visibility = shader_stage::all_compute, .array_size = 1, .type = descriptor_type::texture_shader_resource_view},
            {.binding = 1, .count = 1, .visibility = shader_stage::all_compute, .array_size = 1, .type = descriptor_type::shader_storage_buffer},
        };
        const pipeline_layout_param param(2, ranges);
        if (data->capture_layout.handle == 0 && !dev->create_pipeline_layout(1, &param, &data->capture_layout)) return false;
        shader_desc shader = {.code = __lut_readback.data(), .code_size = __lut_readback.size(), .entry_point = "main"};
        const pipeline_subobject object = {.type = pipeline_subobject_type::compute_shader, .count = 1, .data = &shader};
        if (!dev->create_pipeline(data->capture_layout, 1, &object, &data->capture_pipeline)) return false;
      }
    }
    auto staging = std::make_shared<Buffer>();
    staging->owner = dev;
    staging->size = native_lut::kCells * 8u;
    if (dev->create_resource(resource_desc(staging->size, memory_heap::gpu_to_cpu, resource_usage::unordered_access),
                              nullptr, resource_usage::unordered_access, &staging->handle)
        && dev->allocate_descriptor_table(data->capture_layout, 0, &capture->capture_table)) {
      const buffer_range range = {staging->handle, 0, staging->size};
      dev->copy_descriptors({.source_table = original_table, .source_binding = 4,
                             .dest_table = capture->capture_table, .dest_binding = 0, .count = 1});
      dev->update_descriptors({.table = capture->capture_table, .binding = 1, .count = 1,
                               .type = descriptor_type::shader_storage_buffer, .descriptors = &range});
      // Read through the LUT's existing sampling access, beside the scene dispatch.
      commands->bind_pipeline(pipeline_stage::compute_shader, data->capture_pipeline);
      commands->bind_descriptor_tables(shader_stage::all_compute, data->capture_layout, 0, 1, &capture->capture_table);
      commands->dispatch((native_lut::kCells + 63u) / 64u, 1, 1);
      commands->barrier(staging->handle, resource_usage::unordered_access, resource_usage::cpu_access);
      const auto* shader_state = renodx::utils::shader::GetCurrentState(commands);
      commands->bind_pipeline(pipeline_stage::compute_shader,
          shader_state->stage_states[renodx::utils::shader::COMPUTE_INDEX].pipeline_details->pipeline);
      commands->bind_descriptor_tables(shader_stage::all_compute, layout, 0, 1, &original_table);
      {
        std::lock_guard lock(data->mutex);
        capture->staging = std::move(staging);
        capture->checked = false;
      }
      cmd->captures.push_back(capture);
    }
  }
  cmd->available = selected != nullptr;
  if (!selected) {
    // Even the fallback shader needs a valid descriptor at binding 6.
    std::lock_guard lock(data->mutex);
    if (!data->fallback) {
      auto buffer = std::make_shared<Buffer>();
      buffer->owner = dev;
      buffer->size = sizeof(float) * 4;
      std::array<float, 4> zero = {};
      const subresource_data initial = {zero.data()};
      if (!dev->create_resource(resource_desc(buffer->size, memory_heap::gpu_only, resource_usage::shader_resource | resource_usage::unordered_access),
                                &initial, resource_usage::shader_resource, &buffer->handle)) return false;
      data->fallback = std::move(buffer);
    }
    selected = data->fallback;
  }

  if (cmd->used >= 256) return false;
  if (cmd->used == cmd->slots.size()) cmd->slots.emplace_back();
  auto& slot = cmd->slots[cmd->used];
  if (slot.layout != layout) {
    if (slot.table.handle != 0) dev->free_descriptor_table(slot.table);
    slot.table = {};
    slot.layout = {};
    if (!dev->allocate_descriptor_table(layout, 0, &slot.table)) return false;
    slot.layout = layout;
  }
  bool immutable_sampler = false;
  renodx::utils::pipeline_layout::GetPipelineLayoutData(layout, [&](const auto* info) {
    if (info->params.empty() || info->params[0].type != pipeline_layout_param_type::descriptor_table_with_static_samplers) return;
    const auto& ranges = info->params[0].descriptor_table_with_static_samplers;
    for (uint32_t i = 0; i < ranges.count; ++i) {
      if (ranges.ranges[i].binding == 8) immutable_sampler = ranges.ranges[i].static_samplers != nullptr;
    }
  });
  std::array<descriptor_table_copy, 8> copies;
  const uint32_t copy_count = immutable_sampler ? 7 : 8;
  for (uint32_t i = 0; i < copy_count; ++i) {
    const uint32_t binding = i >= 6 ? i + 1 : i;
    copies[i] = {.source_table = original_table, .source_binding = binding,
                 .dest_table = slot.table, .dest_binding = binding, .count = 1};
  }
  dev->copy_descriptor_tables(copy_count, copies.data());
  const buffer_range range = {selected->handle, 0, selected->size};
  dev->update_descriptors({.table = slot.table, .binding = 6, .count = 1,
                           .type = descriptor_type::shader_storage_buffer, .descriptors = &range});
  slot.buffer = std::move(selected);
  ++cmd->used;
  cmd->original = original_table;
  cmd->layout = layout;
  commands->bind_descriptor_tables(shader_stage::all_compute, layout, 0, 1, &slot.table);
  cmd->bound = true;
  if (cmd->available && !data->reported_binding.test_and_set()) {
    renodx::utils::log::i("Enshrouded: extended LUT bound to the scene shader.");
  }
  return true;
}

inline void Restore(command_list* commands) {
  auto* data = renodx::utils::data::Get<CommandData>(commands);
  if (!data || !data->bound) return;
  commands->bind_descriptor_tables(shader_stage::all_compute, data->layout, 0, 1, &data->original);
  data->bound = false;
}

inline void OnPresent(command_queue* queue, swapchain*, const rect*, const rect*, uint32_t, const rect*) {
  auto* dev = queue->get_device();
  auto* data = renodx::utils::data::Get<DeviceData>(dev);
  if (!data) return;
  std::vector<std::shared_ptr<const native_lut::Table>> tables;
  {
    std::lock_guard lock(native_lut::mutex);
    tables = native_lut::completed;
  }
  if (tables.empty()) return;
  std::shared_ptr<Record> pending;
  {
    std::lock_guard lock(data->mutex);
    for (auto& [_, record] : data->records) {
      if (!record->checked && record->staging && record->submitted == queue) {
        pending = record;
        record->checked = true;
        break;
      }
    }
  }
  if (!pending) return;
  constexpr uint64_t bytes = native_lut::kCells * 8u;
  queue->wait_idle();
  void* pixels = nullptr;
  std::shared_ptr<const native_lut::Table> match;
  if (dev->map_buffer_region(pending->staging->handle, 0, bytes, map_access::read_only, &pixels)) {
    for (auto it = tables.rbegin(); it != tables.rend(); ++it) {
      if (std::memcmp(pixels, (*it)->vanilla.data(), bytes) == 0) { match = *it; break; }
    }
    dev->unmap_buffer_region(pending->staging->handle);
  }
  if (!match) {
    renodx::utils::log::w("Enshrouded: CPU LUT did not match the uploaded table; keeping the original grade.");
    return;
  }
  auto buffer = std::make_shared<Buffer>();
  buffer->owner = dev;
  buffer->size = sizeof(match->extended);
  const subresource_data initial = {const_cast<std::array<float, 4>*>(match->extended.data())};
  if (!dev->create_resource(resource_desc(buffer->size, memory_heap::gpu_only, resource_usage::shader_resource | resource_usage::unordered_access),
                            &initial, resource_usage::shader_resource, &buffer->handle)) return;
  {
    std::lock_guard lock(data->mutex);
    const auto found = data->records.find(pending->image.handle);
    if (found == data->records.end() || found->second != pending) return;
    pending->buffer = std::move(buffer);
  }
  renodx::utils::log::i("Enshrouded: extended LUT verified against the uploaded table and ready for rendering.");
}

inline void Use(DWORD reason) {
  if (reason == DLL_PROCESS_ATTACH) {
    renodx::utils::descriptor::trace_descriptor_tables = true;
    reshade::register_event<reshade::addon_event::init_device>(OnInitDevice);
    reshade::register_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
    reshade::register_event<reshade::addon_event::init_command_list>(OnInitCommands);
    reshade::register_event<reshade::addon_event::reset_command_list>(OnResetCommands);
    reshade::register_event<reshade::addon_event::destroy_command_list>(OnDestroyCommands);
    reshade::register_event<reshade::addon_event::execute_command_list>(OnExecute);
    reshade::register_event<reshade::addon_event::execute_secondary_command_list>(OnExecuteSecondary);
    reshade::register_event<reshade::addon_event::destroy_resource>(OnDestroyResource);
    reshade::register_event<reshade::addon_event::update_texture_region>(OnUpdateTexture);
    reshade::register_event<reshade::addon_event::update_texture_region_command>(OnUpdateTextureCommand);
    reshade::register_event<reshade::addon_event::copy_buffer_to_texture>(OnCopyBuffer);
    reshade::register_event<reshade::addon_event::copy_texture_region>(OnCopyTexture);
    reshade::register_event<reshade::addon_event::present>(OnPresent);
  } else if (reason == DLL_PROCESS_DETACH) {
    reshade::unregister_event<reshade::addon_event::init_device>(OnInitDevice);
    reshade::unregister_event<reshade::addon_event::destroy_device>(OnDestroyDevice);
    reshade::unregister_event<reshade::addon_event::init_command_list>(OnInitCommands);
    reshade::unregister_event<reshade::addon_event::reset_command_list>(OnResetCommands);
    reshade::unregister_event<reshade::addon_event::destroy_command_list>(OnDestroyCommands);
    reshade::unregister_event<reshade::addon_event::execute_command_list>(OnExecute);
    reshade::unregister_event<reshade::addon_event::execute_secondary_command_list>(OnExecuteSecondary);
    reshade::unregister_event<reshade::addon_event::destroy_resource>(OnDestroyResource);
    reshade::unregister_event<reshade::addon_event::update_texture_region>(OnUpdateTexture);
    reshade::unregister_event<reshade::addon_event::update_texture_region_command>(OnUpdateTextureCommand);
    reshade::unregister_event<reshade::addon_event::copy_buffer_to_texture>(OnCopyBuffer);
    reshade::unregister_event<reshade::addon_event::copy_texture_region>(OnCopyTexture);
    reshade::unregister_event<reshade::addon_event::present>(OnPresent);
  }
}
}
