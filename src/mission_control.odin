package inspecteur

// Mission Control: the whole machine on one page, in panels the user arranges: the machine's tiles and graphs, what the
// diagnosis says, the busiest processes by CPU and by memory, the services (the failed ones first), the network's
// sockets, what starts with the session, the system. Each panel is a view ("mission/<panel>": views.odin) docked in the
// section's dock space: its zones (the top, the left, the centre, the right, the bottom) hold stacks of panels, a tab
// each when a stack holds more than one; the lines between them resize them. A panel moves by its menu (a right click at
// its top, or its tab), by a drag of its tab, or by the palette: to another zone or stack, floating in the window, in a
// window of its own, or to an edge of the window. It can be closed and brought back from the panels' menu; Mission
// Control: the layout as at first (the palette, the bar's button) puts each panel back in its place. The views' memory
// keeps the layout, and the panels open at the last quit open again, in a window of their own too. A click on a line
// goes to its section; a right click opens its menu: its section, and what is related to it (a process's properties,
// service and connections; a service's process, details and journal).
//
// It reads nothing of its own: each section's reading (Mission Control asks every section to read while it is shown, or
// while one of its panels is out of it).

import "core:fmt"
import "core:math"
import "core:strings"
import "core:time"
import "gt:draw"
import lucide "gt:lucide"
import "gt:platform"
import "gt:ui"
import i18n "gt:i18n"
import timefmt "gt:timefmt"

Mission_Panel :: enum u32 { Machine = 1, Health, Cpu, Memory, Services, Network, Startup, System }

@(rodata)
MISSION_NAMES := [Mission_Panel]string{
	.Machine = "machine", .Health = "health", .Cpu = "cpu", .Memory = "memory",
	.Services = "services", .Network = "network", .Startup = "startup", .System = "system",
}

// Each panel's view.
@(rodata)
MISSION_VIEWS := [Mission_Panel]string{
	.Machine = "mission/machine", .Health = "mission/health", .Cpu = "mission/cpu", .Memory = "mission/memory",
	.Services = "mission/services", .Network = "mission/network", .Startup = "mission/startup", .System = "mission/system",
}

// (not rodata: i18n.later runs when the program starts)
MISSION_TITLES := [Mission_Panel]string{
	.Machine = i18n.later("Machine"), .Health = i18n.later("Health"), .Cpu = i18n.later("Busiest: CPU"), .Memory = i18n.later("Busiest: memory"),
	.Services = i18n.later("Services"), .Network = i18n.later("Network"), .Startup = i18n.later("Startup"), .System = i18n.later("System"),
}

@(rodata)
MISSION_ICONS := [Mission_Panel]string{
	.Machine = lucide.GAUGE, .Health = lucide.LIGHTBULB, .Cpu = lucide.CPU, .Memory = lucide.LAYERS_2,
	.Services = lucide.SETTINGS, .Network = lucide.GLOBE, .Startup = lucide.POWER, .System = lucide.INFO,
}

// The layout at first, each panel's home: the machine across the top; under it the health, the busiest processes by
// CPU and by memory side by side; under them the services, the network, and the startup with the system in tabs.
@(rodata)
MISSION_PLACES := [Mission_Panel]ui.View_Place{
	.Machine  = {space = MISSION_SPACE, edge = .Top},
	.Health   = {space = MISSION_SPACE, edge = .Left},
	.Cpu      = {space = MISSION_SPACE, edge = .Center},
	.Memory   = {space = MISSION_SPACE, edge = .Right},
	.Services = {space = MISSION_SPACE, edge = .Bottom, stack = 0},
	.Network  = {space = MISSION_SPACE, edge = .Bottom, stack = 1},
	.Startup  = {space = MISSION_SPACE, edge = .Bottom, stack = 2},
	.System   = {space = MISSION_SPACE, edge = .Bottom, stack = 2},
}

