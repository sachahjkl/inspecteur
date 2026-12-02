// inspecteurtool: the project's machinery, one program, whatever the shell.
//
//   odin run tools/inspecteurtool -collection:gt=ext/gui_toolkit/src -out:build/inspecteurtool -- <command>
//   (build.sh and build.bat are its shortcuts for `build`)
//
// What it needs is on the path: git, odin, cargo (the toolkit's text library); sway for live, shots and bench.
// GT=<folder>: another checkout of gui_toolkit (its root, not its src). The dispatcher, the changelog's, the site's,
// the release's, the logo's, the notices' and the build, test and check commands are the toolkit's (gt:toolbox,
// docs/toolbox.md).
package inspecteurtool

import changelog "gt:changelog"
import cli "gt:cli"
import release "gt:release"
import toolbox "gt:toolbox"
import inspecteur_licence "../../src/licence"
import inspecteur_update "../../src/update"

// The development pair's private key, public on purpose ("inspecteur-dev-licence-seed-01!!"): the tests, the pictures
// and the shop's sandbox register with it; only a debug build of inspecteur accepts it (src/licence/product.odin).
DEV_SEED :: "aW5zcGVjdGV1ci1kZXYtbGljZW5jZS1zZWVkLTAxISE"

// The `licence` and `paddle` commands: inspecteur's licence (src/licence.odin), its development pair, its Paddle
// catalogue.
LICENCE_TOOL :: toolbox.Licence_Tool{
	product  = inspecteur_licence.PRODUCT,
	dev_seed = DEV_SEED,
	hint     = "Open inspecteur's settings (Ctrl+,), the General page: choose this file, or paste the key there.",
	paddle   = {name = "Inspecteur User License", description = "A personal, perpetual licence of inspecteur, the task manager.", amounts = "supporter=1500", currency = "EUR"},
}

main :: proc() {
	p := project()
	r := release.commands(release_config(p))
	l := toolbox.licence_commands(LICENCE_TOOL)
	b := toolbox.build_commands(build_options())
	toolbox.tool_main("inspecteurtool", {
		b[0],
		{name = "prepare", usage = ": builds the native library and Windows runtime assets (for CI caching)", run = run_prepare},
		b[1], b[2],
		{name = "live", usage = "[--keep]: the real program in a sway nobody sees, driven as a person would; it acts only on what it made", run = run_live},
		toolbox.logo_command(logo()),
		{name = "shots", usage = "[--out folder]: the pictures of the documentation, of the demo's made-up machine, in a sway nobody sees", run = run_shots},
		{name = "bench", usage = "[--software] [--no-build] [seconds]: a release build in a sway nobody sees: the time to its first frame, its CPU use at rest", run = run_bench},
		{name = "bench_reader", usage = "[--fast]: opt-in benchmark of the Linux readers (real /proc and 5,000-process synthetic tree) and neutral pipeline", run = run_bench_reader},
		{name = "desktop_files", usage = "<prefix>: the desktop entry and the icons under <prefix>/share (the Nix package's)", run = run_desktop_files},
		toolbox.notices_command(p),
		r[0], r[1], r[2],
		{name = "update", usage = "keygen <file> | pubkey | manifest <program> <version> - <out> | verify <manifest> -: inspecteur's update key and manifests", run = proc(args: []string) -> cli.Exit { return toolbox.update_command(inspecteur_update.PRODUCT, args) }},
		changelog.command(p),
		toolbox.i18n_command(I18N),
		site_command(),
		l[0], l[1],
	}, toolbox.ROOT_MARK_DEFAULT)
}
