# Changelog

All notable changes to inspecteur are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the versions follow [semantic versioning](https://semver.org/).

## [0.38.6] - 2027-01-02 12:31

### Changed
- **Manage your licence in Settings.** Select the trial status to open Licence. You can replace your licence or confirm its removal. If verification fails, your current licence stays active.

## [0.38.5] - 2027-01-01 15:52

### Fixed
- **Download links.** The website kept its 0.38.2 links after the 0.38.4 release. This release updates the links for all three platforms.

## [0.38.4] - 2027-01-01 14:19

### Changed
- **Release downloads.** Version 0.38.4 includes the seven-day trial, Mac installation artwork and text field fixes from the unpublished version 0.38.3.

## [0.38.3] - 2027-01-01 12:57

### Added
- **Seven-day trial.** The Licence page shows the time left. All features remain available after the trial expires.

### Changed
- **Mac installation.** Finder shows Inspecteur beside the Applications folder. The background shows where to drag the app.

### Fixed
- **Single-line fields.** Text stays visible as you type. On Windows, the caret and selection stay aligned with the text while fonts load.

## [0.38.2] - 2027-01-01 07:24

### Fixed
- **Quit during icon loading**: On macOS, Inspecteur closes without waiting for Finder icons to load.
- **Network devices on macOS**: Keep the last complete list of network interfaces when a system read fails.
- **Keep the last edit when leaving Settings.** The current edit is validated before Settings closes.
An import stops at the last applied row.
- **Keep opening and closing responsive.** Inspecteur prepares preferences before opening the window.
On quit, the main window and detached windows leave the screen before Inspecteur waits for its workers.
Inspecteur saves the final window placement and cancels any restart if it cannot save the preferences.
It also retries preferences that were not yet queued and reports write errors while readings are paused.

## [0.38.1] - 2026-12-31 18:26

### Added
- **Updates on Apple Silicon.** Inspecteur verifies and installs updates to the app bundle. Restart Inspecteur from Settings or the status bar when the update is ready.
- **Download Inspecteur for Mac.** The site offers a DMG and its SHA-256 checksum for Apple Silicon on macOS 13 or later.
Apple has not notarized the app. macOS can block the first launch.

### Changed
- **Choose a download on the home page.** On a desktop, the button downloads the file for your system.
Use the arrow to choose another file. On mobile, the button opens the full list.

### Fixed
- **Quit on macOS**: Inspecteur hides its windows as soon as it accepts Quit, while it finishes saving and cleaning up.

## [0.38.0] - 2026-12-31 04:40

### Added
- **macOS Metal diagnostics**: The optional frame report counts callbacks without a display time. Section captures separate worker acquisition from UI submission and show the frames with the longest delays after startup.
- **Bring app to front on macOS**: Request activation of a running app from its process row or a group with one app instance.
- **Process actions and properties on macOS.** Group processes by app bundle or show the process tree. Open properties for an identified process and send signals when macOS allows it.
- **Native monitoring sections on macOS.** View the machine in Mission Control, inspect performance and socket readings, and see hardware and session information. Services shows launchd jobs. Startup lists LaunchAgent definitions.
- **macOS launch and quit.** A second launch brings the running copy forward. Use `--status` to check if it answers and `--quit` to close it. The monitor loads the catalogues for the language reported by Trame before opening the window.
- **macOS window controls and menus.** Use the unified title bar and the View and Go menus to control sampling and switch sections.
- **Process monitoring on macOS.** On Apple Silicon with macOS 13 or later, sort and refresh the process list. If enumeration fails, Inspecteur keeps the last list and continues to show new machine readings.

### Changed
- **Clearer interface text**: Inspecteur uses shorter panel, journal, and status text, including clearer messages when an action fails.
- **Rysana Mono is the default monospace font.** If you selected another font, the application keeps your choice.

### Fixed
- **First-frame diagnostics**: `--first-frame` reports the first submission of the main window, even if Metal needs another turn to acquire its first drawable.
- **macOS window menus**: Publish native menus after frames and restore Metal submission reporting for the Processes section.
- **Window updates on Apple Silicon.** Metal draws the process list, graphs and menus directly on the GPU.
Inspecteur can process input while it waits for the next drawing surface.
- **Quit on macOS**: Inspecteur enters shutdown without starting another read or frame after it takes Quit.
- **Process identity on macOS.** Inspecteur rejects incomplete process records and invalid start times.
If it cannot verify a process, it withholds the controls and the names of its socket owners.
- **Services on macOS**: Reject incomplete launchd readings without replacing the last complete list. Report when Inspecteur cannot prepare the Services rows.
- **macOS menu order**: Inspecteur applies earlier input before a menu action and checks that the action still applies to the current view.
- **Network interfaces on macOS**: Performance shows the interfaces reported by macOS and reads their received and sent byte counters.
- **Services on macOS**: Inspecteur reads the aligned columns in `launchctl print`. Jobs without a numeric exit status keep that field empty.
- **Table layouts.** Services, Startup, and Connections remember which columns you show or hide.
- **macOS process view.** The summary and process table stay separate when the window narrows.

## [0.37.0] - 2026-12-18 14:41

### Changed
- **Read process activity at a glance.** Each measurement has a full-width graph. Settings opens on process sampling and display.
On narrow windows, the process name keeps more space. Scroll sideways to see the last columns.

## [0.36.4] - 2026-12-17 22:18

### Fixed
- **Windows callbacks.** Opening the Event Log and receiving readings or palette results no longer interrupt the interface.

## [0.36.3] - 2026-12-17 22:02

### Fixed
- **Windows builds.** The project tool now links the thread wait and wake functions that Formula 0.23.0 uses.
- **Show its window on Wayland.** Bringing a window to the front no longer closes Inspecteur.
- **Process and service timestamps.** Opening a view that shows a start time no longer closes Inspecteur.

## [0.36.2] - 2026-12-17 21:32

### Changed
- **Service and journal views no longer wait for a system reading.** The window keeps the latest results visible while workers collect the next ones.

### Fixed
- **Theme updates.** Inspecteur now builds with Trame's background theme checks. An unchanged theme file does not wake the window.

## [0.36.1] - 2026-12-16 23:15

### Changed
- **Formula diagnostics.** Builds now report all Formula diagnostics as errors in the project’s sources and tools.

### Fixed
- **Linux window resizing.** Inspecteur now draws at the correct size when you switch between tiled and floating windows on Wayland.

## [0.36.0] - 2026-12-12 23:13

### Changed
- **Inspect CPU usage while paused.** In Performance, pause with Ctrl+Space. Click the overall CPU graph or use the arrow keys to read individual samples.

### Fixed
- **Show the light appearance in process screenshots.** The screenshot tool now starts a separate light demo.
- **Startup.** Inspecteur opens again with all eight Mission Control panels.

## [0.35.0] - 2026-12-07 06:15

### Added
- **About dialog.** Press Shift+F1 or choose About Inspecteur from the command palette to view version details, copy diagnostics, open What's new, and follow project links.

### Changed
- **Formula v0.8.0 and Trame v0.383.0**: Updated the Formula toolchain to v0.8.0 and the Trame UI toolkit to v0.383.0.
- **Formula and Trame runtime**: Inspecteur is now built in Formula on Trame (`ext/gui_toolkit`), keeping all Linux and Windows monitoring, process control, performance, services, startup, connections, information, and headless testing features.

### Fixed
- **Restart after an in-place update**: Restarting after an update now ends the session and launches the new executable path recorded at startup via Trame v0.384.0 (`host.restart_after_exit`), instead of restarting into a renamed old binary on Linux.

## [0.34.0] - 2026-12-02 23:08

### Changed
- **Settings on one line, descriptions on hover**: in Settings, each preference sits on a single line and its description appears in a tooltip when the pointer rests on its name. The Linux build also drops unused native code.

## [0.33.0] - 2026-12-02 15:23

### Changed
- **Native Vulkan and Direct3D 12 rendering, unified panel headers**: Linux draws directly with Vulkan without wgpu-native; Windows draws with Direct3D 12 (falling back to Vulkan on older drivers), pauses animations while covered, and fixes AltGr shortcuts. Docked panels and tab stacks in Mission Control share one compact header with flush dividers and drag-to-reorder tabs, and Wayland opens at fractional scale on the first frame.
- **A Health pulse that lives**: in Mission Control, the Health trace scrolls as a heart monitor writes it, glows, and flashes on each beat, brighter when the processors are busy. It stops when the refresh is paused or animations are off. In the Machine panel, the CPU and memory graphs take the whole height.

## [0.32.0] - 2026-12-01 13:16

### Changed
- **A sharper logo and a gliding caret**: the title bar draws the logo made for its size. The caret glides to its new place (Appearance › Caret chooses it). Buttons have rounder, more even ends.

## [0.31.0] - 2026-11-30 20:42

### Changed
- **Paper Mono for numbers and paths, and a font picker**: the fixed-width text uses Paper Mono; Appearance › Text chooses the font and its OpenType features. Drawing also uses less GPU.

## [0.30.1] - 2026-11-28 18:01

### Added
- **Binary cache for `nix run`**: `nix run github:sachahjkl/inspecteur` downloads the built program from https://cache.froment.software instead of building it.

### Changed
- **Short description.** Updated Inspecteur's desktop entry and site metadata to the concise "System monitor" label.

## [0.30.0] - 2026-11-26 20:36

### Added
- **Install for me or for everyone on this computer**: the install asks which; for everyone it goes into the system (Program Files on Windows, /opt through the system password on Linux), and an administrator updates it. On Windows, Inspecteur in place of Task Manager now needs the install for everyone.

## [0.29.1] - 2026-11-26 16:15

### Fixed
- **The program is about 860 KB smaller again**: 0.29.0 carried the whole icon font instead of the icons it uses.

## [0.29.0] - 2026-11-26 10:41

### Added
- **In place of Task Manager on Windows**: the install offers to open Ctrl+Shift+Esc, the taskbar's Task Manager and Ctrl+Alt+Del's Task Manager with Inspecteur. Windows asks for an administrator, because the change is the same for every account; unticked or uninstalled, Task Manager comes back as it was. The copy that Task Manager starts for every account opens your own install; when it runs as administrator it installs, updates and opens nothing, and its title says so.
- **Inspecteur on the PATH**: the install offers to put Inspecteur on the PATH (on Windows with its console launcher), so `inspecteur --status` works in a terminal.

## [0.28.1] - 2026-11-26 06:54

### Fixed
- **The processes of a container are all listed**: in a container, the process with the number 2 and its children were taken for the kernel's own and left out of the list.

## [0.28.0] - 2026-11-26 06:30

### Added
- **Inspecteur runs on Windows 10 and 11**: the processes with Windows' own columns and Efficiency mode, the performance, the services and the Event Log, the startup items as Task Manager keeps them, the connections, the Properties (handles, modules, wait chains, security) and dump files. It refuses to end a critical or protected process, and never asks for an administrator's rights by itself.

### Changed
- **Less CPU at rest on Linux**: reading the processes takes about a fifth of the CPU time it took, and the window makes one frame per sample instead of three. What each process uses of the GPUs is asked only while a GPU column or the Properties show it. Memory stays flat when thousands of short processes come and go.

## [0.27.0] - 2026-11-21 18:50

### Changed
- **Scroll wheel on settings fields and choices**: numeric settings (including sizes like 4 MiB), closed dropdowns, segmented controls and font pickers now step with the mouse wheel; collapsed sidebar icons show tooltips with no delay and sidebar rows stay on one line.

### Fixed
- **Readable details on selected rows**: secondary and coloured text on selected rows now keep at least 4.5:1 contrast in every theme, and search matches on selected rows are underlined instead of tinted.

## [0.26.0] - 2026-11-21 10:06

### Added
- **How much of an update is downloaded**: the Updates settings page says the size received and the whole, with a bar.
- **The update button becomes its download bar**: after Install, the button turns into a bar that fills as the update downloads, then into Restart, in one smooth change.

## [0.25.1] - 2026-11-20 12:03

### Fixed
- **The release builds again**: the package is built with the same toolkit as the program.

## [0.25.0] - 2026-11-20 11:52

### Added
- **Lower latency on Linux**: during an animation or a drag, each frame starts as late as it can and still reaches the next refresh, so it shows the newest input.
- **A file's menu in the file dialogs**: copy its path or name, open it with its program, show it in its folder, rename it in place, or move it to the trash with an undo.

### Changed
- **Every menu filters what is typed**: a field at the top of a menu keeps the items that match, in every menu.

### Fixed
- **`nix run github:sachahjkl/inspecteur` works.** A flake fetched from GitHub is a tarball without the gui_toolkit submodule, and the build stopped at once; the package now takes the toolkit from an input pinned to the submodule's commit.

## [0.24.2] - 2026-11-20 07:05

### Fixed
- **The full frame rate on a second screen**: on Wayland a window on a 144 Hz screen beside a 60 Hz one moves at 144 frames a second, not 60.

## [0.24.1] - 2026-11-19 22:19

### Fixed
- **Smooth animations on Wayland**: a menu, a dialog or a switch moves at each refresh of the screen, with no need to move the pointer.

## [0.24.0] - 2026-11-19 16:58

### Added
- **Several views in the file dialogs**: details, names, columns or cards with the pictures' thumbnails, from the view button or Ctrl+wheel; each dialog keeps its view.

## [0.23.1] - 2026-11-18 23:59

### Fixed
- **The Menu key opens a row's menu while the list has the keyboard**: Shift+F10 too.

## [0.23.0] - 2026-11-18 21:12

### Changed
- **Old Head theme**: sliders have a raised rectangular knob on a sunken track, and switches are drawn as check boxes.

### Fixed
- **No crash when a window closes while a font loads**: closing waits for the font family being read.

## [0.22.0] - 2026-11-18 16:07

### Changed
- **Old Head theme**: its title bar is a navy band with square bevelled buttons, and its scroll bars have bevelled arrows and thumb.

## [0.21.0] - 2026-11-18 13:38

### Added
- **Old Head theme**: square corners, two-tone bevels, a dotted focus and white on navy selections, in the theme list.

## [0.20.1] - 2026-11-18 08:35

### Fixed
- **Settings saved on Windows while another program reads them**: an antivirus or the indexer holding the settings file no longer makes a change get lost.

## [0.20.0] - 2026-11-17 20:59

### Changed
- **The engraving on the back of the licence card blends into the foil**: it is struck in the card's own silver now, and still waits for the right angle.

## [0.19.0] - 2026-11-17 18:18

### Added
- **Something engraved on the back of the licence card**: turn the card over and look at it from the right angle.

## [0.18.0] - 2026-11-17 12:49

### Changed
- **Gaps and margins follow one scale**: the last gaps that were in between (a legend's swatch and its name, a footer counter's icon and value, a row's count, the PID beside a process's name, the notes of the journal and of mission control, the health tooltip) take the toolkit's steps, and the Information page's lines now line up with their group's title.

## [0.17.0] - 2026-11-17 11:23

### Changed
- **Sizes round to the next unit, and the update address is empty by default**: a size just under the next unit reads in that unit ("1.0 MB", not "1024 KB"), and a number never leaves its unit at a line's end. The settings' update address (Updates, advanced) is empty unless you set one: Inspecteur then reads its latest release on GitHub, as before.

## [0.16.1] - 2026-11-16 22:14

### Fixed
- **The command palette appears at once, with its rows.** Ctrl+K showed it after a few empty frames, faded it in before its rows came, and jumped when a frame was late; now it comes in the frame its rows are ready, and fades in over 70 ms.

## [0.16.0] - 2026-11-16 18:02

### Added
- **Your licence as a card.** The Licence page of the settings shows a registered licence as a card: an engraved iridescent foil, your name raised in silver, a seal in relief; it tilts towards the pointer and turns over to show its back.

### Changed
- **The palette asks a command's value and shows its button**: Send a signal, Refresh speed and the new Set the priority
ask their value in the palette (a signal, a period, a priority). Send a signal and Set the priority act on the
selection, as their menus do. Shift+Enter on a command shows its button and lights it: a section's tool, a button of
the Properties, the title bar's, a section of the sidebar. A value changed in the palette shows in the window in the
same frame. In the demo, the footer says which signal or priority it did not apply.

## [0.15.0] - 2026-11-16 13:58

### Changed
- **Even spacing.** The gaps of Inspecteur's windows follow the toolkit's one scale, so neighbouring parts line up.

## [0.14.0] - 2026-11-16 09:30

### Changed
- **Settings read their values as times and shares**: the three Refresh periods take a time with its unit ("1.5 s" gives 1500 ms) and refuse what is not one; the glow is set from 0 to 100 %; a group's last line has no rule under it.

## [0.13.0] - 2026-11-15 21:00

### Added
- **"By Froment Software" in the install**: the install's dialog and the settings' Installation page show the vendor's mark and name, a link to its site.
- **Your own keys and aliases for commands**: in the command palette, Ctrl+Enter on a command records a key for it (one key, or two in a row such as Ctrl+M, T), and Alt+Enter makes the letters typed its alias. The menus, the tooltips and the sheet of the keys (F1) show your keys. The settings' new Keys page holds them; its reset removes them.

### Changed
- **Inspecteur's name capitalised, its files in the vendor's folder**: the window, the settings, the messages and the site write "Inspecteur". The settings, the views' memory, the palette's memory, the log, the crash reports, the licence and the dumps are now under `FromentSoftware/Inspecteur` (`~/.config/FromentSoftware/Inspecteur`, `~/.local/state/FromentSoftware/Inspecteur`, `~/.cache/FromentSoftware/Inspecteur`); the first start moves the old `inspecteur` folders there once. The palette's Recent list starts again for the commands.

## [0.12.0] - 2026-11-15 17:47

### Added
- **inspecteur --quit.** An installer (atelier, a script) asks the running inspecteur to end before it replaces it: `inspecteur --quit` closes it as its Quit does and waits for it; `inspecteur --status` says `quit: yes`.

## [0.11.0] - 2026-11-15 16:51

### Added
- **A license to buy.** The pricing page sells a license of inspecteur: a payment once through Paddle, the license by mail and on the thank-you page at once, its key or its file to give the program.

### Fixed
- **Zoom in with Ctrl++ on a French keyboard.** On an AZERTY keyboard + is Shift+=: the Zoom in command now answers Ctrl++, as it answers Ctrl+= and the keypad's Ctrl++.

## [0.10.0] - 2026-11-15 14:24

### Added
- **What's new in the settings.** The settings have a What's new page: each version on a timeline with its day and time, its changes under pills of their kind. After an update, inspecteur says what changed and opens it on request.

## [0.9.0] - 2026-11-15 12:55

### Added
- **Frame rate in Settings.** Settings › Rendering › Frame rate caps how many pictures a second inspecteur draws when something moves: the screen's rate, 30 to 240, or no limit.

## [0.8.0] - 2026-11-15 08:09

### Changed
- **Alternating rows and rules are on the Appearance page.** They are the toolkit's settings now, with the same words in every program; the Tables page is gone. A choice made before goes back to its default once (both on).
- **The window's place is kept while it runs.** A crash or an update's restart now finds the window where it was, not only a normal close.
- **The text on a busy cell is the theme's**: its ink is the toolkit's choice for that colour (ui.ink_on), always readable, in the theme's own dark or light.

## [0.7.2] - 2026-11-15 06:59

### Fixed
- **A window of its own closes again on Wayland**: the journal or the details moved to a window of their own went back in place with the window's close button; the window stayed on the screen before. The palette also puts the whole word first: @inspecteur goes to inspecteur, not to a longer name that starts with it.

## [0.7.1] - 2026-11-15 01:06

### Fixed
- **Two copies open at once no longer hide each other's crash**: when two copies of Inspecteur ran at the same time, a crash or a forced end of one could go unreported, and its report could be hidden by the clean end of the other. Each copy now keeps its own trace, and the next start shows what it did not see.

## [0.7.0] - 2026-11-14 23:45

### Added
- **Go to a process or a service from the palette**: `@` in the palette (Ctrl+K) lists the processes and the services (also found by a search without it); choosing one selects its row, in Processes or in Services.

### Changed
- **The command palette is gui_toolkit's one palette**: its prefixes are the same in every program (`>` the commands and the views' moves, `:` the settings, `@` go to), the hint row at its foot says them, a switch of the settings flips in place and the palette stays open, the commands that cannot act now are greyed and listed last, and what was chosen before comes first under Recent, in every language. The choices made in the palette before are not kept: Recent starts empty.

