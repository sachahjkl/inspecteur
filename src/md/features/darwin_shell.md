# macOS application shell

The same registry determines which commands appear on the toolbar, in keyboard settings and in the palette.
Native menu actions use this registry too. Initial installation belongs to Finder.
Do not initialize the executable installer, even when the window fails to open.
Prepare the optional DevTools server on the startup worker. The window submits it after attachment.
An unopened window can still own a prepared server. Detach it with the interface state and finish it
on the shutdown worker before stopping the queue that runs its startup.
Close every host's post queue and invalidate native panels on the interface thread before waiting for a worker.
A publisher can be waiting for ring space, including a publisher targeting a detached view.
After accepting closure, keep the main window's placement before hiding it.
Hide all visible hosts before starting the shutdown worker so the windows disappear while cleanup runs.
Keep the native windows and their states alive until the existing destruction step.
While a worker owns the closed states, AppKit pumps native completions but builds no frames.
Stop the launch endpoint's admission and all other direct publishers before discarding queued replies.
Loss callbacks release replies while their receivers still exist.
On the interface thread, detach the process display and the views, palette, and file picker stores before closing hosts.
The cleanup worker finishes detached writes and releases process projections before the sampler's backing data.
Use the same order if launch attachment fails or only preloaded storage exists.
Bound both worker phases while AppKit processes native completions. Budget for launch admission,
an in-flight read-only launchd request, and local writes. Disk and IOKit calls have no reliable deadline of their own.
If an admitted shutdown times out, exit with status 124 without releasing the worker's dependencies.

Use the shared App, settings, section views and launch wire format. The launch worker serves the owner before AppKit starts.
Before the window can receive a wake, reject launches and pings. Bind the wake once, on the interface thread.
Confirm a launch only after validating the section and publishing the request. A one-slot mailbox keeps the newest
explicit section across plain activations. Quit supersedes pending launches. Reject requests after quit.
A retained Trame task link wakes the window and remains valid after the window closes. The stop worker releases
the link after the endpoint ends. Close admission before flushing preferences. Hold the name until shutdown finishes.
After the event wait, check for a native close and take any instance request before admitting another reader or frame.
Check the mailbox before waiting too. A build can consume the wake-only post without taking its request.

The next process sample can shorten the event wait. Let Trame classify that wait for each window.
Waiting for a Metal drawable is part of an active frame. Treating it as idle restarts the animation clock.

An instance Quit enters normal shutdown directly. A queued window command needs a frame to take effect.
The cleanup phases still finish or discard work admitted before Quit.
Refuse a second copy with a different executable identity when it uses the same profile.
If the shutdown worker cannot start, report the refusal and exit with an error. Other publishers can still borrow storage.

AppKit owns About, Quit, Close, standard editing and standard window actions. Publish Inspecteur commands through Trame's per-window menu. Use the shared command IDs, keymap and dispatch.
The main Host receives each command after building the preceding input and before building the remaining input.
Attach menu publication and Metal submission accounting together in the main Host's single after-frame callback.
Detach the callback before shutdown transfers the counters to the worker. Wayland window activation belongs to Linux.
macOS raises its own window when the event loop takes a supported instance launch request.
Check the current context against the last published menu for actions that depend on the section or filter.
AppKit validates the target when it queues a command. A later focus change does not redirect that command.
Refusing a command leaves later commands for that window eligible. Closing the window retires its queue.
Keep row actions in their views so a menu choice cannot act on a different row after a refresh.

The shared registry supplies the palette, keymap and shortcut sheet. The macOS registry includes only commands with an implemented action. It omits About, managed service actions, startup toggles, affinity and dumps. Native menus display the equivalents supported by Trame; the shared keymap also handles digit and function-key bindings.

Properties accepts the sampler's Unix microsecond identity. Use the Properties key validator before offering it. Startup reveals a definition in Finder, copies its path or opens Login Items. Services uses launchd details and keeps its row actions in the view. Information can copy only a completed report.

The launchd domain command offers System, User and GUI login. A socket action requires one verified owner.
The [process projection](process-selection.md) resolves grouped and tree actions on a worker.
The worker rechecks each identity and macOS enforces permissions.

Keep the common preferences and saved section. Do not offer the Windows Task Manager replacement or the executable installer.

## Updates

Start Trame's updater on the startup worker with the live profile. The demo has no updater.
Attach a retained wake link once the window opens. Check the latest published state even if the updater reported
before the link was attached. Let Trame check bundle eligibility, validate the signed disk image and install the whole app.
The interface reads status and queues requests. Release the wake link on the shutdown worker after stopping the updater.

Only an installed update can request a restart. Follow the normal window close and storage cleanup.
Release the single-instance endpoint before `host.program_end` requests LaunchServices to open the installed bundle.
If the endpoint still belongs to the old process, the new executable cannot acquire it.

`inspecteurtool ship` prepares the version and signed tag locally. Release only a new signed tag whose exact
commit passed master CI. Publish the Apple Silicon image and its signed manifest with the Linux and Windows files.
The tool that signs the image comes from the same commit, built before the signing step receives the key.

Sources: [NSApplication](https://developer.apple.com/documentation/appkit/nsapplication), [NSMenuItem](https://developer.apple.com/documentation/appkit/nsmenuitem), [Trame's instance server](../../../ext/trame/src/instance/serve.fm), and [Trame's task links](../../../ext/trame/src/ui/tasks.fm).
