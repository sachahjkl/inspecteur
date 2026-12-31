# Configuration

Inspecteur reads its preferences from `$XDG_CONFIG_HOME/FromentSoftware/Inspecteur/prefs` on Linux and `%APPDATA%\FromentSoftware\Inspecteur\prefs` on Windows (a line `name<TAB>value` each, after the
first line). The settings (Ctrl+, or the title bar's button) show them on a page, searched as you type, each change
applied at once; the layouts of the tables are not there (the tables set them). `inspecteur prefs` lists them all with their
values. `--pref name=value` sets one for a single run:

```sh
inspecteur --pref appearance.mode=light --pref processes.refresh_ms=2000
```

## The common settings

The look, the text and its fonts, the scrolling, the input, the delays and menus, the rendering, the updates and where
messages show are the settings every program of trame has, with the same names: its
[docs/settings.md](https://github.com/sachahjkl/trame/blob/main/docs/settings.md) lists them with their defaults.
The ones Inspecteur reads itself, with their defaults:

| Name | Inspecteur's default | What it does here |
|---|---|---|
| `appearance.theme` | Graphite | The window's colours: a theme of trame by its name (Graphite, Midnight, Nord, Gruvbox, Tokyo Night, Catppuccin...), or one of the user's own themes (below). The title bar's colours button lists them too. |
| `appearance.mode` | system | The theme's version: `system`, `dark` or `light`. Ctrl+Shift+L switches light and dark. A theme of one version (Graphite is dark only) gives way to Silver when the other version is chosen. |
| `appearance.finish` | machined | How surfaces are drawn: `machined`, `edged`, `flat`, `gradient` or `glass`. |
| `appearance.font_size` | 14 | The text size at a zoom of 100 %, in logical pixels (10 to 24): every size of the window follows it. |
| `appearance.zoom` | 1 | The zoom of the window. Ctrl+wheel, Ctrl+= and Ctrl+- change it, Ctrl+0 sets it back; Inspecteur keeps it for the next start. |
| `window.system_title` | false | The window's title bar drawn by the system in place of Inspecteur's own; changed at once where the desktop lets it. A desktop that draws none (GNOME) keeps Inspecteur's. |
| `update.auto` | true | Check for updates at startup and then daily. Eligible installed copies install updates automatically. Choose Restart now to use the update at once. |
| `update.base_url` | the latest GitHub release | The source of the signed update manifest and download. Inspecteur reads it at startup. |

On macOS, install Inspecteur in Applications or in the Applications folder in your home folder.
The installed app checks and replaces the whole bundle. A copy in the Nix store gets updates from Nix.
| `general.messages` | system | Where Inspecteur says what it did (copied, a licence registered): the system's notifications, the window, or nowhere. |

`general.menu` and `general.autostart` are registered but no page shows them: the install (`inspecteur --install`, the
install's dialog, the settings' Installation page) puts the menu entry in place, and Inspecteur does not start with the session.

`keys.custom` and `keys.aliases` (the settings' Keys page) hold the keys and the aliases you set from the command palette:
Ctrl+Enter on a command records a key for it, Alt+Enter makes the letters typed its alias. Each names a command by its
id, the command's name in lower case with `_` between words (`show_processes`, `end_task`, `journal_window`). The
reset of a field removes them all.

An older Inspecteur kept its files in `inspecteur` folders (`$XDG_CONFIG_HOME/inspecteur`, `$XDG_STATE_HOME/inspecteur`,
`$XDG_CACHE_HOME/inspecteur`). The first start of this version moves each to `FromentSoftware/Inspecteur`. A folder
whose new name exists already stays where it is.

The user's own themes are in `$XDG_CONFIG_HOME/FromentSoftware/Inspecteur/themes.txt`: the settings' Appearance page shows its path
under the themes' cards; a click makes it (with its instructions in comments) and opens it. A change to it is shown in
the next two seconds.

Where each dialog and each panel is shown (a dialog, floating in the window, in a window of its own, docked), the sizes
the user gave them, the layout of Mission Control and of the Services section, and which ones were open at the last
quit are kept in `$XDG_STATE_HOME/FromentSoftware/Inspecteur/views.txt` (trame's views). It is not a preference: deleting it
puts every one of them back as at the first start.

## Inspecteur's settings

In Services, Startup, and Connections, use the header menu to show or hide columns.
The first column is always visible. An empty visibility setting uses the default columns.
To write a column key, use its English title in lowercase and replace spaces with underscores.

| Name | Default | What it does |
|---|---|---|
| `processes.columns` | pid,user,cpu,cpu_graph,memory,read,write,threads | The columns of the Processes table besides the name, apart by commas: `pid`, `ppid`, `user`, `state`, `nice`, `cpu`, `cpu_graph` (the CPU of the last 30 seconds, a bar per sample in the colours of the load), `memory` (private memory), `resident` (Working set on Windows), `gpu`, `gpu_memory`, `read`, `write`, `threads`, `started`, `command`, `executable`; plus on Windows `commit`, `handles`, `session`, `integrity`, `efficiency` (EcoQoS) and `package` (UWP). A right click on the table's header (or Ctrl+Shift+C) changes them. |
| `processes.widths` | (empty) | The widths of the columns that were resized, in ems, apart by commas (`pid=6,command=30`). Dragging the line before a column's title changes them. |
| `processes.order` | (empty) | The order of the Processes table's columns after the name, apart by commas (`cpu,pid,user`). Dragging a column's title sideways changes it. |
| `processes.sort` | name | The column the processes are sorted by (one of `processes.columns`, or `name`; `none`: by PID, as they are read). A click on a title sorts by it, a second the other way, a third gives `none`. |
| `processes.descending` | false | Sort from the largest (or from Z) down. |
| `processes.refresh_ms` | 1000 | How often the processes and the machine are read again, in milliseconds (250 to 10000): a point of the Performance section's graphs each time, so that their span is 60 times this period. The title bar's refresh menu (Ctrl+Shift+R) changes it; Ctrl+Space pauses the refresh and resumes it (a pause is not kept). |
| `processes.view` | apps | How the processes are listed: `apps` (the apps' groups, then the background processes) or `tree` (every process under its parent). Ctrl+T switches them. |
| `processes.pinned` | (empty) | The apps and processes pinned over the others, by name, apart by commas. Alt+P pins or unpins the selected row. |
| `processes.summary` | true | Show the summary of the machine over the Processes table: CPU, memory, disks, network, the first GPU, the processor's temperature and the pressure (the share of the time tasks waited), each with its last minute; a click shows the device in Performance. Ctrl+B shows or hides it. |
| `services.manager` | system | Linux: the systemd manager (`system` or `user`). macOS: the launchd domain (`system`, `user`, or `gui` for the graphical login session). |
| `services.filter` | services | Windows: which entries the Services section lists: all Win32 services (`services`), shared `svchost` services (`shared`), or kernel and file-system drivers (`drivers`). |
| `services.columns` | (empty) | Visible Services columns, as comma-separated keys. |
| `services.widths` | (empty) | Resized Services column widths in ems (`pid=8`). Drag the line before a column's title to resize it. |
| `services.order` | (empty) | The Services column order, as comma-separated keys. Drag a column's title to move it. |
| `services.sort` | name (Linux and Windows), label (macOS) | The Services sort column. Prefix its key with `-` for descending order. |
| `services.journal_boot` | true | Linux: the details' journal shows this boot's entries alone; `false`: its last entries, from any boot. Alt+B switches it. |
| `services.journal_level` | all | Linux: the entries of the details' journal shown: `all`, `warnings` (and worse) or `errors` (and worse). Alt+L goes through them. |
| `services.journal_follow` | true | Linux: read the details' journal again every 2 seconds while it is shown: new entries come in at the end. Alt+F switches it. |
| `services.eventlog_level` | all | Windows: the Event Log entries shown in the service details pane: `all`, `warnings` (and errors), or `errors` only. Alt+L cycles them. |
| `services.eventlog_follow` | true | Windows: read the Windows Event Log again every 3 seconds while the details pane is shown. Alt+F switches it. |
| `startup.columns` | (empty) | Visible Startup columns, as comma-separated keys. |
| `startup.widths` | (empty) | Resized Startup column widths in ems. |
| `startup.order` | (empty) | The Startup column order, as comma-separated keys. |
| `startup.sort` | name (Linux and Windows), label (macOS) | The Startup sort column. Prefix its key with `-` for descending order. |
| `connections.columns` | (empty) | Visible Connections columns, as comma-separated keys. |
| `connections.widths` | (empty) | The widths of the Connections table's columns that were resized, in ems (`remote_address=20`). |
| `connections.order` | (empty) | The order of the Connections table's columns, apart by commas (`process,state,remote_address`). |
| `connections.sort` | process | The column the sockets are sorted by: `process`, `pid`, `protocol`, `local_address`, `remote_address` or `state`; a `-` before it for the largest (or Z) first. |
| `connections.refresh_ms` | 3000 | How often the sockets are read again while Connections or Mission Control is shown, in milliseconds (1000 to 60000). A reading goes through every process's open files: a longer period costs less. |
| `services.refresh_ms` | 3000 | How often the services are read again while their section is shown, in milliseconds (1000 to 60000). |
| `view.section` | processes | The section shown at the start: the one shown last (`mission control`, `processes`, `performance`, `services`, `startup`, `connections`, `information`). `--section` shows another. |
| `performance.cpu_view` | overall | The CPU's page in Performance: one graph for all the processors (`overall`), or one per logical processor (`logical`). Ctrl+G switches them. |
| `setup.choice` | (empty) | What was answered to the install's dialog: `installed`, `standalone` (this copy runs on its own: not offered again), or dismissed for a version. |

## The licence

Inspecteur is free. A licence says that its holder supports its work; it changes nothing of what Inspecteur does. The
settings' General page shows it: who it is registered to, or a link to buy one, a field to paste the key, **Choose a
file…** and **Remove the licence**. The key is checked on the computer, with no network, and kept in
`$XDG_CONFIG_HOME/FromentSoftware/Inspecteur/licence.inspecteurlicence`. The shop is not open yet.