## [0.6.0] - 2026-11-14 19:21

### Added
- **Select several items with Ctrl and Shift**: in Services, Startup and Connections as in Processes, Ctrl+click adds or takes out a row, Shift+click selects the range from the last row clicked, Ctrl+Shift+click adds a range, and Shift or Ctrl+Shift with the arrows, Page Up, Page Down, Home and End do the same from the keyboard. Start, Stop, Restart, Enable and Disable act on every service selected that they apply to, Enable and Disable on every startup item, End task and Kill on the processes of every socket; Copy copies every row, a line each. One question names how many: "Stop 3 services?", and End task on several processes asks too. Properties and the other views of one thing stay on the row of the cursor. Escape on several rows keeps the cursor's row alone; Escape again clears the filter.

### Changed
- **Mission Control follows the window, and the journals come back**: Mission Control's zones are shares of the section, as before the panels became views, so they grow and shrink with the window; "the layout as at first" puts their sizes back too. The services' journals left open at the quit open again at the next start, where they were.
- **Dialogs and panels where you want them**: Properties, the affinity, "Why is it slow?", the confirmations, the command palette and the keys' sheet can float in the window, open in a window of their own or dock at an edge (the small icon of their header, a right click on it, or the palette, which lists these moves); the service's details move the same way, and Mission Control's panels too: a right click at a panel's top, or a drag of its tab onto the squares that show where it lands. Each one opens as it was left, with its size; the details and the panels left open, in windows of their own too, open again at the next start. A service's journal (Ctrl+Shift+J) still opens in a window of its own; closing that window puts it under the Services table, a tab beside the details. F6 moves the keyboard from the page to each panel and floating view. The preferences `services.details`, `services.details_height`, `mission.layout`, `mission.windows` and `view.palette_size` are gone: `views.txt` in the state folder keeps all of it, and Mission Control's layout and the palette's size start again from their defaults.
- **The update in the footer**: a button in the footer says that a new version is on offer, downloading or ready to restart, and acts on it; the footer's message no longer says it too. A failed update is said there.

