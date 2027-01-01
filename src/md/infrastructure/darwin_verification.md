# macOS verification

A cross-compiled object proves what Formula emits. It does not prove that the SDK links it, a native reader runs, or AppKit presents the window.
Use the pinned Trame build and packaging actions. Add Inspecteur's IOKit and Security dependencies to the link for both application and test binaries.
Run targeted native tests with exact positive totals. Enable the desktop test define only in the test binary, for the plist fixtures.
Hold both Finder icon reads across pool shutdown and target destruction. Use barriers so the test observes the order directly.
Use detached threads on all platforms to control completion and launch refusal. On macOS also exercise the production GCD queue.
Test a failed native read while the other read remains blocked. Its wake must let the next visible row start.
Check the delivered pixels separately with Finder's system bundle. The shutdown tests must work without an IconServices response.
Run the Performance capture tests on the same runner before collecting live device rows.
The withdrawal test uses native windows without a renderer. Model the same host links as a live app:
Trame needs the designated main host as well as the window list to close both post queues before the worker runs.
Run the Health pulse pixel test separately. Its Metal frame checks the trace, blur and additive glow.
The installed window must draw the process list on Metal. A visible window alone can also pass with a CPU raster
and a full image upload. Check the renderer's draw calls after a current process projection reaches the window.
Keep CPU frame costs separate from GPU completion and display latency. Record the costs without a timing threshold.
Separate the first ready Processes submission because startup work can dominate a short capture.
Keep sums and per-stage maxima for later submissions in constant space. Omit timings for empty groups.
Record the latest window totals even outside Processes. Metal display callbacks can arrive after a page change.
Never assign a callback to a page or frame, or wait for pending callbacks at shutdown.
Keep the handler check and installation flags with the last window totals. A callback without a valid
presentation time can also mean a dropped frame. Only the independent WindowServer check proves visible pixels.

Only the separate section capture executable enables Metal clocks. Build it with `--release` and omit `DEBUG=true`
so the measurements exclude debug costs. Keep ordinary debug and release builds and tests free of these clocks.
The application still requires an explicit statistics request.
Copy numeric samples during the window callback. Format and print them on the shutdown worker.
Count only committed frames. A pending drawable can leave the preceding frame's statistics intact.
Keep the first ready submission separate. For later submissions, keep sums and two complete samples:
the longest UI submit and the longest interval from drawable request to recording entry. Keep the first sample on a tie.
The worker's nextDrawable call runs inside the request interval. The interval also includes scheduling and
the return to the render loop. Adding either duration to UI submission time would misrepresent the work.
Keep intermediate texture creation, composition, commit, recording and upload allocations with each selected frame.
Missing recording data must remain distinct from a measured zero. Recording usually belongs to draw.
Keep the diagnostic prefix on each line so the capture filter can pass only these counters.
Run the capture with `--first-frame`. The same window must report one first submission before the final costs.
Check both lines after the process exits, without forwarding the rest of the log. This exercises the report worker
and the Processes callback together. A delayed drawable must preserve both.
The name cell also exists in Mission Control. Wait for the process counts from a current projection
after a submission, then require a name cell. Keep a zero draw count as a failure even if later frames draw.
Report a missing submission separately from a submitted frame with no draws. In the latter case the first
frame's instance and batch counts distinguish empty content from a rejected group. Do not copy the application
log to CI: it can contain process names and the private DevTools endpoint.
Run each table initializer against the production registry and an empty profile. A saved layout can hide a missing default.
Check the app's native signal dispatch with one owned child. A stale start stamp must leave the child alive.
Run process and launchctl probes on a worker. Earlier window tests can mark the runner as the interface thread.
Use the same literal launchctl response for parser and process identity checks. Check the service target, state and PID before testing PID reuse.
Probe the system domain through the application reader and prepare its unfiltered projection on a worker.
Report only the read result, parser stage, line and column tab count on failure. Never log any part of the launchctl response.
Probe the live Darwin network reader on a worker. Require a named loopback interface in the inventory and a matching counter record.
Zero traffic is valid. Report only fixed failure messages, with no machine data.

Capture all seven sections from the dedicated release executable on the CI runner. Use real readers, isolated settings and the Trame DevTools connection.
Wait for evidence of a published result in each section before taking its picture. Some providers have valid empty results or report limited access.
For Performance, require both the CPU graph and the first network interface row from the live snapshot.
The CPU graph can appear before the interface inventory. The English capture profile lets the tool recognize
the list's existing empty-inventory label and wait for it to disappear within the original 30-second budget.
The label only describes the displayed inventory. It cannot distinguish an empty provider result from a failed read.
Search within the device scroll region. Virtualization can omit a row, or build it outside the clip as overscan.
Read the row, viewport and offset from the same DevTools tree. Keep that tree in memory and report only fixed
states and numeric evidence. Require the complete row inside the actual viewport before taking the picture.
Search by half a viewport while the row is absent so adjacent observations overlap. When the row is built,
aim for its center. After each wheel action, wait for the interface to settle and verify offset movement.
Use the same deadline for publication, scrolling and geometry checks. Distinguish an empty inventory,
a row still missing at the end of the list, a stalled scroll, invalid geometry and a budget that expires mid-search.
Lock Services to the system domain in the capture profile. Require a current, successful projection with visible jobs.
On timeout, identify the Services stage without printing any DevTools box text.
Run capture after a failed native test if the debug build succeeded, so the two checks can diagnose different stages.
Require both checks before packaging.
For Mission Control, the existing CPU graph's readiness ID requires a measured history point. An empty graph cannot satisfy the wait.
Use the app's own DevTools listener to make a connection observable. Never change launchd or Login Items.
Close through the checked DevTools connection and verify normal exit. On failure, stop only the child that the tool started.

Verify the release bundle independently. Trame installs from the mounted image into a temporary directory, verifies its signature,
runs the version command, then checks the native window and its closure. Keep the decorated installed window separate from the section captures.
Launch with a process serial number and a fresh profile. Require the Processes section to show rows
from the current reading and projection. A first frame, a pending search or the Settings page cannot pass.
The images contain live readings from a disposable runner. They belong in CI artifacts, not in the repository or on the public site.
