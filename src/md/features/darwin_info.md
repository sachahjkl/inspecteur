# Information on macOS

Information reads model, chip, installed memory and the macOS version from Ventura's [sysctl interface](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/sysctl.h). A model identifier names a product family. Do not query serial numbers, hardware UUIDs, host names or account names.

The Information chore publishes facts and field access states. Two owned slots keep the last reading visible during refresh. A slot can be reused only after the window accepts the other slot.

The window formats the bounded facts in its temporary allocator. Information, Mission Control and Copy use the active language, even before another reading. A language change neither mutates a reading nor starts a system read.

[AuthSession](https://developer.apple.com/documentation/security/authorization_services) reads only the calling session's attributes. It reads no session identifier or credentials. Darwin has no systemd unit or publicly exposed WindowServer PID for the shared guard.

[Core Graphics](https://developer.apple.com/documentation/coregraphics/quartz_display_services) describes online displays and their current modes without screen capture. A missing rate is unavailable, including for displays whose mode reports zero. The window's own display comes from Trame's cached backing size. The cache's pacing rate is not a measured refresh rate.

[Metal](https://developer.apple.com/documentation/metal/mtldevice) reports unified memory, recommended working set, maximum buffer size and ray-tracing support. These capabilities are separate from utilization, VRAM capacity and process measurements.

The GPU worker caches Metal device names on its first read, even when no counters are requested. The inventory remains available outside Performance. On Apple Silicon the supported Metal GPUs are integrated Apple devices. The reader supplies the vendor and leaves unsupported counters absent.

The demo provides deterministic macOS-shaped data. It does not read hardware. A cross-compiled object checks the interfaces at compile time. Native headless tests check the OS and calling session without opening a window.
