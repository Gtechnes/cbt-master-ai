# 13 - Accessibility

## Target

Design and test to WCAG 2.2 AA principles and Flutter platform accessibility. The product must support TalkBack, VoiceOver, keyboard navigation where applicable, system text scaling, high contrast, reduced motion, portrait/landscape, and dark theme.

## Requirements

- Text contrast at least 4.5:1; large text at least 3:1; component boundaries at least 3:1.
- Minimum 48 x 48 dp touch targets with at least 8 dp separation where possible.
- Every control has a meaningful semantic label, role, value, hint, and state.
- Focus order follows visual and task order; dialogs trap focus and return it on close.
- Do not use color, position, sound, or animation alone to convey state.
- Timer warnings are announced at meaningful thresholds, not every second.
- Charts include a text summary and data table or accessible list.
- Error messages are adjacent to fields and announced through live-region semantics where appropriate.
- Support 200% text scaling without clipping, overlap, or hidden actions.
- Avoid flashing content and respect `MediaQuery.disableAnimations`/reduced motion.

## CBT Accessibility

Question number, answered state, flagged state, selected answer, and time remaining must be announced. Option tiles behave like a radio group with one selected value. The question navigator exposes a concise label such as `Question 4 of 20, answered, flagged`.

## Testing

Test every release with TalkBack on Android API 24 and a current Android device, VoiceOver on iOS 14+ and a current iPhone, 200% text scale, keyboard/switch access where supported, dark theme, grayscale, and an automated contrast/accessibility scan. Include a user with assistive-technology experience in beta testing.
