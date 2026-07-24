# 16 - Animation

## Principles

Motion should explain continuity, hierarchy, and state. It must be fast enough for timed practice, calm enough for anxious users, and cheap enough for 2 GB RAM devices. Avoid decorative perpetual motion.

## Timing

| Token             |   Duration | Use                                  |
| ----------------- | ---------: | ------------------------------------ |
| `motion.fast`     |     120 ms | Press, icon state, opacity           |
| `motion.standard` |     250 ms | Navigation, surface transition       |
| `motion.emphasis` |     400 ms | Result reveal or download completion |
| `motion.long`     | 600 ms max | Reserved for onboarding illustration |

Use standard Material easing curves. Do not animate timer text every second; update the visual value efficiently and announce only thresholds.

## Reduced Motion

When reduced motion is enabled, replace movement with instant state changes or a 120 ms fade. Remove parallax, repeated scale effects, auto-advancing carousels, and celebratory loops.

## Performance

Animate transform and opacity where possible. Avoid large blur effects, expensive shadows, or rebuilding the full question list during a question transition. Test animation frame time on a 2 GB Android device and ensure no animation blocks input or exam submission.
