# Inspecteur on macOS

The Apple Silicon build runs Inspecteur. The platform changes how the program reads the system and acts on it.
It does not replace the application, the sampling loop, the preferences, the palette or the window.
The [porting rules](../infrastructure/porting.md) apply to all three systems.

## The window and the instance

Use the main window, its section selection, table, inspector views, history, settings and command registry.
Keep the user's choice of an integrated or separate title bar. Trame reserves space for the AppKit buttons.
Publish the applicable commands to the native menu bar. Recheck availability when a command arrives after polling events.
A stale selection cannot authorize a different action.

The command line accepts one leading LaunchServices process serial number.
Preserve `--section`, preferences and the demo. Route the second launch to the original instance with its requested section.
Read settings, choose the language and acquire the instance on a startup worker.
Validate each launch before confirming that the pending section or activation is visible to the window.
Quit supersedes a pending section. Reject new requests during shutdown and retain the profile name until writes finish.
Keep the wake handle valid until the instance stops. The window thread cannot wait on an instance socket.
If the wake handle cannot be retained, refuse the start. Never accept a command with no delivery path.
Close post admission before stopping producers. A worker blocked on a full post queue must be able to leave it.
Keep the window and its state until the queues drain. Retire row projections before releasing the readings they borrow.
Detach view and palette storage on the window thread. Join workers and finish writes while AppKit processes native events.
The DMG installs the bundle. An instance check can report that an instance answered. It cannot certify an installation.

## Data ownership

Readers run on workers. A snapshot owns its data until the next handoff.
A failed sample must not convert every live process into an exit.
Keep the last process list and show its stale status. Publish fresh machine readings even when the process list fails.
Pause starts at the latest CPU sample. A manual refresh during pause preserves the chosen point.
Compute the display order, summaries and lookup tables when the data changes.
Use the same selection, search and history rules as the other readers where the counters mean the same thing.

The sampling worker keeps the process histories, bundle catalog and machine counters between readings.
It computes the rankings and freezes a display copy before it asks the table worker for rows.
One window callback installs the matching counters, rankings, rows and selection. Until then, actions refer to
the previous display copy. A cancelled row request cannot invalidate that copy. Start the first reading after
the AppKit window has a destination for the completion. The first frame never waits for process enumeration.

The process view holds its pending reading across worker refusals. A row job borrows that reading until completion.
The next retry has its own deadline, independent of automatic sampling. Publication exchanges the reading for the old one.
The next sampling worker reclaims discarded and replaced readings. The shutdown worker reclaims the last ones
after the row jobs stop. Copy mutable text and histories into the reading's arena. Catalog strings are immutable
until the sampler stops. Copy the entry array because growing the catalog can move it.

If a complete list is missing, keep the last display and break the rate baselines. If a verified process lacks
metadata, stagger retries by PID. A retry can fill missing fields only for the same creation stamp.

Groups, the tree and actions use one parent index. Reject links through missing creation stamps, ended processes,
self links and newer parents. Equal stamps can occur at the clock's resolution. If they form a cycle, drop every
edge in the cycle. Keep the affected rows as roots. Walk the resulting forest with explicit storage so process
depth cannot exhaust the stack. A missing measurement sorts after measured values in either direction.

A counter that goes backwards breaks its rate interval. So does a refused read. Resume the rate after two
consecutive valid measurements. Do not plot unavailable values as zeros.

Libproc enumerates process identifiers. Treat a full buffer as possibly truncated.
A BSD reading supplies the name, parent, credentials and creation time even when task statistics are unavailable.
A process identifier alone does not establish identity. Recheck the creation time before a targeted operation.
Keep access denied, unsupported data and a process that exited distinct. A missing measurement is not a measured zero.
Explain which actions require ownership or permission. Do not retry with elevated privileges.

The Ventura [libproc declarations](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/libsyscall/wrappers/libproc/libproc.h)
and [record layouts](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/bsd/sys/proc_info.h)
fix the field widths and signedness.
The [task reader](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/osfmk/kern/bsd_kern.c)
returns CPU totals in Mach absolute time units. Convert the sum once with the
[Mach timebase](https://developer.apple.com/library/archive/qa/qa1398/_index.html) before computing rates.
Keep resident memory, private memory and physical footprint distinct.
Use [host counters](https://github.com/apple-oss-distributions/xnu/blob/xnu-8792.81.2/osfmk/mach/host_info.h)
for machine activity. Release each acquired Mach right even on a failed read.

## System-specific sections

Processes and properties use macOS identities, states and permissions.
Performance and Information show the counters and hardware that the operating system reports.
Services distinguish the launchd domain and job label. Startup distinguishes a persisted definition from a running job.
A system daemon is not a login item. Reading its definition confers no right to modify it.
Connections use the shared socket model when the operating system reports matching endpoints.
Report partial access on the affected section. Never substitute demo readings for missing live data.

## App activation

Bring app to front requests activation of one running app instance. It cannot pick a window. The process must
match a verified bundle's main executable in the current reading. The projection records one eligible target
per unambiguous group. A second live main process makes the group ambiguous even if the filter hides it.
Select the exact process row to request activation of one instance. A helper does not inherit activation from its parent.

The interface passes the exact PID and start stamp to a worker. It offers no action on stale rows or demo data.
The worker checks the stamp before and after looking up `NSRunningApplication` by PID. It requests activation
on that same ordinary application object, with no options. A failed check ends the request. The worker does not
try another PID, open a path, launch a bundle or inspect windows. AppKit decides whether to bring the app forward.
Cancel pending work when the process view becomes stale or the window starts closing.

## Proof

Use the same application and views for offscreen scenarios, demo screenshots and the installed bundle.
Test navigation, sorting, settings, section changes on a second launch and shutdown with work in flight.
Test refused actions and stale identities. Live tests can act only on their own identified child or their own disposable item.
Require the native runner to execute each intended test. A successful empty selection provides no evidence.
