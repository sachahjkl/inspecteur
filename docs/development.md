# Development

## Setup

```sh
git clone --recurse-submodules <this repository>
cd inspecteur
nix develop        # the pinned Formula compiler, clang/lld, sway for live, shots and bench, the git hooks
```

Without Nix: Formula (`ext/trame`), clang and lld, fontconfig; sway for the tests
that run the window.

## macOS

Use an Apple Silicon Mac with macOS 13 or later. Install the Xcode command line tools, the pinned Formula compiler and Rust with Cargo for Trame's text library.

```sh
mkdir -p build
formula build tools/inspecteurtool --target darwin --emit obj --collection trame=ext/trame/src --collection vendor=ext/trame/vendor -o build/inspecteurtool.o
clang -arch arm64 -mmacosx-version-min=13.0 build/inspecteurtool.o -o build/inspecteurtool
./build/inspecteurtool build debug
./build/inspecteur --version
./build/inspecteurtool verify-darwin
```

The tool uses Trame's AppKit and Metal build plan. Inspecteur adds IOKit for disk counters and Security for session information.
Both the app and its tests link these frameworks. The version command exits without opening a window or starting a reader.

`verify-darwin` builds debug tests and requires an exact positive total for each filter. It enables
`TRAME_DARWIN_DESKTOP_TEST` for the binary plist fixture. The app builds omit this define.
The tests use temporary settings. They signal only owned child processes and do not load or change launchd jobs.
On the disposable Apple Silicon runner, the `darwin_shutdown_` tests check that accepted close withdraws both
the main window and a detached window before destruction. They also check that the final placement is preserved.
To run one group, set `FORMULA_TEST_FILTER` and pass a positional argument to select the application test package, for example:

```sh
FORMULA_TEST_FILTER=darwin_startup_ ./build/inspecteurtool test application
```

The [Apple Silicon workflow](../.github/workflows/darwin.yml) uses `capture-darwin` on a disposable macOS 26 runner.
It builds `build/inspecteur-sections` with `--release` and `TRAME_FRAME_TIMINGS=true`, without `DEBUG=true`.
It drives the executable through Trame DevTools.
It waits for native readings in all seven sections and checks the app's own loopback listener.
It uploads the seven PNGs as `inspecteur-native-sections`. These captures show the runner's live readings.

Only the section capture executable measures Metal stages. Ordinary debug and release builds and tests omit the stage clocks.
`INSPECTEUR_FRAME_STATS=1` enables the application report. The installed window check also requests the report.

The `Inspecteur: Metal Processes:` window totals cover all sections up to the last observation.
The handler flags describe the current target. A callback without a valid display time does not establish visibility.
The WindowServer check compares visible pixels separately.

The first ready Processes submission stands alone. Only committed frames contribute to the timings.
Compare later means with two complete frames: the longest UI submit and the longest delay from request to render.
The worker calls `nextDrawable` during that delay. The delay starts at the drawable request and ends when recording starts.
Do not add either duration to the UI thread's submit time. The intermediate texture is the staging allocation.
Composition includes conversion and any capture encoding. Commit includes presentation registration and command submission.
Their sum excludes other host work. Recording normally occurs during draw. Upload buffer allocation is part of recording.
If recording data is missing, the report omits allocation costs. None of these intervals measures GPU completion or display latency.

