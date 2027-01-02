# inspecteur: intent

inspecteur is a system monitor: the processes grouped by app, the performance, the services, what starts with the
session, the connections, what the machine is. This folder follows <https://srcmd.org>: it records why the code has its
shape, the decisions, the refused alternatives, the subtle points. The map of the code (threads, the files of each
section, the views, the tests) is [docs/architecture.md](../../docs/architecture.md); building and testing is
[docs/development.md](../../docs/development.md); the preferences are [docs/configuration.md](../../docs/configuration.md).

## Overview

- The [macOS port](features/darwin_processes.md) uses the application window and sampling loop with native readers and actions.
- [macOS verification](infrastructure/darwin_verification.md) checks native readers, each section, and the installed bundle.
- The window thread builds frames without system calls. It sleeps in the toolkit's wait until input, the next sample,
  or a reading posted to it.
- Readers publish data they own for the interface to take at the next build. Most readers run on the toolkit's chores.
  The GPUs have a thread of their own (every 2 s). On macOS, [Finder icons](features/darwin_process_sampling.md) run on GCD.
- Each section has a model, a platform reader and a view. Services, Startup, Properties, Information, and process commands and columns use platform files where their models differ ([porting.md](infrastructure/porting.md)). The demo (`--demo`) supplies synthetic readings through the same procedures.
- The Information view and its copy command use the last monitor size and refresh rate read before a frame.
- Process and service views share the local day saved when Inspecteur takes a sample.
  Trame's time watcher supplies the wall clock, so the views can format timestamps without reading it.
- On Wayland, a command records the target window ID during the frame. The host sends the request to the compositor after the frame.
  The window thread owns the Wayland connection, and the target can close before the request is sent.
  Attach this callback with the window and discard pending activation at detach. Windows activates through a worker.
- Every action is a command of `COMMANDS` (`src/commands.fm`); every dialog and panel is a toolkit view
  (`src/views.fm`). A command that asks one value takes it in the palette's form; a button names the command it runs
  ([features/palette.md](features/palette.md)).

## State machines

- Before any window opens, the preparation worker moves the loaded preferences into the final App. It registers
  Setup's preferences where supported, loads the language, opens the view store, and starts the preference writer.
  The writer uses the App's address until shutdown. The window owns the live registry only after preparation joins.
  Bind the writer's wake target when the main window attaches. Handle ready retries and write errors on every
  open turn, even when a reading deadline coincides with the wake and the loop does not build a frame.
- When Settings gives way to a section or the app quits, end the import and commit pending fields before hiding the page.
  A launch without a section keeps Settings open. Escape already handles the transition in Trame.
  Keep the existing profile path for preference writes in demo mode. Demo views and empty profile paths stay in memory.
  A failed window open still stops the writer before releasing the registry. A write failure cancels any restart.
- The Licence page shows a seven-day trial for the installed profile. Expiry leaves saving, closing and activation available.
  Unit tests, captures and in-memory profiles never start the trial clock.
  The Linux live test starts the clock in a fresh profile with its own configuration and state directories.
- The main thread admits shutdown and saves the main placement before it withdraws every host. Trame closes post
  admission and detaches frame callbacks before taking any window off the screen, even after a native close request.
  The hosts keep their state and render surfaces until the publishers stop. One watchdog covers all shutdown phases.
  A refused admission leaves the close state untouched. A retry uses the original deadline.
