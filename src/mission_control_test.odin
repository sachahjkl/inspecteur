package inspecteur

import "core:testing"

// The pulse's frames end: a sample awaited past its period (a paused refresh) leaves the head at the beat's end and
// the flash out, so nothing asks for a frame (src/md/features/health-pulse.md).
@(test)
the_pulse_stops_when_the_samples_stop :: proc(t: ^testing.T) {
	phase, flash, moving := pulse_motion(10_000, 1000, 100)
	testing.expect_value(t, phase, 1)
	testing.expect_value(t, flash, 0)
	testing.expect(t, !moving, "a still trace asks for no frame")
}

// While the head writes, it moves; the flash goes off at the spike, brighter on a busier processor.
@(test)
the_pulse_writes_and_flashes :: proc(t: ^testing.T) {
	phase, flash, moving := pulse_motion(200, 1000, 50)
	testing.expect(t, phase > 0.19 && phase < 0.21, "the head a fifth of the way")
	testing.expect_value(t, flash, 0)
	testing.expect(t, moving, "the head writes")
	_, busy, _ := pulse_motion(470, 1000, 100)
	_, idle, _ := pulse_motion(470, 1000, 0)
	testing.expect(t, busy > idle && idle > 0, "a flash after the spike, brighter when busy")
	_, none, still := pulse_motion(0, 0, 50)
	testing.expect(t, none == 0 && !still, "no period: still")
}