### Fixed
- **The text of the panes can be selected and copied.** A drag selects a process's name, PID and properties, a journal entry's level, time, program and message, the system's facts and graphics cards, the summary's and the performance's values, the notes and the findings of the diagnosis; Ctrl+C copies the text selected instead of a row's command line or name, until a press elsewhere. A click on a summary tile still opens its tab.
- **The palette and the keys open from the settings.** In the settings, Ctrl+K, Ctrl+Shift+P and F1 did nothing, and over the Properties or another dialog Ctrl+, did nothing either. They now work in every page, while a field has the keyboard as well, and the palette lists the settings from there.
- **One journal per service, user or system**: a system service and a user service with the same name each get a journal of their own (Ctrl+Shift+J); the second no longer brings the first one's forward.
- **Process names whole**: in the Processes tab, a name is no longer cut to a few letters or to "…" alone while its column has room. Its count and its window's button follow it; only a column too narrow cuts the name.
- **The font settings apply.** The interface, monospace and reading fonts chosen in the settings changed nothing; they now show at once, in every window, and Default brings inspecteur's own back.

## [0.5.1] - 2026-11-14 00:52

### Fixed
- **Dialogs open without a jump**: a dialog shows at its final size and place from its first frame, and the shade behind it fades in with it.

## [0.5.0] - 2026-11-13 23:50

