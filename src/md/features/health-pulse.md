# The Health panel's pulse

Mission Control's Health panel draws the machine's CPU as a heart monitor's trace: one beat per CPU sample, as high
as the processors were busy, the newest at the right. Code: `mission_health` and `pulse_draw` in
`src/mission_control.fm`.

## Why it moves between samples

A trace that changes only once a second reads as a still picture. The monitor writes the newest beat while the next
sample is awaited: a write head sits at the right edge, and the trace scrolls left under it.

- The phase is the time since the last CPU sample, as a share of the refresh period (`processes.refresh_ms`), held
  at 1. At phase 0 the newest beat starts at the right edge; at phase 1 it is whole, one beat in from the edge. A new
  sample sets the phase back to 0, and every beat lands where the last frame left it: the trace never jumps.
- The phase comes from the time of the sample, not from a count of frames: a late frame draws the right place.
- No point is guessed. The head writes a beat whose value is already known; when the sample is late, the head stops
  at the end of the beat and waits.

## The strobe and the glow

- When the head passes the beat's spike, the line pulses: it grows thicker and whiter, its glow swells, and the head's
  dot grows. The pulse fades in about 0.2 s. A busier processor pulses brighter.
- The pulse is the line's alone. A wash of the whole panel was tried and refused: the panel blinked, and the eye left
  the trace.
- The glow is the trace drawn again, wide, in a layer that the toolkit blurs and adds to what is under it (Plus
  Lighter). A wide translucent line was refused: it reads as a thick line, not as light.
- The last part of the trace, near the head, is drawn whiter: the phosphor is hottest where it was just written.

The offscreen test draws a fixed history with the Health panel's callback.
It compares the result with an empty history over the same opaque background.
Check the bright trace, a halo beyond the stroke, and unchanged background on both sides.
A background channel absent from the glow distinguishes Plus Lighter from source over.

## When it stops

- The window asks for frames only while the head moves or a flash fades. With the refresh paused (Ctrl+Space, Ctrl
  held), the phase reaches 1, the flash ends, and the frames stop: no frame is drawn for a still picture.
- Without animations (Appearance › Animations, or the desktop's wish for less motion), the phase is 1 and there is no
  flash: the trace moves with the samples alone.
- The frames are asked only while the panel is built: in another section, or with the panel closed, nothing runs.
- `pulse_motion` holds this state machine (writing, flashing, still). Its unit test checks that a paused refresh
  ends the motion.
