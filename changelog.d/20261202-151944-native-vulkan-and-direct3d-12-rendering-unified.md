type: Changed

**Native Vulkan and Direct3D 12 rendering, unified panel headers**: Linux draws directly with Vulkan without wgpu-native; Windows draws with Direct3D 12 (falling back to Vulkan on older drivers), pauses animations while covered, and fixes AltGr shortcuts. Docked panels and tab stacks in Mission Control share one compact header with flush dividers and drag-to-reorder tabs, and Wayland opens at fractional scale on the first frame.