The workflow packages the optimized app in `Inspecteur.dmg` for installation tests.
The [latest release](https://github.com/sachahjkl/inspecteur/releases/latest) provides the versioned DMG and its SHA-256 checksum.
Trame verifies the image and the ad hoc signature of the installed copy.
It runs `--version`, launches the installed app through LaunchServices, captures the decorated native window, and checks normal quit.
The workflow uploads `inspecteur-window` and `inspecteur-darwin-arm64` only after it verifies their files.
The release workflow verifies the successful Apple Silicon push run for the release commit.
It signs the versioned disk image's update manifest and publishes all three platforms in one stable release.
Enable Git's `tag.gpgSign` for the release checkout. Run `inspecteurtool ship` to prepare the version and signed tag locally.
Qualify the exact commit on master before pushing the tag.

The headless sway commands are Linux-only. A Linux cross-build can check the Darwin objects and test symbols.
SDK linking, native test execution, window captures, and installation require macOS.
See the [macOS intent](../src/md/features/darwin_processes.md) for provider and permission limits.

## inspecteurtool

Every step is a command of `tools/inspecteurtool`. `./build.sh` is its shortcut for `build`.

```sh
formula build --emit obj --collection trame=ext/trame/src --collection vendor=ext/trame/vendor tools/inspecteurtool -o build/inspecteurtool.o
cc -no-pie build/inspecteurtool.o -lm -ldl -lpthread -o build/inspecteurtool && rm -f build/inspecteurtool.o
./build/inspecteurtool help
```

| Command | What it does |
|---|---|
| `build [release]` | the toolkit's text library (when its sources changed), then `build/inspecteur` (a debug build, unoptimised; `release`: optimised) |
| `test [names]` | without an argument, test all configured packages; with an argument, test only `src`. Set `FORMULA_TEST_FILTER` to a substring of the test name. |
| `check` | the changelog's fragments and the roadmap, the UI scopes (`toolbox.check_scopes`), the French catalogue, THIRD-PARTY-NOTICES up to date, Formula checks for the host, Windows and macOS where applicable, the tests, a release build |
| `live [--keep]` | the real program in a headless sway, driven over the DevTools protocol (310 checks); its pictures stay in `build/live` |
| `shots [--out folder]` | the pictures of the documentation, the program's own frames, of the demo's made-up machine |
| `bench [--software] [--no-build] [seconds]` | measure cold start, CPU use, build counts and damage in headless sway. `--software` selects pixman. `--no-build` reuses `build/automation/release/inspecteur`. |
| `bench_reader [--fast]` | opt-in Linux reader and neutral pipeline benchmark (`--release`; `--fast` omits `--release`): measures real `/proc`, machine, sockets, GPU, neutral 5,000-process pipeline, churn memory, and a 5,000-process synthetic `/proc` tree verified against a plain reference reader |
| `logo` | `assets/logo*.png` and `.project/image.png`, drawn by the toolkit's paint package |
| `desktop_files <prefix>` | the desktop entry and the icons under `<prefix>/share`: what the Nix package installs |
| `notices [--check]` | THIRD-PARTY-NOTICES (the toolkit's `notices_command`): the licences of what the program embeds and links (Trame and its attributions, Roboto, Paper Mono, Lucide, Formula's standard library, the text library's crates); `--check` fails when it is not up to date |
| `site build <site> <out>`, `check`, `card` | the site's pages (Trame's `trame:site`), then the shop's: pricing, thanks, terms, refunds, privacy, imprint (`shop` in `tools/inspecteurtool/site.fm`; "Coming soon" until the shop is set up) |
| `update keygen \| pubkey \| manifest \| verify` | inspecteur's update key and its signed manifests |
| `licence keygen \| pubkey \| issue \| verify \| secrets`, `paddle [-apply]` | the licence's key pair, a licence issued by hand, a check, the licence Worker's secrets; the Paddle catalogue (Trame's `toolbox.licence_commands`, its docs/licence.md). `-dev` uses the development pair (`DEV_SEED`, public on purpose) |
| `package [version]`, `notes <version>`, `ship <patch\|minor\|major\|x.y.z>` | build the archive and checksum, print the release notes, or prepare the release commit and tag locally |
| `changelog new <type> <subject> <text>`, `check`, `preview` | a fragment of `changelog.d/`; all of them well formed (`check` runs it); what the next version brings |

`TRAME=<folder>` builds against another checkout of trame.

The commands are given to the toolkit's dispatcher (`toolbox.tool_main`); `build`, `test`, `check`, `changelog`,
`site`, `logo`, `notices`, `package`, `notes` and `ship` are the toolkit's own commands over the project
(`toolbox.Project` and `toolbox.Build_Options`, `tools/inspecteurtool/build.fm`). `live`, `shots` and `bench` run in
the toolkit's program session (`toolbox.Program_Session`: its headless sway, the DevTools server on a port the system
has free, so two runs at once never drive each other's window); each wait is for a condition, with a bound.

On Linux, `live` builds `build/automation/debug/inspecteur`.
`shots` and `bench` use the optimised `build/automation/release/inspecteur`.

The headless sway of `live` and `shots` draws on the CPU (pixman): inspecteur then draws with Mesa's software Vulkan.
`bench` uses sway's Vulkan renderer, so that inspecteur draws on the GPU as on a desktop.

The session has a runtime folder, a configuration folder and a data folder of its own (`live`: a cache too, for a dump
file; the others keep the person's, as fontconfig's cache costs most of a second to build again), and no
`XDG_CURRENT_DESKTOP`; the install's dialog is not offered unless a test asks for it. The toolkit's isolation gives inspecteur no session bus.
In CI alone (`CI` set), `live` hands it the runner's bus (`DBUS_SESSION_BUS_ADDRESS`, else the user manager's
`$XDG_RUNTIME_DIR/bus`) through `TRAME_TEST_BUS`, so that the Services section reaches the user's service manager; on a
desktop, inspecteur never reaches the person's bus. `live` acts only on what it made itself, and checks it before it
presses a key that acts:

- processes it started (`sleep` with a mark of its own in its command line, found by the mark and checked by its pid; a
  shell and two sleeps for End process tree): the rows selected, a tree's processes, the affinity and the dump act only
  once the confirmation, or the row selected, names those processes and no other;
- a transient service (`systemd-run --user --unit=inspecteur-live-<pid>`), stopped and reset at the end;
- an app of its own: a desktop entry in the session's data folder, and two sleeps in a scope named for it
  (`systemd-run --user --scope --unit=app-inspecteurlive<pid>-1.scope`); the group is killed only once the scope holds
  those two and nothing else;
- an autostart entry, and the install of the install's dialog and of `inspecteur --install` (the program, its desktop entry
  and icons), all in the session's folders.

