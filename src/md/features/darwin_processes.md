# The first macOS process view

The Apple Silicon build opens a read-only process view on Trame's AppKit host and Metal renderer. A separate entry point keeps Linux and Windows pages, commands, preferences and setup out of the macOS window. The macOS window does not infer a process's application, user or permissions.

A startup worker reads Trame's system language, loads the existing catalogues and starts the single-instance endpoint before the window opens. Publish the selected language before building the menu or the first frame. If Trame supplies no supported language, use English.

The command line accepts one leading LaunchServices process serial number. Route a second launch of the same executable through the shared instance protocol. Trame owns the endpoint and wake event. A small mailbox keeps activation or quit requests safe before the window exists. The window consumes them after polling events.

Closing seals the mailbox and transfers the server to its worker. Keep the host and its borrowed wake handle alive until the stop marker reports completion. Pump native events with bounded waits during this time, even if the window draws no more frames.

On macOS, status succeeds if the instance answers. The DMG installs the bundle, and Trame has no macOS setup backend to report its installation state. Quit succeeds if no copy answers or if the copy accepts the request and stops answering within the shared wait. It does not signal processes.

Libproc enumerates PIDs and reads the name, creation timestamp, resident bytes and total CPU counters in one task query. If the combined query fails, try the BSD query for name and creation time. If both fail, keep the PID without persistent identity or measurements. Reuse an identity only if the PID and creation timestamp agree. Show CPU use as a percentage of one logical CPU from two counters and a monotonic interval. Show elapsed wall time since creation separately from accumulated CPU time.

A worker owns enumeration, collection, identity tracking and ordering. Treat a full PID buffer as possibly truncated. Retry with more space up to a fixed limit. A failed enumeration retains the last complete rows and reports the failure. Sorting while paused uses the last counters.

Start with natural name order. In either name direction, keep unnamed PIDs after named processes and use ascending PID to break ties. Selecting PID gives numeric order across all rows. Missing names and metrics keep the same unavailable mark; the summary explains it.

The public [proc_name implementation](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/libsyscall/wrappers/libproc/libproc.c) calls the same BSD query. The [short BSD record](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/proc_info.h) provides only a truncated command, and an executable path does not identify a process name. Keep the PID when the name query fails.

The unified title bar leaves the caption inset to Trame. Give sampling controls their own measured widths. The summary and pagination use separate rows that grow when text wraps. The table owns the remaining height and keeps the header and rows together when scrolling sideways. Offscreen tests use the same controls and table with simulated readings and no native chrome.

The toolbar and the native View and Go menus use the same commands and limits. Publish the initial menu before showing the window. Publish again only when a command changes its title or availability. Read queued commands after the event poll. Pause and Resume have separate identities so a late command cannot reverse a newer choice. Check page limits again when executing a command and clamp the page when a new sample removes it.

Pause stops automatic requests, including a deadline already due. A sample already on the worker can finish. Refresh still takes one sample while paused. Resume asks for a fresh sample and starts the next automatic deadline from that request.

Apple Silicon CI requires exact collector, model, view command, lifecycle and build-plan test totals. It checks the version command and a visible window after installation. Lifecycle regressions use fixed language tags, offscreen windows and a private endpoint without accessing a user's desktop or instance.

The window takes a completed frame through one atomic slot and draws only visible rows. While a request runs, cap the event wait so an idle window also takes the result. The sample deadline wakes a covered window. Frames also check the deadline against their cached clock because a busy window can skip the event wait. The worker does not hold a native window handle or publish to the window's post queue. Closing therefore does not depend on a kernel query returning. The worker checks for cancellation between process reads and frees the buffers if it owns the slot when the window closes.

The public Trame list rebuilds its index when row IDs change. Pages bound that work. To remove pages, Trame needs a public fixed-height list scope that accepts worker-owned row IDs and an ID-to-position map. Its current `vlist_open` and `vlist_end` are private.

The Formula pin has no libproc or Mach statistics declarations for these queries. The collector uses the public macOS ABI through `libSystem`. The Ventura [libproc declarations](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/libsyscall/wrappers/libproc/libproc.h#L92-L96) and [record layouts](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/proc_info.h#L63-L86) fix the field widths and signedness. The [kernel task reader](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/osfmk/kern/bsd_kern.c#L1022-L1073) returns resident bytes from the physical memory ledger and CPU totals in Mach absolute time units. Convert the sum once with the numerator and denominator from [Mach timebase info](https://developer.apple.com/library/archive/qa/qa1398/_index.html). The standard monotonic clock already gives nanoseconds.

Use [the kernel's aggregate CPU ticks](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/osfmk/mach/host_info.h#L255-L262) for the machine's busy fraction and the system load averages for the 1-, 5- and 15-minute load. Count the host output in `integer_t` slots. Release the host send right after each query, including on failure. A missing reading is unavailable, including the first CPU rate. Do not equate resident bytes with private memory or physical footprint. Device metrics, process actions, services, startup, connections, installation and the Linux and Windows diagnostic pages are outside this view's scope.