### Added
- **A Diagnostics page in the settings, with a Copy button.** It shows the versions, the system, the graphics adapter (and whether a software rasterizer draws), the window's size and scale, the last frames' times and how much partial redraw drew. If inspecteur is slow, copy it and send it.

### Changed
- **The licence has its own page in the settings, worded as in the other programs.** It says whether inspecteur is registered. It offers Buy a licence, a field to paste a key, Choose a licence file… and Remove the licence.
- **A crash of the last run shows in a bar at the top of the window**, in place of a message with the report's path. The bar says what happened and offers Open the report, Copy and Report on GitHub (a new issue with the report in it). Its cross dismisses it.
- **The install is in the settings: an Installation page.** It says where the installed copy is, its version, and whether this copy is the installed one. It shows the menu entry and the PATH, with Install, Repair, Upgrade and Uninstall. The palette finds the page ("install").
The command line is `--install`, `--uninstall`, `--status` and `--setup`, as in the other programs. `--status` says what is installed and whether inspecteur runs. `inspecteur install`, `uninstall`, `status` and the Install… command (Ctrl+Shift+I) are gone.
- **A change of language shows at once**: the windows, the settings and the titles of the journal's and Mission Control's windows take the new language without a restart.
- **inspecteur has the same settings and look as the other programs of Froment Software.** Only its theme, Graphite, is its own. It now starts with 14 px text (was 13), the machined finish's glow and the usual rounded corners (they were nearly square). A setting that you changed keeps your value; Reset in the settings gives the new defaults.