- The window takes one reading before it requests the next. On macOS, the window opens without waiting.
  A successful [process sample and its rows](features/darwin_processes.md#data-ownership) become visible together.
  If enumeration fails, keep the last process list and show [current machine readings](features/machine-publication.md).
  On Linux and Windows the first frame waits up to two seconds for the first reading.
- The window submits the sample without waiting. It keeps the request stable until the worker returns the reading.
- `--first-frame` measures the first submission of the main window. A build that only requests a Metal drawable
  has not submitted a frame. A detached view or a display callback cannot satisfy the measurement.
  Read the host's `picture_submitted` result inside the main window's `after_frame` callback. This also covers
  the CPU startup picture. The result belongs to that call, unlike the cumulative frame statistics.
  Keep the first sample on the window thread and submit the report to the running worker pool without waiting.
  Use the shutdown worker if the queue cannot accept the sample. Drain the pool before printing the final costs.
- The window takes sample and GPU results through atomic slots. Mutexes protect the first sample wait and the GPU
  worker's sleep, outside the build. The GPU charts and process figures use the same snapshot.
- A section's reader: idle while the section is hidden, reading while it is shown.
- A followed service: its details and journal read again every 2 s while it is selected.
- NVML: closed while no GPU number is wanted or an NVIDIA GPU sleeps, open otherwise
  ([features/gpus.md](features/gpus.md)).
- An action checks the process identity again before dispatch. The [process selection intent](features/process-selection.md) explains the guarantees on each platform.
- Setup publishes its new state after the worker finishes. On NixOS the executable exists before its library profile,
  menu entry and icons. The live test waits for the page to offer the reverse action before it checks the files.
- The [updater](features/darwin_shell.md#updates) never runs in the demo. For executable installs, automatic updates
  wait until the setup record identifies this copy. On macOS, the worker decides if the running bundle is eligible.
  The loop reads the published state. The settings and footer share one restart action.
- Program files and preferences start through `prefs_page.program_files` and `prefs_page.prefs_open`; status bar
  messages live in `ui.Status_Line`; second-start hand-over encodes the requested section in `instance.Launch` and
  serves it through `host.instance_serve`.

## Reading the monitor

Keep one column per device. Put the reading above its history so a long value cannot squeeze out the graph.
Use a dot only near saturation. The reading stays in the theme's text colour.
Use Trame's inset row face for navigation, including devices. Keep the entire row clickable.
On small windows protect the process name before the last measurements. Scroll the header and rows together.
An explicit column width always wins over this default.
Keep process rows compact and start settings with sampling and process display. Show the real summary there
so changes are visible without leaving settings. A device still opens Performance. The palette and density remain user choices.

## Subtleties

- Pause freezes the overall CPU graph for inspection. A cursor on a running history can point to a different
  reading after each refresh. Keep the live area graph and use Trame's interactive chart only during pause.
  Mirror each CPU point one ring length apart so the chart always gets a contiguous slice, even after wrap.
  Each of the 60 positions has its own column. No frame copies or reduces the history.

- Each Mission Control panel has its own view ID. Trame reserves the slash for an instance, such as a service journal.

- Nix reads Trame directly from the store. The application owns the build directory so two builds can share
  the same read-only toolkit without sharing generated files.

- A process is the pair (pid, start time), never a pid alone: the selection, the signals, the Properties'
  reads all check it.
- Readers give counters, not rates: the neutral side computes the rates, so the arithmetic is the same on every system
  and is tested with no system.
- At rest, one frame per sample. The time of a reading (samples, services, connections, journals) wakes the loop to
  start its job and makes no frame: the frame comes when the reading posts. Only a wake by that time alone makes none;
  input, a post, another thread's wake, a view's own timer keep theirs. In a window the user is not in, the filter's
  caret does not blink.
- Trame owns the pending theme read. An unchanged file produces no delivery. Watch the published serial so a
  completed change reaches the window even when the next sample is not due.
- Run process fixtures on workers, like the process reader. A previous window test can mark the test runner as an interface thread.
- A window hidden or covered makes the frames the toolkit's host makes of it. A path of its own that applied the
  readings with no frame was refused: a compositor can keep its word for a window it shows (the host gives it up after
  a time), and a frame owed and not made kept the loop awake. The toolkit must tell a suspended window first.
- The user's themes file is looked at by each sample (one stat, on the sample's thread): the window asks the toolkit to
  read it only when its time changed, or while paused. The toolkit's own poll posts its answer, changed or not: a
  second frame per two samples.
- A test sends a signal only to a process it started itself, and acts on a service, an autostart entry or an app's
  group only when it made it itself.

On a tag push, publication requires the master CI run for the same commit.
Manual builds run their own checks. The Linux package uses Debian for its glibc baseline.
Release builds omit DevTools, the debug window and the development licence mode.
The Linux CDP commands have their own executable so an optimised capture or benchmark cannot replace the package input.

The site takes its download version from the changelog. Packaging can still be in progress when master changes.
Keep the current site until Trame verifies all three downloads. Publish one stable release with signed update manifests
for all three systems. The macOS manifest names the DMG from the successful Darwin push run for the release commit.
The app has a local signature. Explain the first launch warning before users install it.
Keep the download links in the HTML. A desktop hint can add a shortcut, but every file must remain reachable
without JavaScript. Let mobile and unknown browsers choose instead of guessing their operating system.
Keep Apple's explanation next to the first-launch warning. The signature does not establish notarization.
After a release, rebuild from the current master so a delayed notification cannot restore an older page.

## Mac installation

Keep the oscilloscope trace in the Inspecteur repository. The image contains the product name and installation text.
Trame supplies the Finder layout. Keep the artwork outside the signed application.

## File Index

- [features/darwin_processes.md](features/darwin_processes.md): macOS process identity, permissions and native sections
- [features/darwin_process_sampling.md](features/darwin_process_sampling.md): process counters, user identity and application bundles
- [features/process-selection.md](features/process-selection.md): row identities, selection and actions on process trees
- [features/darwin_machine.md](features/darwin_machine.md): CPU, memory, storage and network measurements
- [features/darwin_connections.md](features/darwin_connections.md): local socket ownership and partial readings
- [features/darwin_properties.md](features/darwin_properties.md): process properties and access limits
- [features/darwin_services.md](features/darwin_services.md): loaded jobs in launchd domains
- [features/darwin_startup.md](features/darwin_startup.md): LaunchAgent definitions and Login Items
- [features/darwin_info.md](features/darwin_info.md): system, session, displays and Metal capabilities
- [features/darwin_shell.md](features/darwin_shell.md): AppKit menus, instance requests and application lifetime
- [infrastructure/darwin_verification.md](infrastructure/darwin_verification.md): native tests, section captures and bundle checks
- [features/action-targets.md](features/action-targets.md): process identity across delayed commands
- [features/machine-publication.md](features/machine-publication.md): partial readings, device selection and pause
- [features/process-publication.md](features/process-publication.md): selection and worker admission during a process refresh
- [features/service-publication.md](features/service-publication.md): complete launchd snapshots and prepared table rows
- [infrastructure/porting.md](infrastructure/porting.md): the readers behind neutral structs, counters not rates, the
  demo as a third source, what a Windows port writes
  double-buffered async `/proc` snapshots, O(N) tree builder, and headless benchmarking
- [features/processes.md](features/processes.md): what is read from `/proc` and when, the decisions on CPU %, memory,
  disk and names, the acts on a process (pidfd, what is never suspended), the Properties' reads
- [features/apps.md](features/apps.md): an app as a desktop entry, how a process finds its app past launchers and
  interpreters, the groups
- [features/services.md](features/services.md): systemd over the toolkit's D-Bus client, polkit and no sudo, Startup's
  autostart entries, a service's details and journal, the questions before Stop and Restart
- [features/gpus.md](features/gpus.md): why a sleeping GPU is not woken, when NVML is open
- [features/health-pulse.md](features/health-pulse.md): the Health panel's trace, written between samples, its
  strobe and its blurred glow, when its frames stop
- [features/install.md](features/install.md): the install's boxes (the PATH, Task Manager on Windows), a start from
  Task Manager handed over to the person's install, why no install is offered then
- [features/connections.md](features/connections.md): a socket's process, the scan of descriptors skipped when every
  socket is known
- [features/palette.md](features/palette.md): the palette's sources (the toolkit's commands and settings, Go to: the
  processes and the services), the commands with arguments and the dialogs kept, the buttons that name their command
  for Shift+Enter, what can act as a version, Go to's ids and its answers made on a chore
