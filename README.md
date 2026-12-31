<h1 align="center">inspecteur</h1>

<p align="center"><b>What runs on your computer, at a glance.</b></p>

Inspecteur is a system monitor and task manager for Linux (Wayland first), Windows (10 / 11), and macOS (13 or later on Apple Silicon): what runs, what it uses,
which services and sockets it has, what starts with the session, and a way to end it. It is one small native program,
written in [Formula](https://github.com/sachahjkl/formula) on [Trame](https://github.com/sachahjkl/trame). Its window comes up
in about 270 ms on Linux, and it uses about 1 % of one core while it refreshes its table each second.

Inspecteur is not a port, but it is strongly inspired by [TaskSlinger](http://taskslinger.net): a task manager of that
quality is what Linux lacked. Its sections are the same six: Processes, Performance, Services, Startup, Connections and
Information.

![inspecteur's window](docs/screenshots/processes.png)

## macOS

Inspecteur shows Mission Control, Processes, Performance, Services, Startup, Connections, and Information.
Processes groups apps by bundle and can show the process tree. Inspecteur checks a process's identity before sending a signal.
Use **Bring app to front** on a running app's process or on a group with one app instance.
If the group contains multiple instances, expand it and select the process. macOS decides whether to bring the app forward.
Permissions can limit process details and socket ownership. Performance lists Metal devices without system-wide GPU counters.
Services shows launchd jobs and their details. Startup shows LaunchAgent definitions and can open Login Items.
Use Finder to install or remove Inspecteur. Use Settings > Updates to check for updates.

## Linux and Windows features

- **Mission Control** (Ctrl+1): the whole machine on one page, in panels you arrange: the machine's tiles and graphs,
  what the diagnosis says, the busiest processes by CPU and by memory, the failed services, the network's sockets, what
  starts with the session, the system. A right click at a panel's top (or on its tab) moves it: to another zone or
  stack, floating in the window, in a window of its own, to an edge of the window; drag a tab to a square that shows
  where it lands; resize the zones and the stacks; close a panel and bring it back from the panels' menu; the layout as
  at first. The layout is kept, and the panels left in windows of their own open there again.

  ![Mission Control](docs/screenshots/mission_control.png)
- **Processes**: name with the app's icon, PID, user, CPU %, private memory, disk read and write rates, threads, and more
  columns on a right click of the header (Ctrl+Shift+C): parent, state, priority, resident memory (Working set on Windows),
  GPU %, GPU memory, start time, command line, executable; on Windows also commit charge, handles, session ID, integrity
  level, Efficiency mode (EcoQoS), and UWP package. Read again each second; on Windows all processes are read in one
  `NtQuerySystemInformation` call into a reused buffer. The refresh pauses (Ctrl+Space) and goes faster or slower from the
  title bar (Ctrl+Shift+R).
- **Apps and background processes**: a process that the desktop knows (desktop entry on Linux, visible window or Start Menu
  shortcut on Windows) is an app; the processes under it are in its group. A launcher (env, sudo, flatpak, systemd-run...)
  or an interpreter (Python, Node, a shell...) is never taken for an app. Or **every process under its parent**: Ctrl+T.
- **End task** (Delete) asks a process to end (`SIGTERM` on Linux, `WM_CLOSE` then `TerminateProcess` on Windows); **Kill**
  (Shift+Delete) ends it at once; **End process tree** (Ctrl+Delete) ends it and every process under it. Every action verifies
  `(PID, creation time)` on the open handle so a reused PID is never hit, and refuses critical or protected (PPL) Windows
  processes with an explicit reason. **Select many rows** in every table with Ctrl and Shift clicks, Shift and the arrows,
  or Ctrl+A: what changes something acts on all of them, after one question that counts them; Properties and the other views
  of one thing stay on the row of the cursor.
- **Suspend or resume** (Ctrl+P), **the priority** (Ctrl+Up, Ctrl+Down), **the affinity** (Ctrl+Shift+A, processor-group
  aware beyond 64 CPUs on Windows), **Efficiency mode (EcoQoS)** (Alt+E on Windows), **Analyze wait chain** (Alt+W on
  Windows), **Go to service** (Ctrl+Shift+S), **Search online** (Ctrl+Shift+F), **Create dump file** (Ctrl+Shift+D: `gcore`
  on Linux, `MiniDumpWriteDump` on Windows). **Properties** (Alt+Enter, Enter): on Linux threads, open files, modules, and
  environment; on Windows seven native tabs adding Security & Resources (integrity, elevation, PPL, GDI/USER objects,
  kernel pools, token privileges), Wait Chain Traversal deadlock detection, Handles, and WOW64/64-bit PEB Environment.
  Inspecteur does not suspend itself, what it runs under, or the desktop compositor (`dwm.exe` on Windows).
- **Performance**: CPU (overall or per logical processor across processor groups, with core temperatures where reported),
  memory (RAM, swap/pagefile, system cache, paged and non-paged pools), disks, network interfaces, and GPUs (NVML and DRM
  on Linux; DXGI, all-vendor PDH GPU engine/memory counters, and optional NVML on Windows), sixty readings of history each.
- **Services**:
  - **Linux**: systemd's system and user services over D-Bus, unit file details, and live journald viewer with detachable
    journal windows (Ctrl+Shift+J).
  - **Windows**: Service Control Manager services, shared `svchost` groups, and drivers; Start, Stop (with active dependent
    warnings), Restart, Pause, Continue, and 4 startup types (including Automatic Delayed); PPL protection status; and a
    filterable Windows Event Log viewer (`wevtapi.dll`) with detachable Event Log windows.
- **Startup**: on Linux XDG autostart entries and user systemd services; on Windows the HKCU and HKLM `Run` keys (HKLM's 64-bit and 32-bit
  views), User and Common Startup folders (`.lnk`), Task Scheduler logon tasks, and synchronized `StartupApproved`
  enable/disable state matching Windows Task Manager.
- **Connections**: every TCP and UDP socket, IPv4 and IPv6, with its process; End task, Kill, Open in Processes.
- **Information**: the system, processor, memory, GPUs, disks and volumes, network interfaces, displays, and batteries (with
  Windows edition/build, elevation status, SMBIOS, DXGI, NTFS/ReFS volumes, EDID, and battery health). **Copy all** copies
  it as text.
- **Every action has its key**, said in its menu line and its button's tooltip. The **command palette** (Ctrl+K,
  Ctrl+Shift+P) finds any action or section by its words, and a setting; `@` in it goes to a process or a service.
  Send a signal, Set the priority and Refresh speed ask their value in it. Shift+Enter on an action shows its button.
  **F1** lists every key.
- **Sort** by any column: click its title; click again to reverse, a third time for the rows as they are read. **Move a
  column** by dragging its title sideways. Hold **Ctrl** to stop the refresh while you look (the footer says so).
  **Filter as you type**, wherever the keyboard is: the filter filters the section shown. The tables keep their widths,
  the order of their columns and their sort; the window opens on the section shown last, the CPU's page as it was left.
  A text too narrow for its place shows it whole when the pointer rests on it.
- **Install and updates**: a downloaded copy installs itself for the user (the program, its menu entry with an action
  per section, its icons, and on request the PATH); the installed copy updates itself from the signed releases. On NixOS
  a classic install runs by itself; the Nix package is installed and updated by Nix.
- **In place of Task Manager** (Windows): a box of the install makes Ctrl+Shift+Esc, the taskbar's Task Manager and
  Ctrl+Alt+Del's open Inspecteur. Windows asks for an administrator, because the change is the same for every account;
  Inspecteur keeps a copy in Program Files for it, which opens your own install. Unticked or uninstalled, Task Manager
  comes back.
- **Dialogs and panels where you want them**: Properties, the affinity, "Why is it slow?", the service's details, a
  journal and Mission Control's panels each float in the window, go to a window of their own, or dock at an edge, from
  the small icon of their header, their menu (a right click on it) or the palette. Each is shown as it was left.
- **Settings** (Ctrl+, or the title bar's button): every preference on a page, searched as you type, applied at once.
- **Themes**: every theme of trame, light or dark (Ctrl+Shift+L); the zoom with Ctrl+wheel, Ctrl+=, Ctrl+- and Ctrl+0.
- **One Inspecteur at a time**: a second start shows its section in the one that runs.

![a group open and the row's menu](docs/screenshots/menu.png)

![a failed service's journal: warnings and worse, an entry whole](docs/screenshots/services_journal.png)

| | |
|---|---|
| ![Performance](docs/screenshots/performance_cpu.png) | ![Properties](docs/screenshots/properties.png) |
| ![Services](docs/screenshots/services.png) | ![Startup](docs/screenshots/startup.png) |
| ![Connections](docs/screenshots/connections.png) | ![Information](docs/screenshots/information.png) |
| ![The command palette](docs/screenshots/palette.png) | ![The keys](docs/screenshots/shortcuts.png) |
| ![Every process under its parent](docs/screenshots/processes_tree.png) | ![A kill of three processes, asked first](docs/screenshots/kill_confirm.png) |

The pictures show the demo's made-up machine (`inspecteur --demo`), not a real one.

## Use

| Key | |
|---|---|
| typing, Ctrl+F | filter the section shown; Escape clears the filter |
| Ctrl+K, Ctrl+Shift+P | the command palette (its edges and corner resize it); it also moves each open dialog or panel |
| F6, Shift+F6 | the keyboard to the next or the previous area: the page, each panel, each floating view |
| F1 | every key |
| Ctrl+1 to Ctrl+7, Ctrl+Tab, Ctrl+Shift+Tab | show a section (Ctrl+1: Mission Control), the next, the previous |
| F5 | read the section again now |
| Ctrl+Space, Ctrl+Shift+R | pause or resume the refresh; its speed |
| Ctrl+wheel, Ctrl+=, Ctrl+-, Ctrl+0 | zoom in, out, 100 % |
| Up, Down, Page Up, Page Down, Home, End | move in a table (Ctrl+Home, Ctrl+End while the filter has text) |
| Ctrl+click, Shift+click, Ctrl+Shift+click | the row added or taken out; the range from the last row clicked; the range added |
| Shift with the moves, Ctrl+Shift with the moves | the range to the cursor; the range added to what is selected |
| Escape on several rows | the cursor's row alone; Escape again clears the filter |
| Menu, Shift+F10, a right click | the row's menu |
| Enter, a double click | the row's default action: open an app's group or a process's Properties, Open in Processes, Open file location |
| Ctrl+Shift+L | light or dark |
| Ctrl+, | the settings |
| Ctrl+Shift+I | the install: install, repair, uninstall |

| Section | Keys |
|---|---|
| Processes | Delete End task, Shift+Delete Kill, Ctrl+Delete End process tree (each on every row selected), Ctrl+A Select all, Ctrl+P Suspend or resume, Ctrl+Up and Ctrl+Down the priority, Ctrl+Shift+A Set affinity, Ctrl+Shift+S Go to service, Ctrl+Shift+F Search online, Ctrl+Shift+D Create dump file, Alt+Enter Properties, Ctrl+O Open file location, Ctrl+C Copy command line, Right and Left open and close a group, Ctrl+T the tree or the apps, Ctrl+Shift+C Columns |
| Properties | Ctrl+Tab and Ctrl+Shift+Tab the tabs, Ctrl+F the filter of a list, Ctrl+P, Delete, Shift+Delete, Ctrl+Up, Ctrl+Down, Ctrl+Shift+A as in Processes, Escape closes |
| Performance | Up and Down the devices, Ctrl+G one graph per logical processor |
| Services | Ctrl+S Start, Delete Stop, Ctrl+R Restart, Ctrl+E Enable, Ctrl+D Disable, Enter Open in Processes, Ctrl+C Copy name, Ctrl+I the details and the journal, Ctrl+O Open unit file, Ctrl+U System or User; the journal: Ctrl+J search, Alt+L all, warnings, errors, Alt+B this boot or every boot, Alt+F follow, Alt+C copy the entries shown, Alt+Shift+C copy the entry, Ctrl+Shift+J the journal in its own window (closing the window puts it under the table; Ctrl+W closes it) |
| Startup | Ctrl+E Enable, Ctrl+D Disable, Space toggles, Enter Open file location, Ctrl+C Copy command |
| Connections | Delete End task, Shift+Delete Kill, Enter Open in Processes, Ctrl+C Copy address |
| Information | Ctrl+C Copy all |

CPU % is a share of the whole machine: 100 % is every core busy. Preferences: [docs/configuration.md](docs/configuration.md).

## Install

- **Mac (Apple Silicon, macOS 13 or later):** Download the DMG and its `.sha256` file from the [latest release](https://github.com/sachahjkl/inspecteur/releases/latest).
  In Terminal, run `shasum -a 256` followed by the DMG path. Compare the result with the hash in the `.sha256` file.
  If the checksum matches, open the DMG and drag Inspecteur to Applications. To update, replace the existing app.
  The app has an ad hoc signature. Apple has not notarized it. macOS can block the first launch.
- **Linux archive**: `inspecteur-<version>-linux-x64.tar.gz`, one program. At its first start it offers to install itself
  for the user (or `./inspecteur --install`): the program in `~/.local/share/inspecteur`, its menu entry and its icons. The
  installed copy updates itself from the signed releases (`update.auto`). It needs a Wayland desktop, Vulkan and fontconfig.
  On NixOS the install builds the libraries it needs with `nix-build` and points the copy at them.
- **Windows archive**: `inspecteur-<version>-windows-x64.zip` (`inspecteur.exe` and console launcher `inspecteur.com`).
  At first start it offers to install itself for the user (`inspecteur --install`) with Start Menu shortcuts and signed
  self-updates. No silent elevation is performed; actions that require Administrator privileges report it plainly.
- **Nix**: Run `nix run github:sachahjkl/inspecteur`. The flake fetches Trame separately.
  If Nix cannot find the system Vulkan driver, use [nixGL](https://github.com/nix-community/nixGL).

## Installation commands on Linux and Windows

| | |
|---|---|
| Settings > Installation | where the install is, its version, its pieces: Install, Repair, Upgrade, Uninstall |
| `inspecteur --setup` | the install's dialog: Install, Repair, Upgrade, Uninstall, Open the installed copy |
| `inspecteur --install` | installs this copy for the user |
| `inspecteur --uninstall` | takes the install away; the preferences stay |

A copy that runs from the Nix store is the Nix package's: Nix installs and updates it, and nothing is offered. To open
Inspecteur with Ctrl+Shift+Escape, bind that key to `inspecteur` in the desktop's keyboard settings.

## Build

For Apple Silicon, see [macOS development](docs/development.md#macos).

```sh
git clone --recurse-submodules <this repository> && cd inspecteur
nix develop
./build.sh release      # build/inspecteur
```

Every step of the project is a command of `tools/inspecteurtool`: `build`, `test`, `check`, `live` (the real program in a
headless sway), `shots`, `bench`, `logo`, `desktop_files`, `notices`. See [docs/development.md](docs/development.md).

## Documentation

- [Configuration](docs/configuration.md): every preference.
- [Architecture](docs/architecture.md): how the processes, services, sockets and the rest are read and shown.
- [Intent](src/md/README.md): why the code has its shape, the decisions and the refused alternatives; what a port to
  Windows writes.
- [Development](docs/development.md): building, testing, `inspecteurtool`.

## Licence

MIT, see [LICENSE](LICENSE). The program embeds and links works under their own licences (trame, its fonts, the
[Lucide](https://lucide.dev) icons, the text library's Rust crates): see
[THIRD-PARTY-NOTICES](THIRD-PARTY-NOTICES).