### Fixed
- **Narrow windows and longer words cut no text.** In a narrow window, the Performance page puts its table of details under the big numbers instead of over them. The journal's bar wraps onto a second line, and the startup problem wraps under the bar. A process's name ends with "…" where it is cut. The journal's level and boot, the System and User choice and the CPU view's choice are as wide as their longest word in every language.
- **French done right.** The services' states (active, running, enabled, static, loaded…) are in the language in use, in Services, their details and Mission Control. The settings' choices of the process view, the manager and the journal level are translated. Keys have the names that a French keyboard prints, and numbers use the French decimal mark and spacing. Some words are clearer ("Actualiser", "Fils", "État", "Carte graphique", "Fermeture en attente"), and the program writes its name "inspecteur" everywhere.

## [0.4.2] - 2026-11-13 18:56

### Changed
- **One licence at one price, and a new pricing page**: the inspecteur licence is now one edition at 15 €, paid once, taxes included; the Patron edition is gone. The pricing page shows inspecteur's icon and name, one card with the price, what the licence gives as a list, one button, then "Before you buy". The licence is named "inspecteur licence" on the site, at checkout and in the licence file.

## [0.4.1] - 2026-11-13 18:05

### Fixed
- **The Windows download is there again**: 0.4.0 had no Windows archive (its build stopped on a check that read the files with Windows line endings). This version has it.

## [0.4.0] - 2026-11-13 17:58

### Added
- **The palette remembers what you choose**: its Recent group holds the commands you choose often and lately. A command chosen often stays near the top for weeks, and while you type it comes before an equal match.
- **A report when Inspecteur crashes**: a crash writes a report and the log's last lines in Inspecteur's state folder (`~/.local/state/inspecteur`). The next start says where the report is. Nothing is sent anywhere.
- **Each service has an icon**: its process's app when it has one, else your icon theme's icon for the service's name or its family (network, sound, Bluetooth, printing, disks, time, security, session...), else a glyph of that family.
- **Send a signal**: a process's menu, and the palette, send SIGHUP, SIGINT, SIGQUIT, SIGTERM, SIGKILL, SIGSTOP, SIGCONT, SIGUSR1 or SIGUSR2 to the selected processes. A kill asks first. Inspecteur, what runs it and the display server are guarded as for End task and Suspend.
- **Show its window**: an app's row, and a process of an app, has a window button that brings its window to the front. Its tooltip names the window; with several, each click shows the next one. The row's menu, the palette and Ctrl+Shift+W do it too. It works where the compositor lists the session's windows (wlr-foreign-toplevel: sway, Hyprland, niri...).
- **A licence to support Inspecteur**: the settings' General page says to whom Inspecteur is registered, or links to buy a licence. It takes a key pasted or a licence file chosen, and checks it on the computer, with no network. A licence changes nothing of what Inspecteur does. The shop is not open yet.
- **Settings exported and imported**: the settings' sidebar has Export… (JSON, TOML, INI or Inspecteur's own format) and Import…, to carry them to another computer.
- **Your own themes**: the settings' Appearance page links to `themes.txt`, beside the preferences. A click makes the file, with its instructions, and opens it. A theme written there shows among the themes' cards and in the title bar's colours menu. A change to the file shows within two seconds.
- **Inspecteur in French**: its sections, menus, buttons, tooltips, the command palette, the dialogs, the settings and the messages are in French, with a space before ":", ";", "?" and "!". The Language setting, on the settings' General page, chooses System, English or Français; System follows the system's language. A change takes effect at the next start. The settings' search finds a setting by its French words and by its English ones.