Outside CI, `live` says so and skips the checks of the user's service. Without a session bus of its own (neither
address), it skips the app's group too. It never opens a web page, a file manager or a text editor: Search online, Open file location and Open unit file
would act on the person's desktop.

## The pictures, without the machine's data

`shots` runs `inspecteur --demo`: every reading (processes, CPU, memory, disks, interfaces, GPUs, services, startup
items, sockets, the system's details, a process's properties) comes from `src/demo.fm`, made up, in place of the
system's, and the demo acts on nothing. So the pictures show no host or user name, no home folder, no address or MAC
(the demo's are of the ranges kept for documentation: 192.0.2.0/24, 2001:db8::/32, 00:00:5e:00:53:xx), no service or app
of the machine. The demo fills its graphs' last minute before its first frame, so `shots` takes the pictures of the
graphs at once. Nothing else of the session is used:
no session bus. `live`'s own pictures (of the real machine) stay in `build/live`, which is not committed.

## Measures

`inspecteur --first-frame` reports the first submission of the main window and its timing (reading `/proc`, opening the
window, the first frame). At the end it reports what a sample and a frame cost. `bench` reads both lines. On the author's machine (16
cores, NVIDIA 595, about 200 processes):

| | |
|---|---|
| cold start (process start to the end of the first frame) | about 270 ms (261 to 279, median 270): `/proc` 14 ms, the window 215 to 230 ms, the first frame 30 ms |
| at rest, the table read each second | 1.0 to 1.1 % of one core, 187 MB resident (most of it the GPU driver) |
| Services shown (read every 3 s, the selected one's details and journal with them) | 1.6 % of one core |
| Connections shown (read each second) | 2.0 % of one core |
| a sample | 7.2 ms (`stat`, `statm` and `io` of about 200 processes) |
| a frame | 7.7 ms on the mean of a bench's frames (most of them with Services or Connections shown); at rest, a frame a second |

## Drive the window

An inspecteur started with `TRAME_DEVTOOLS=<port>` serves the Chrome DevTools Protocol: the toolkit's `trame cdp` reads its
box tree, clicks, types and takes pictures.

```sh
TRAME_DEVTOOLS=9222 build/inspecteur
build/trame cdp --port 9222 tree , shot window.png
```

## A change

- Comments and commit messages are in English. Comments say why.
- A setting is a `config.Def` in `src/settings.fm`, with its line in [configuration.md](configuration.md) (a test checks
  it).
- An action is a command of `COMMANDS` (`src/commands.fm`): its key, its menu line and its tooltip come from there, and
  the palette and the sheet of the keys list it. A test checks that no key does two things in one place.
- A reading of the system goes in a `*_linux.fm`, `*_windows.fm` or `*_darwin.fm` file, behind the plain structs of its model, and gets its demo's
  counterpart in `src/demo.fm` (see [src/md/infrastructure/porting.md](../src/md/infrastructure/porting.md)).
- What another program could use goes in trame, generic, with its documentation, its test and its changelog
  fragment; inspecteur then points to the toolkit's new tag.
- Write what a user sees changed as a fragment of `changelog.d/` (`inspecteurtool changelog new <type> <subject> <text>`;
  `changelog.d/README.md`). Never edit `CHANGELOG.md`: `ship` assembles the fragments into the version's section.
