# 14 - Micro-Interactions

Micro-interactions clarify state and reward progress without distracting from study.

| Interaction      | Behavior                                                                |
| ---------------- | ----------------------------------------------------------------------- |
| Option selection | Immediate selected border/icon; no bounce or sound required             |
| Next question    | Content crossfade/slide within 200 ms; preserve reading position        |
| Flag             | Icon state changes with a brief semantic announcement                   |
| Download         | Progress updates at meaningful intervals; pause/resume is explicit      |
| Sync complete    | Compact status update with last synced time; no modal interruption      |
| Correct result   | Calm check icon and summary; no confetti during a serious result review |
| Error            | Inline message plus recovery action; preserve entered data              |
| Submit           | Confirmation sheet with question count and unanswered count             |
| Save/resume      | Snackbar or banner confirms progress saved locally                      |
| Theme change     | Transition surfaces without flashing; persist selection                 |

Every interaction has a no-motion fallback. Haptic feedback is optional, short, and never the only indication of a state.