### Changed
- **Copied, as a notification**: a copy (a command line, a service, an address, the journal, the system's information) is confirmed by a desktop notification, or in the window where the desktop shows none.
- **Dialogs and confirmations**: the affinity dialog and "Why is it slow?" open in the middle of the window. A dialog opens at its size and place, with no jump. A kill, the end of a process tree, a service's stop and a dump file are asked in one confirmation: a title strip with a close button, and the act's button in red, or in green when the act is safe and Enter confirms it.
- **One look for every search**: the filter at the top of the sidebar is a band in a field's colour, as the command palette's search and the menus' are. Its hint stays while it has the keyboard. The theme's and the refresh's menus also filter their lines as you type, as the other menus do.
- **More settings, on more pages**: besides the look (theme, density, rounding, animations, glow) and Inspecteur's own, the settings have pages for the text and its fonts, scrolling, input, delays and menus, rendering and where messages show. A technical setting is under a folded Advanced part; the search finds it. The text size goes from 10 to 24 pixels. The tables' stripes and lines are on a Tables page. The settings' sidebar can be resized, and keeps its width. The system's title bar is switched at once, with no restart. The look's settings have new names (`appearance.theme`, `appearance.mode`, `appearance.finish`, `appearance.font_size`, `appearance.zoom`, `window.system_title`): a theme, a text size or a zoom chosen before must be chosen again.

### Fixed
- **A name the filter finds is aligned with its row**: the lit name of an app or a process sat higher than the rest of its row.
- **A scrollbar at the window's edge is easy to grab**: on Wayland the resize bands are around the window, not inside it, so a list's scrollbar at the right edge takes the pointer on its whole width.
- **Clean edges and corners**: a box in a rounded corner (a title, a header, a menu's first line) takes that corner, and a corner too small to round is square. The Properties' title no longer covers the dialog's corner and rim, and a tab's line no longer runs into the rim. A menu is as wide as its widest line, and a tooltip in a menu shows over it.
- **Pinning a process of an app pins its app**: Alt+P on a process listed under an app (a tab of a browser, a shell in a terminal) said it was pinned but showed it nowhere. It now pins the app, which the Pinned section shows.
- **Inspecteur keeps reading while its window is hidden**: on another workspace, its samples and their history go on. They stopped until the window showed again.
- **The window no longer freezes**: the processes and the machine each second, the Properties' lists, a signal, a priority or an affinity, the apps' icons, the install's state and the saved settings are read or written in the background. A process stuck in the kernel or a slow disk cannot stop the window, a column drag or a theme change. On Wayland with NVIDIA's driver, the window no longer freezes when the compositor holds back its frames.

## [0.3.0] - 2026-11-11

### Added
- **The command palette forgives a slip**: a word typed with a letter missing, one too many or two swapped still finds its command or setting, after the exact matches (gui_toolkit 0.193.0).
- **The filter lit in the tables**: what it finds is highlighted in the processes' names and cells, and in the Services, Startup and Connections tables.
- **A menu on every table's header** (a right click): reset the column under the pointer (its width, its sort), unsorted, the columns shown, the default columns. Services, Startup and Connections have it too.
- **Icons in the menus**: each command of a right click menu has its icon, as in the command palette.
- **The window opens as it was left**: its size and whether it was maximized (`view.placement`, written when it closes). `view.width` and `view.height` are gone.
- **A Mission Control panel in a window of its own**: its tab's menu, *Open in a window*, for a second screen or to keep it in view while another section is shown. A click on one of its lines shows that section in the main window. Closed, the panel goes back to Mission Control; the windows open come back at the next start.
- **Ctrl held pauses the refresh**, as in Windows' Task Manager: the rows stand still under the pointer, and the footer says "Paused while Ctrl is held" until it is let go (gui_toolkit 0.189.0, `ui.key_held`).
- **Columns moved by their titles**: a title dragged sideways moves its column, in Processes, Services, Startup and Connections; the order is kept (`processes.order`, `services.order`, `startup.order`, `connections.order`).
- **A third click on a title leaves the rows unsorted**: as they are read (the processes by PID); kept as `processes.sort = none` (gui_toolkit 0.188.0).
- **The window opens as it was left**: on the section shown last (`view.section`; `--section` shows another), the CPU's page overall or per logical processor (`performance.cpu_view`).
- **Each core's temperature**, in the logical processors' view (Ctrl+G) and, coolest to hottest, in the CPU's details: from coretemp's "Core N" sensors (Intel), else from the SMU's power table of the ryzen_smu driver (AMD, Zen to Zen 3; NixOS: `hardware.cpu.amd.ryzen-smu.enable`). Without either, nothing is shown.
- **Mission Control: a menu on each line** (a right click): its section, and what is related to it. A process: its properties, its service, its connections, its folder, its command line. A failed service: its process, its details and journal.
- **The settings in the command palette** (Ctrl+K): each preference is a line under "Settings · <page>"; chosen, the settings open on it alone.
- **Commands and settings found by other words**: "kill" finds End task, "dark" the theme's version, "slow" Why is it slow?; the matched letters are lit.
- **The edged finish** (`view.finish = edged`, the Console theme's): the machined reliefs crisp, nothing blurred.
- **The system's title bar, by choice** (`view.system_title`), where the desktop draws one.
- **The version on the settings' pages**: Inspecteur's version at their bottom.
- **Mission Control** (Ctrl+1; the other sections Ctrl+2 to Ctrl+7): the whole machine on one page, in panels of gui_toolkit's dock that the user moves, stacks, resizes, floats, closes and brings back; the layout as at first; the layout kept (`mission.layout`). A click on a line goes to its section. Its Health panel: the state in a word and its colour, a trace as a heart monitor's (a beat per sample, as high as the CPU was busy), an (i) whose tooltip says each finding.
- **A horizontal scroll bar** under the tables wider than their room.
- **One Inspecteur at a time**: a second start (Ctrl+Shift+Escape again, a launcher, `--section`) shows its section in the one that runs, which comes to the front.
- **Zoom** as every program of gui_toolkit: Ctrl+wheel, Ctrl+=, Ctrl+-, Ctrl+0 (`view.zoom`, kept).
- **The palette resizable** from its edges and its corner, its size kept (`view.palette_size`); each command with its icon.
- **The tables scroll sideways** when the window is narrower than their columns (Shift+wheel, a touchpad); the titles follow.
- **The settings apply as their sliders move**: the refresh's sliders act at once; Ctrl+F gives the settings' search the keyboard.
- **The services' journal, in depth**: each entry's time, level in its colour, program and process, message; all, warnings or errors with their counts (Alt+L); this boot or every boot (Alt+B); followed live, new entries at the end (Alt+F); a search of its own (Ctrl+J); the selected entry whole, its message wrapped; Copy the entries shown (Alt+C) or the entry (Alt+Shift+C); the pane's height dragged from the line above it. Up to 1000 entries.
- **A service's journal in a window of its own** (Ctrl+Shift+J, or the pane's button): it keeps its service while the pane follows the selection, with the same keys; several at once, one per service; Ctrl+W closes it.

### Changed
- **The sockets are read on their own period** (`connections.refresh_ms`, 3 s by default, in the settings' Connections page), not at each refresh of the processes: a reading goes through every process's open files, and Connections or Mission Control shown cost a core's share each second.
- **The Properties dialog's title on a darker bar**: the process's name and facts on the bars' surface, a line under them, apart from the tabs.
- **Square rows**: a selected row of a list, a table or a menu fills its whole width with square corners, and a table's tinted cell is square too. The Console theme is named Kernel (gui_toolkit 0.191.1).

### Fixed
- **The command palette's field has the dialog's corners**: no second, rounder corner inside the dialog's own (gui_toolkit 0.196.2).
- **Inspecteur no longer freezes when another of its windows covers it**: a journal's or a panel's window over the main window whole stopped it answering (gui_toolkit 0.196.0).
- **Inspecteur at rest no longer draws without a pause**: a process that came or went faded at the screen's rate, and a busy machine always has one, so Processes drew about ten frames a second; the fade now steps with the samples.
- **The panels' menu of Mission Control shows its last line whole**, and the command palette's field, flush with its edges, is on a darker field's background (gui_toolkit 0.192.1).
- **Connections scrolls up**: each new reading brought the selected socket back into view, so the list jumped back down every second.
- **Mission Control: a click anywhere on a line** goes to its section; its name took the click before, only its right part answered.
- **Performance: Ctrl+G in the tooltips**: the key that switches the CPU's view is in its segments' tooltips, not beside them.
- **Resizing a column** resizes the column at the left of the line, as in a file manager: the columns after it move, none before.
- **The palette's field** is flush with its edges; the keys stay clear of its scroll bar.
- **The palette no longer crashes on a search that keeps nothing** (gui_toolkit 0.176.1).
- **Resizing a column moves no other column a frame late** (gui_toolkit 0.169.0: the fill column is resolved in the same build); the stripes of the tables are fainter.

## [0.2.0] - 2026-11-10 22:58

### Added

- **Install and updates as every program of gui_toolkit**: a copy that is not installed offers to install itself for the
  user (the program, its menu entry with an action per section, its icons); `inspecteur install`, `uninstall`, `status`,
  `--setup`. The installed copy checks the signed releases every day and puts a new version in place (`update.auto`).
  On NixOS a classic install runs by itself; the Nix package is left to Nix.
- **Settings** (Ctrl+, or the title bar's button): every preference on a page, searched, applied at once; the themes as
  cards; Check for updates.
- **Tables in stripes, with a rule under each row** (Processes, Services, Startup, Connections, the Properties' lists):
  `view.zebra` and `view.rules` turn them off.
- **A CPU graph in each row** (the `cpu_graph` column, shown by default): the last 30 samples of a process's or an
  app's CPU, a bar each in the colours of the load; its tooltip says the mean and the highest; sorted, it orders by the
  mean.
- **Temperatures and frequencies**: the processor's package and dies or cores (k10temp, zenpower, coretemp), with a
  graph on the CPU's page; each logical processor's frequency over its graph; the GPU's temperature graph; the times
  an Intel processor slowed for its heat.
- **Pressure** in Performance: the share of the time tasks waited for the CPU, the memory and the disks
  (`/proc/pressure`), over 10 and 60 seconds, with a graph.
- **A summary of the machine over the Processes table**: CPU, memory, disks, network, GPU, temperature and pressure,
  each its value, its last minute and a stripe in the colour of its load; a click shows the device in Performance.
  Ctrl+B (`processes.summary`) hides it.
- **GPU use per process** (the `gpu` column): the share of a GPU's time a process keeps busy, as NVIDIA's driver tells
  it; read only while a GPU column or Performance is shown, so a sleeping GPU is not woken.
- **Pinned apps and processes** (Alt+P, `processes.pinned`): a section of their own above the others, whatever the
  sort, kept by name across starts.
- **What changes shows**: a process that comes flashes green and fades; one that ends stays a moment in red, fading
  out, and nothing acts on it any more. With the animations off they keep their colour, still.
- **Why is it slow?** (F2): what the last sample says, in sentences, the worst first: the processors and who keeps
  them busy, the time tasks waited, the memory and the swap, the disks, the GPU, the heat.
- **History in Properties**: graphs of the process's CPU, private memory and disk since Inspecteur saw it start (5
  minutes at most at the default period).

### Changed

- **Fainter stripes**: every second row of the tables is half as far from the page (gui_toolkit 0.165.1).
- **Machined by default** (`view.finish`): raised buttons and dialogs, sunken fields, graphs and meters. `flat` gives
  back the plain look.
- **Ctrl+F selects the filter's text**: what is typed then replaces it.
- **The Properties' actions in colour**: Suspend in the accent, End task in amber, Kill in red.
- **A narrow window keeps the names readable**: the name column keeps its width and cuts what does not fit; the last
  columns go past the edge.
- **Busy cells go from green through yellow and orange to red** as the load grows, in full colours with a darker
  outline, deeper on a dark theme, with dark or light text, whichever reads on the colour (it was one orange tint).

### Removed

- The welcome page, `inspecteur setup` and the steps per desktop for the task manager's key: the install's dialog and
  `inspecteur install` replace them.

## [0.1.0] - 2026-11-10 10:58

### Added
- **Processes**: name with the app's icon, PID, user, CPU % (of the whole machine), private memory, disk read and write
  rates, threads, read from `/proc` each second; more columns from the header's right click (Ctrl+Shift+C): parent,
  state, priority, resident memory, GPU memory, start time, command line, executable. Their widths, the sort and the
  columns shown are kept.
- **Apps and background processes**: a process the desktop's menu knows is an app, and the processes under it are in
  its group; a launcher (env, sudo, flatpak, systemd-run...) or an interpreter (Python, Node, a shell...) is never taken
  for an app. Or **every process under its parent** (Ctrl+T, `processes.view`).
- **Select many rows**: Ctrl and Shift clicks, Ctrl+A; End task and Kill act on all of them.
- **End task** (Delete), **Kill** (Shift+Delete) and **End process tree** (Ctrl+Delete): a kill and a tree are asked
  first, the confirmation lists each process by its name and PID, and says when Inspecteur or the session would end
  with them. Signals go through a pidfd, after the process's start time is read again: a PID given to another process
  is never signalled.
- **Suspend or resume** (Ctrl+P), **the priority** (Ctrl+Up, Ctrl+Down), **the affinity** (Ctrl+Shift+A: the logical
  processors a process may run on), **Go to service** (Ctrl+Shift+S), **Search online** (Ctrl+Shift+F), **Create dump
  file** (Ctrl+Shift+D, asked first: gdb's gcore), Open file location (Ctrl+O), Copy command line (Ctrl+C). Inspecteur
  does not suspend itself, what it runs under, or the desktop's compositor.
- **Properties** of a process (Alt+Enter): general, threads, open files, modules, environment, each list with a filter
  (Ctrl+F); its priority and affinity, suspend, resume, end, kill. What another user's process does not let you read
  says "Access denied".
- **Performance**: CPU (one graph, or one per logical processor: Ctrl+G), memory and its composition, each disk, each
  network interface and each GPU, with a minute of history and their numbers. A laptop's GPU that sleeps is not woken.
- **Services**: systemd's system or user services (Ctrl+U) over D-Bus: state, start at boot, load state, main process,
  memory. Start (Ctrl+S), Stop (Delete) and Restart (Ctrl+R, both asked first), Enable (Ctrl+E), Disable (Ctrl+D), Open
  in Processes (Enter), Copy name. A pane under the table shows the selected service's unit file, since when it is in
  its state, its tasks, CPU time, restarts and its journal's last lines (Ctrl+I); Open unit file (Ctrl+O). polkit may
  ask for a password, and the footer says what the manager answered.
- **Startup**: the XDG autostart entries and the user services the session wants, turned on or off as the
  specification says; Open file location, Copy command.
- **Connections**: every TCP and UDP socket, IPv4 and IPv6, with its process; End task, Kill, Open in Processes, Copy
  address.
- **Information**: the system, processor, memory, GPUs, disks and file systems, network interfaces, screens and
  batteries; Copy all (Ctrl+C).
- **The refresh**: paused and resumed (Ctrl+Space), its speed from the title bar (Ctrl+Shift+R, kept), said in the
  footer; F5 reads again now.
- **The text size**: Ctrl+=, Ctrl+-, Ctrl+0 (kept).
- **Every action has its key**, said in its menu line and its tooltip; the **command palette** (Ctrl+K, Ctrl+Shift+P)
  finds an action or a section by its words; **F1** lists every key.
- **Filter as you type** in any section; **sort** by any column; the Services, Startup and Connections tables keep their
  widths and sort.
- **The welcome page** and `inspecteur setup`: Inspecteur in the application menu, with its icon and an action per
  section; how the desktop shown opens it as its task manager (GNOME: the shortcut added in a click; KDE Plasma;
  shojiwm-win7). The Nix package installs the same entry and icons.
- **Themes**: every theme of gui_toolkit, light or dark (Ctrl+Shift+L).
- `inspecteur --demo`: a made-up machine in place of the real one: the pictures of the documentation are made with it.
- `inspecteur prefs` lists every preference; `--pref name=value` sets one for a run (`docs/configuration.md`).
[0.38.6]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.38.6
[0.38.5]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.38.5
[0.38.4]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.38.4
[0.38.3]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.38.3
[0.38.2]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.38.2
[0.38.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.38.1
[0.38.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.38.0
[0.37.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.37.0
[0.36.4]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.36.4
[0.36.3]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.36.3
[0.36.2]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.36.2
[0.36.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.36.1
[0.36.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.36.0
[0.35.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.35.0
[0.34.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.34.0
[0.33.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.33.0
[0.32.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.32.0
[0.31.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.31.0
[0.30.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.30.1
[0.30.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.30.0
[0.29.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.29.1
[0.29.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.29.0
[0.28.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.28.1
[0.28.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.28.0
[0.27.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.27.0
[0.26.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.26.0
[0.25.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.25.1
[0.25.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.25.0
[0.24.2]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.24.2
[0.24.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.24.1
[0.24.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.24.0
[0.23.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.23.1
[0.23.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.23.0
[0.22.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.22.0
[0.21.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.21.0
[0.20.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.20.1
[0.20.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.20.0
[0.19.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.19.0
[0.18.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.18.0
[0.17.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.17.0
[0.16.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.16.1
[0.16.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.16.0
[0.15.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.15.0
[0.14.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.14.0
[0.13.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.13.0
[0.12.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.12.0
[0.11.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.11.0
[0.10.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.10.0
[0.9.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.9.0
[0.8.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.8.0
[0.7.2]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.7.2
[0.7.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.7.1
[0.7.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.7.0
[0.6.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.6.0
[0.5.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.5.1
[0.5.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.5.0
[0.4.2]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.4.2
[0.4.1]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.4.1
[0.4.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.4.0
[0.3.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.3.0
[0.1.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.1.0
[0.2.0]: https://github.com/sachahjkl/inspecteur/releases/tag/v0.2.0
