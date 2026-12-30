# macOS Startup

Startup lists definitions from the current user's, local and Apple LaunchAgents folders. A full definition path identifies a row. A label can occur in more than one folder, and an unreadable file still has a path. See Apple's [launchd.plist manual](https://github.com/apple-oss-distributions/launchd/blob/main/man/launchd.plist.5).

The Startup worker reads bounded files with Apple's [property list API](https://developer.apple.com/documentation/corefoundation/cfpropertylist). It keeps the label, executable and definition facts. It does not expose arguments or environment variables. A refused file or folder does not discard the other scopes. A plist is not evidence that an agent is loaded, running, enabled or approved. Services owns job state.

The worker treats a symbolic link as a definition path with no readable metadata. It never resolves that path, even for Home Manager or Homebrew. It also refuses symlinks in a LaunchAgents folder path. Resolving arbitrary targets can read unrelated files or reach a remote volume. A link row can open its containing folder in Finder so the user can locate the link itself. This action never submits the link or its target to Finder.

The worker builds the table data and prepares the row positions. The window applies only a projection that matches the current filter and sort. An obsolete projection can supply its snapshot to the next request, but cannot move the cursor. The cursor stays on its definition path if that path remains visible. A refresh during work stays queued.

Mission Control opens Startup at the chosen definition path. It keeps the filter if the current projection shows that path. Otherwise it clears the filter and waits for a matching projection. The menu closes if its path leaves the current snapshot. A deferred selection expires if the next matching projection lacks that path or arrives outside Startup.

Trame reserves replies for projections and desktop actions. The task lifetime owns the two busy flags, so a lost
reply can release its flag after close without accessing the window or its table.

The Startup fixtures prepare projections on workers and publish them in headless builds. A filter change can scroll
the list, so publication needs the current UI state even before the list has a box. Keep plist decoding, file fixtures
and their cleanup on workers, even when an earlier test marked the runner as an interface thread.
Give the table and Mission Control explicit shares of the test window. The default row measures its text
before its percentage-sized children. An empty row can leave the label with zero width.

The demo has its own synthetic definitions for Startup and Mission Control. The demo performs no Finder, clipboard or Login Items actions.

Use Finder to select the definition. Use [SMAppService](https://developer.apple.com/documentation/servicemanagement/smappservice/opensystemsettingsloginitems()) to open Login Items. Apple exposes approval for an app's own services through Service Management. Use System Settings for the system's list and controls for other apps. Do not query private stores or offer a toggle in Inspecteur.