// The zones at first, as shares of the section (they follow the window): the machine a third of its height at the top,
// the bottom row a third of it; in the row between them, the health a third of the width at the left, the busiest by
// memory a third at the right, the busiest by CPU the rest in the centre. The bottom zone's three stacks share its
// width equally.
@(rodata)
MISSION_ZONES := ui.View_Dock_Options{extent_frac = #partial [ui.View_Edge]f32{.Top = 0.32, .Bottom = 0.34, .Left = 0.34, .Right = 0.33}}

// The order the panels open in at the start and come back in: a stack's tab shown is the last opened (Startup over
// System).
@(rodata)
MISSION_ORDER := [?]Mission_Panel{.Machine, .Health, .Cpu, .Memory, .Services, .Network, .System, .Startup}

// A panel's size floating or in a window of its own, at first (ems).
@(private = "file") MISSION_W_EM :: 46
@(private = "file") MISSION_H_EM :: 30

// The panels' menu's width, in ems: its last line ("Mission Control: the layout as at first") whole.
@(private = "file") MISSION_MENU_EM :: 22
// The CPU's and the memory's graphs in the Machine panel are never shorter (ems).
@(private = "file") MISSION_GRAPHS_LEAST_EM :: 9
// The lines a list panel shows at most.
MISSION_TOP :: 8

// The panels' menu, and a line's menu (a right click).
MISSION_MENU :: "inspecteur_mission_panels"
MISSION_LINE_MENU :: "inspecteur_mission_line"

Mission_Control :: struct {
	line:      Mission_Line,
	// the last frame (App.frames) a panel was built out of the section (floating, in a window, docked elsewhere): what
	// Mission Control sums up is read while it is (connections_shown)
	out_frame: int,
}

// What a line shows, for its menu: a process, a service or a startup item.
Mission_Line_Kind :: enum u8 { None, Process, Service, Startup }

Mission_Line :: struct {
	kind:  Mission_Line_Kind,
	pid:   i32,      // Process
	start: u64,      // Process: its identity with the pid
	name:  string,   // owned: Service, Startup
}

mission_init :: proc(app: ^App) {
	app.mission.out_frame = -MISSION_OUT_FRAMES - 1   // (no panel was out yet)
}

mission_destroy :: proc(app: ^App) {
	delete(app.mission.line.name)
}

// A panel built out of the section counts this many frames: a frame of the main window may come without one of a
// panel's window.
MISSION_OUT_FRAMES :: 2

// Once, at start-up, on the program's Views: each panel, its home in the section's dock space.
mission_register :: proc(app: ^App) {
	for p in Mission_Panel {
		ui.view_register(&app.views, MISSION_VIEWS[p], mission_view, ui.View_Options{
			title = MISSION_TITLES[p], icon = MISSION_ICONS[p], home = .Panel, home_place = MISSION_PLACES[p],
			width_em = MISSION_W_EM, height_em = MISSION_H_EM,
		})
	}
}

// At start-up: the panels open at the last quit (each at its very first start), where they were.
mission_restore :: proc(app: ^App) {
	for p in MISSION_ORDER { _ = ui.view_restore(&app.views, MISSION_VIEWS[p], app, first_start_open = true, owner = &app.main.state) }
}

// The panel of the view `id`.
@(private = "file")
mission_panel_of :: proc(id: string) -> Mission_Panel {
	for v, p in MISSION_VIEWS { if v == id { return p } }
	return .Machine
}

// The layout as at first: the zones' and stacks' sizes and the tabs shown back to the defaults, each panel back in its
// place (one floated, in a window or docked elsewhere comes back), those closed open again.
mission_reset :: proc(app: ^App) {
	for p in MISSION_ORDER {
		id := MISSION_VIEWS[p]
		if !ui.view_is_open(&app.views, id) { ui.view_open(&app.views, id, app, owner = &app.main.state) }
	}
	ui.views_space_reset(&app.views, MISSION_SPACE)
	tab_show(app, .Mission_Control)
	say(app, i18n.tr("Mission Control: the layout as at first"))
}

mission_panels_open :: proc(app: ^App) {
	tab_show(app, .Mission_Control)
	ui.menu_open(MISSION_MENU, ui.Vec2{app.bar_rect.max.x - ui.font_size() * 16, app.bar_rect.max.y}, from_keyboard = true)
}

build_mission :: proc(app: ^App, em: f32) {
	shown := 0
	for id in MISSION_VIEWS { if ui.view_is_open(&app.views, id) { shown += 1 } }
	section_bar(app, i18n.tr("Mission Control"), fmt.tprintf(i18n.tr("%d of %d panels: a right click at the top of one moves it"), shown, len(Mission_Panel)), em, nil, mission_bar_right)
	ui.next({width = ui.fill(), height = ui.fill()})
	if ui.views_dock(&app.views, MISSION_SPACE, MISSION_ZONES) {}
	mission_menu(app, em)
}

// Each frame (the main window's build): a panel the user closed is said, with where it comes back from.
mission_closed_say :: proc(app: ^App) {
	for id, p in MISSION_VIEWS {
		if code, ok := ui.view_ended(&app.views, id); ok && code == ui.VIEW_CANCELLED {
			say(app, i18n.tr("%s closed: the panels' menu brings it back"), i18n.tr(MISSION_TITLES[p]))
		}
	}
}

// A panel's view: the panel, wherever it is. Out of the section (floating, in a window of its own, docked elsewhere),
// what Mission Control sums up is read; in a window of its own, a line's menu is that window's, and a line clicked
// shows its section in the main window, which comes forward.
@(private = "file")
mission_view :: proc(v: ^ui.View, app: ^App) {
	em := ui.font_size()
	if v.presentation != .Panel || v.place.space != MISSION_SPACE {
		if app.frames - app.mission.out_frame > MISSION_OUT_FRAMES { mission_read(app) }
		app.mission.out_frame = app.frames
	}
	tab := app.tab
	mission_panel(app, mission_panel_of(v.id), em)
	if v.presentation == .External {
		mission_line_menu(app, em)
		if app.tab != tab { platform.raise_window(app.main.win) }
	}
}

// Whether a panel was built out of the section lately.
mission_out :: proc(app: ^App) -> bool { return app.frames - app.mission.out_frame <= MISSION_OUT_FRAMES }

// The bar's right: the panels' menu, the layout as at first.
@(private = "file")
mission_bar_right :: proc(app: ^App, em: f32) {
	if tool_button("mission_panels", lucide.LAYOUT_GRID, cmd_tip(.Mission_Panels), true, em, Cmd.Mission_Panels) {
		ui.menu_open(MISSION_MENU, ui.mouse_pos())
	}
	if tool_button("mission_reset", lucide.ROTATE_CCW, cmd_tip(.Mission_Reset), true, em, Cmd.Mission_Reset) { mission_reset(app) }
	ui.space(ui.SPACE_2)
}

// Each panel, shown or not (a click brings a closed one back beside the others, or closes a shown one); the layout as
// at first.
@(private = "file")
mission_menu :: proc(app: ^App, em: f32) {
	if ui.menu(MISSION_MENU, em * MISSION_MENU_EM) {
		ui.menu_heading(i18n.tr("Panels"))
		for p in Mission_Panel {
			id := MISSION_VIEWS[p]
			on := ui.view_is_open(&app.views, id)
			if ui.menu_item(i18n.tr(MISSION_TITLES[p]), checked = on).clicked {
				// (one brought back opens where it was last: the views' memory)
				if on { ui.view_close(&app.views, id) } else { ui.view_open(&app.views, id, app, owner = &app.main.state) }
			}
		}
		ui.menu_separator()
		if ui.menu_item(cmd_label(.Mission_Reset)).clicked { mission_reset(app) }
	}
}

// What Mission Control sums up, read now: each section (when it is shown, or one of its panels is out of it).
mission_read :: proc(app: ^App) {
	connections_ask(app)
	if !app.information.asked { information_ask(&app.information) }
	services_ask(app)
	startup_ask(app)
}

mission_panel :: proc(app: ^App, p: Mission_Panel, em: f32) {
	ui.next({width = ui.fill(), height = ui.fill(), axis = .Y, bg = surface("well")})
	body := ui.build_box({.Draw_Background, .Clip, .View_Scroll_Y, .View_Clamp_Y}, fmt.tprintf("###mc_%s", MISSION_NAMES[p]))
	// (the body is the parent for the block's length: `if !ui.parent(...) { return }` would let it go at once)
	if ui.parent(body) {
		ui.space(ui.SPACE_2)
		switch p {
		case .Machine:  mission_machine(app, em)
		case .Health:   mission_health(app, em)
		case .Cpu:      mission_busiest(app, em, false)
		case .Memory:   mission_busiest(app, em, true)
		case .Services: mission_services(app, em)
		case .Network:  mission_network(app, em)
		case .Startup:  mission_startup(app, em)
		case .System:   mission_system(app, em)
		}
	}
}

// The tiles of the machine (the Processes section's summary), then the CPU's and the memory's last minute, as tall as
// the panel leaves them (at least MISSION_GRAPHS_LEAST_EM).
@(private = "file")
mission_machine :: proc(app: ^App, em: f32) {
	m := &app.machine
	summary_build(app, em)
	ui.next({width = ui.fill(), height = ui.fill_least(em * MISSION_GRAPHS_LEAST_EM), axis = .X})
	if ui.row(id = "###mc_graphs") {
		ui.space(ui.SPACE_3)
		ui.next({width = ui.fill(), height = ui.pct(1), axis = .Y})
		if ui.column(id = "###mc_cpu") { captioned_graph(app, "mc_cpu_graph", i18n.tr("CPU"), {{&m.cpu_hist, hue(app, HUE_CPU), ""}}, 100, percent_top, em, ui.fill()) }
		ui.space(ui.SPACE_3)
		ui.next({width = ui.fill(), height = ui.pct(1), axis = .Y})
		if ui.column(id = "###mc_mem") { captioned_graph(app, "mc_mem_graph", i18n.tr("Memory"), {{&m.mem_hist, hue(app, HUE_MEMORY), ""}}, 100, percent_top, em, ui.fill()) }
		ui.space(ui.SPACE_3)
	}
	ui.space(ui.SPACE_2)
}

// The machine's pulse: a word for the state the diagnosis finds, in its colour; the (i) whose tooltip says each finding;
// a trace as a heart monitor's, a beat per sample of the CPU, as high as the processors were busy, the newest written
// at the right between two samples (src/md/features/health-pulse.md).
@(private = "file")
mission_health :: proc(app: ^App, em: f32) {
	findings := diagnose(app)
	worst := Finding_Level.Fine
	for f in findings { worst = max(worst, f.level) }
	tag := worst == .Bad ? "bad" : worst == .Warn ? "warn" : "good"
	word := worst == .Bad ? i18n.tr("Struggling") : worst == .Warn ? i18n.tr("Under strain") : i18n.tr("Healthy")
	ui.next({width = ui.fill(), height = ui.px(ui.dense(em * 2.2)), axis = .X, cross = .Center})
	if ui.row(.Center, {}, "###mc_health_head") {
		ui.space(ui.SPACE_3)
		if ui.tags(tag) {
			ui.next({width = ui.text_size(), height = ui.pct(1), text_pad = 0, font_size = em * 1.25})
			ui.label(fmt.tprintf("%s###mc_health_word", word))
		}
		ui.space(ui.SPACE_2)
		if ui.tags("weak") {
			ui.next({width = ui.text_size(), height = ui.pct(1), text_pad = 0})
			ui.label(fmt.tprintf("%s###mc_health_cpu", fmt.tprintf(i18n.tr("CPU %s"), percent_text(f64(app.machine.cpu)))))
		}
		ui.spacer(ui.fill())
		// (i): every finding, in its words
		ui.next({width = ui.px(em * 1.8), height = ui.px(em * 1.8), font = app.icons, font_size = em, text_align = .Center, text_pad = 0, cursor = .Help})
		info: ui.Signal
		if ui.tags("weak") { info = ui.signal(ui.build_box({.Clickable, .Draw_Text, .No_Text_Trunc, .Draw_Hot_Effects}, fmt.tprintf("%s###mc_health_info", lucide.INFO))) }
		if info.clicked { diagnosis_open(app) }
		if ui.hovered_for(info) {
			if ui.tooltip() {
				ui.next({width = ui.px(em * 24), height = ui.children_sum(), axis = .Y})
				if ui.column(id = "###mc_health_tip") {
					for f, k in findings {
						ui.next({width = ui.fill()})
						// (a tooltip's: it goes when the pointer moves, so nothing selects in it; the diagnosis has the words)
						if ui.style({text_pad = em * ui.SPACE_1}) { ui.paragraph(fmt.tprintf("%s %s###f%d", f.level == .Bad ? "●" : f.level == .Warn ? "▲" : "✓", ui.text_shown(f.text), k), selectable = false) }
					}
					if ui.tags("weak") {
						ui.next({width = ui.fill()})
						if ui.style({text_pad = em * ui.SPACE_1}) { ui.paragraph(fmt.tprintf("%s###more", fmt.tprintf(i18n.tr("A click, or %s: why it is slow, in full."), ui.command_shortcut(COMMANDS[.Diagnose]))), selectable = false) }
					}
				}
			}
		}
		ui.space(ui.SPACE_2)
	}
	d := ui.frame_new(Pulse_Draw)
	d.values = ui.value_history_values(&app.machine.cpu_hist, ui.frame_allocator())
	if ui.tags(tag) { d.color = ui.color("text") }
	d.grid = ui.color("border")
	d.scale, d.em = ui.scale(), em
	d.phase, d.flash = 1, 0
	if ui.animations_on() {
		since := time.duration_milliseconds(time.tick_since(app.machine.cpu_at))
		moving: bool
		d.phase, d.flash, moving = pulse_motion(since, f64(app.settings.refresh_ms), app.machine.cpu)
		// (a frame per refresh of the screen while the head writes or a flash fades; none for a still trace)
		if moving { ui.wake_within(ui.current_state(), PULSE_FRAME_MS) }
	}
	ui.next({width = ui.fill(), height = ui.fill()})
	ui.custom("###mc_pulse", pulse_draw, d)
}

@(private = "file")
Pulse_Draw :: struct { values: []f32, color, grid: ui.Color, scale, em, phase, flash: f32 }

// Where the spike is along a beat (PULSE_BEAT's highest point): the flash goes off when the head passes it.
@(private = "file") PULSE_SPIKE :: 0.46
// How fast the flash fades (ms for it to fall to 1/e).
@(private = "file") PULSE_FLASH_MS :: 160.0
// Below this the flash is not drawn, and asks for no frame.
@(private = "file") PULSE_FLASH_LEAST :: 0.01
// The time between two frames while the trace moves.
@(private = "file") PULSE_FRAME_MS :: 16

// The pulse's state, `since` ms after the last CPU sample, with a refresh every `period` ms and the processors `cpu` %
// busy: how far the head wrote the newest beat (0..1), the flash (0..1), and whether a next frame shows a change.
// Writing: phase < 1. Flashing: the head passed the spike less than a few PULSE_FLASH_MS ago. Still: neither.
pulse_motion :: proc(since, period: f64, cpu: f32) -> (phase, flash: f32, moving: bool) {
	if period <= 0 { return 1, 0, false }
	t := max(since, 0)
	phase = f32(min(t / period, 1))
	past := t - PULSE_SPIKE * period
	if past >= 0 {
		flash = f32(math.exp(-past / PULSE_FLASH_MS)) * (0.35 + 0.65 * clamp(cpu / 100, 0, 1))
		if flash < PULSE_FLASH_LEAST { flash = 0 }
	}
	moving = phase < 1 || flash > 0
	return
}

// One beat, as a heart monitor draws it: x along the beat (0..1), y as a share of the spike's height (up is positive).
@(private = "file", rodata)
PULSE_BEAT := [?][2]f32{{0, 0}, {0.28, 0}, {0.33, 0.09}, {0.38, 0}, {0.42, -0.10}, {0.46, 1}, {0.50, -0.30}, {0.55, 0}, {0.66, 0.16}, {0.75, 0}, {1, 0}}

// A beat's width, in ems: the trace shows as many as fit.
@(private = "file") PULSE_BEAT_EM :: 3.6

@(private = "file")
pulse_draw :: proc(b: ^ui.Box, user: rawptr, dc: ^draw.Context) {
	d := (^Pulse_Draw)(user)
	r := b.rect
	w, h := r.max.x - r.min.x, r.max.y - r.min.y
	if w < 4 || h < 4 { return }
	p := max(1, d.scale)
	// (a faint grid, as on the monitor's glass)
	g := d.grid
	g.a *= 0.35
	for k in 1 ..< 4 { draw.rect(dc, {{r.min.x, r.min.y + h * f32(k) / 4}, {r.max.x, r.min.y + h * f32(k) / 4 + p}}, g) }
	beat := d.em * PULSE_BEAT_EM
	n := min(len(d.values), int(w / beat) + 2)
	if n == 0 { return }
	values := d.values[len(d.values) - n:]
	base := r.min.y + h * 0.68
	room := h * 0.6
	// (the head at the right edge: the newest beat starts there at phase 0 and is whole one beat in at phase 1)
	pts := make([dynamic]draw.Vec2, 0, n * len(PULSE_BEAT) + 1, context.temp_allocator)
	for v, i in values {
		x0 := r.max.x - (f32(n - 1 - i) + d.phase) * beat
		amp := room * (0.18 + 0.82 * clamp(v / 100, 0, 1))
		newest := i == n - 1
		prev := PULSE_BEAT[0]
		for q in PULSE_BEAT {
			if newest && q[0] > d.phase {
				// (the head: the beat's line cut where it is written so far)
				t := (d.phase - prev[0]) / max(q[0] - prev[0], 1e-6)
				y := prev[1] + (q[1] - prev[1]) * t
				append(&pts, draw.Vec2{x0 + d.phase * beat, base - y * amp})
				break
			}
			append(&pts, draw.Vec2{x0 + q[0] * beat, base - q[1] * amp})
			prev = q
		}
	}
	if len(pts) < 2 { return }
	head := pts[len(pts) - 1]
	draw.push_clip(dc, r)
	defer draw.pop_clip(dc)
	// the glow: the trace again, blurred and added as light, twice: a tight bloom and a wide halo that swells with the
	// flash (src/md/features/health-pulse.md)
	glow := d.color
	glow.a = 1
	PULSE_GLOWS :: [2]struct { sigma, width, alpha, flash: f32 }{{2.5, 3, 0.8, 0.2}, {10, 7, 0.35, 0.65}}
	for g in PULSE_GLOWS {
		filters := [1]draw.Filter{draw.filter_blur(g.sigma * p)}
		draw.push_effects(dc, r, {alpha = min(g.alpha + g.flash * d.flash, 1), filters = filters[:], blend = .Plus_Lighter})
		draw.polyline(dc, pts[:], g.width * p * (1 + 0.8 * d.flash), glow)
		spot := (g.width + 3) * p * (1 + 1.5 * d.flash)
		draw.rect(dc, {head - spot, head + spot}, glow, spot)
		draw.pop_layer(dc)
	}
	// (the older beats fade: the trace is drawn in pieces, the newest brightest; the whole line pulses with the flash)
	line := pulse_whiter(d.color, 0.45 * d.flash)
	pieces :: 4
	per := max(len(pts) / pieces, 2)
	for k in 0 ..< pieces {
		lo := k * per
		hi := k == pieces - 1 ? len(pts) : min((k + 1) * per + 1, len(pts))
		if hi - lo < 2 { continue }
		c := line
		c.a *= 0.35 + 0.65 * f32(k + 1) / pieces
		draw.polyline(dc, pts[lo:hi], 1.8 * p * (1 + 0.7 * d.flash), c)
	}
	// (the phosphor is hottest where it was just written: the last stretch whiter)
	hot := max(len(pts) - len(PULSE_BEAT) / 2, 0)
	draw.polyline(dc, pts[hot:], 1.2 * p, pulse_whiter(d.color, 0.55))
	// the head: a bright dot, larger while it flashes
	dot := 3 * p * (1 + 0.8 * d.flash)
	draw.rect(dc, {head - dot, head + dot}, pulse_whiter(d.color, 0.4 + 0.6 * d.flash), dot)
}

// `c` moved `k` (0..1) of the way to white, its alpha kept.
@(private = "file")
pulse_whiter :: proc(c: ui.Color, k: f32) -> ui.Color {
	return {c.r + (1 - c.r) * k, c.g + (1 - c.g) * k, c.b + (1 - c.b) * k, c.a}
}

// The processes that use the most CPU (or private memory), each with its share as a bar; a click shows it in Processes.
@(private = "file")
mission_busiest :: proc(app: ^App, em: f32, memory: bool) {
	// (ranked at the sample: ranking_make)
	order := app.ranking.busiest[memory ? .Memory : .Cpu][:]
	procs := app.sampler.procs[:]
	top := order[:min(len(order), MISSION_TOP)]
	most := f32(1)
	if len(top) > 0 { most = memory ? max(f32(procs[top[0]].private), 1) : max(procs[top[0]].cpu, 1) }
	for i, k in top {
		p := procs[i]
		value := memory ? timefmt.size(i64(p.private)) : percent_text(f64(p.cpu), 1)
		share := memory ? f32(p.private) / most : p.cpu / most
		if mission_line(app, fmt.tprintf("mc_%s_%d", memory ? "mem" : "cpu", k), p.name, fmt.tprintf(i18n.tr("PID %d"), p.pid), value, share, "", em, {kind = .Process, pid = p.pid, start = p.start}) {
			processes_reveal(app, p.pid, p.start)
		}
	}
}

// The network: its rate, the sockets that listen and those connected; the processes with the most sockets.
@(private = "file")
mission_network :: proc(app: ^App, em: f32) {
	m := &app.machine
	c := &app.connections
	// (counted when the sockets were read: connections_count)
	mission_note(fmt.tprintf(i18n.tr("%s now; %d listening, %d connected"), bits_text(m.net_rate), c.listening, c.connected), em)
	list := c.holders[:]
	most := len(list) > 0 ? f32(list[0].n) : 1
	for h, k in list[:min(len(list), MISSION_TOP)] {
		name := fmt.tprintf(i18n.tr("PID %d"), h.pid)
		// (by its pid alone: a socket's process often comes with no start time)
		start := h.start
		if q := find_pid(&app.sampler, h.pid); q != nil && !q.ended { name, start = q.name, q.start }
		if mission_line(app, fmt.tprintf("mc_net_%d", k), name, fmt.tprintf(i18n.tr("PID %d"), h.pid), fmt.tprintf(i18n.tr(h.n, "%d socket", "%d sockets"), h.n), f32(h.n) / most, "", em, {kind = .Process, pid = h.pid, start = start}) {
			mission_show_connections(app, h.pid)
		}
	}
}

// A line of a list panel: its name, a faint detail, its value at the right, a bar of its share (-1: none), in the
// colour of `tag`. True when clicked anywhere on it; a right click opens the menu of what it shows (`line`, its name
// not kept: it is cloned when the menu opens). Its texts are plain labels: a clickable label would take the click.
// The panel's width, from which a line keeps less: under MISSION_FULL_EM no detail, under MISSION_BAR_EM no bar either.
// The value is never cut; the name is, with an ellipsis, and its tooltip says it whole.
@(private = "file") MISSION_FULL_EM :: 26
@(private = "file") MISSION_BAR_EM :: 17

mission_line :: proc(app: ^App, id, name, detail, value: string, share: f32, tag: string, em: f32, line: Mission_Line) -> bool {
	ui.next({width = ui.fill(), height = ui.px(ui.dense(em * 1.9)), axis = .X, cross = .Center})
	ui.push_tags("list_row")
	b := ui.build_box({.Clickable, .Draw_Hot_Effects, .Hot_Within}, fmt.tprintf("###%s", id))
	ui.pop_tags()
	b.cursor = .Hand
	sig := ui.signal(b)
	// (the row's width at the last layout: 0 at its first build, shown whole then)
	wide := b.size.x <= 0 || b.size.x >= em * MISSION_FULL_EM
	bar := b.size.x <= 0 || b.size.x >= em * MISSION_BAR_EM
	if sig.right_clicked { mission_line_menu_open(app, line, ui.mouse_pos()) }
	if ui.parent(b) {
		ui.space(ui.SPACE_3)
		if tag != "" { ui.push_tags(tag) }
		ui.next({width = ui.fill(), height = ui.pct(1), text_pad = 0})
		n := ui.label(fmt.tprintf("%s###n", ui.text_shown(name)))
		if tag != "" { ui.pop_tags() }
		d: ui.Signal
		if detail != "" && wide {
			if ui.tags("weak") {
				ui.space(ui.SPACE_2)
				ui.next({width = ui.px(em * 6), height = ui.pct(1), text_pad = 0, font_size = em * 0.9})
				d = ui.label(fmt.tprintf("%s###d", ui.text_shown(detail)))
			}
		}
		// the row's tooltip: what its line cuts, whole
		if text_cut(n.box, name) || d.box != nil && text_cut(d.box, detail) || !wide && detail != "" {
			tip_after(sig, detail == "" ? name : fmt.tprintf("%s, %s", name, detail))
		}
		if share >= 0 && bar {
			ui.space(ui.SPACE_2)
			ui.next({width = ui.px(em * 4.5), height = ui.px(em * 0.5)})
			ui.meter_bar("###bar", clamp(share, 0, 1))
		}
		// (the value as wide as its text: never cut)
		ui.space(ui.SPACE_2)
		ui.next({width = ui.text_size(), height = ui.pct(1), text_pad = 0})
		ui.label(fmt.tprintf("%s###v", value))
		ui.space(ui.SPACE_3)
	}
	return sig.clicked
}

// A line's menu, opened at `pos` on what it shows.
@(private = "file")
mission_line_menu_open :: proc(app: ^App, line: Mission_Line, pos: ui.Vec2) {
	mc := &app.mission
	delete(mc.line.name)
	mc.line = line
	mc.line.name = strings.clone(line.name)
	ui.menu_open(MISSION_LINE_MENU, pos)
}

// The menu of a line: its section first, then what is related to it. The process is found again by its pid and start
// time (gone: the menu closes); the service and the startup item by their names in their sections.
mission_line_menu :: proc(app: ^App, em: f32) {
	mc := &app.mission
	if ui.menu(MISSION_LINE_MENU, em * 16) {
		line := mc.line
		switch line.kind {
		case .None:
			ui.menu_close()
		case .Process:
			p := find_proc(&app.sampler, line.pid, line.start)
			if p == nil { ui.menu_close(); return }
			if ui.menu_item(i18n.tr("Show in Processes"), icon = lucide.LAYOUT_LIST, icon_font = app.icons).clicked { processes_reveal(app, p.pid, p.start) }
			if ui.menu_item(cmd_label(.Properties), icon = COMMANDS[.Properties].icon, icon_font = app.icons).clicked {
				props_open(app, p.pid, p.start)
			}
			ui.menu_separator()
			if ui.menu_item(cmd_label(.Go_To_Service), icon = COMMANDS[.Go_To_Service].icon, disabled = !proc_has_service(p), icon_font = app.icons).clicked { go_to_service(app, p) }
			if ui.menu_item(i18n.tr("Show its connections"), icon = lucide.GLOBE, icon_font = app.icons).clicked { mission_show_connections(app, p.pid) }
			ui.menu_separator()
			if ui.menu_item(cmd_label(.Open_Location), icon = COMMANDS[.Open_Location].icon, disabled = p.exe == "", icon_font = app.icons).clicked { open_location(app, p) }
			if ui.menu_item(cmd_label(.Copy_Command), icon = COMMANDS[.Copy_Command].icon, disabled = p.cmdline == "", icon_font = app.icons).clicked { copy_command(app, p) }
		case .Service:
			mission_service_menu_items(app, line.name)
		case .Startup:
			if ui.menu_item(i18n.tr("Show in Startup"), icon = lucide.POWER, icon_font = app.icons).clicked { tab_show(app, .Startup) }
		}
	}
}

// Connections, filtered on the process's pid.
mission_show_connections :: proc(app: ^App, pid: i32) {
	tab_show(app, .Connections)
	ui.line_edit_set(&app.search, fmt.tprintf("%d", pid))
}

mission_note :: proc(text: string, em: f32) {
	if ui.tags("weak") {
		// (its height: its lines'; a paragraph has no children to sum)
		ui.next({width = ui.fill(), text_pad = em * ui.SPACE_3})   // (the rows' lead: the note's words line up with theirs)
		ui.paragraph(fmt.tprintf("%s###mc_note_%s", ui.text_shown(text), ui.text_shown(text)))
	}
}

// A link at a panel's end to its section ("Why is it slow? (F2)").
mission_more :: proc(app: ^App, id, text: string, em: f32) -> (clicked: bool) {
	ui.space(ui.SPACE_1)
	ui.next({width = ui.fill(), height = ui.px(em * 1.8), axis = .X, cross = .Center})
	if ui.row(.Center, {}, fmt.tprintf("###%s_row", id)) {
		ui.space(ui.SPACE_3)
		ui.next({width = ui.text_size(), height = ui.pct(1), text_pad = 0, cursor = .Hand, fg = ui.color("link")})
		clicked = ui.signal(ui.build_box({.Clickable, .Draw_Text}, fmt.tprintf("%s →###%s", text, id))).clicked
	}
	return
}
