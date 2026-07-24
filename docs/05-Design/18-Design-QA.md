# 18 - Design QA and Handoff

## Handoff Package

Every feature handoff contains the Figma route/frame, responsive variants, light/dark states, loading/empty/error/offline states, token references, content copy, interaction timing, accessibility semantics, analytics events, and API assumptions.

## QA Checklist

### Visual

- Correct theme, typography, tokens, spacing, icon family, and component variants.
- No overlap, clipping, horizontal scrolling, or text truncation of essential content.
- Screenshots match at 320, 360, 390, 428, 600, and 840+ dp widths.
- Dark mode and high text scale remain coherent.

### Behavior

- Loading, retry, empty, offline, session expiry, duplicate tap, and error states work.
- Back navigation preserves or confirms progress.
- Timers, submit confirmation, auto-submit, and sync status match the product rules.
- State survives app backgrounding and restoration where required.

### Accessibility

- TalkBack and VoiceOver labels, roles, values, and focus order are correct.
- Contrast and touch targets pass automated and manual checks.
- Color is not the only state signal.
- 200% text scale and reduced-motion mode pass without loss of task completion.

### Performance

- First meaningful frame and navigation meet the mobile NFR targets.
- No unnecessary network request blocks cached content.
- Scrolling and question transitions remain responsive on 2 GB RAM devices.

## Definition of Done

A feature is design-complete when the component variants are in the shared library, all states are specified, accessibility annotations are present, responsive behavior is demonstrated, copy is localization-ready, and a Flutter implementation has passed visual, interaction, and accessibility review.

## Defect Severity

| Severity | Example                                                   | Release action                   |
| -------- | --------------------------------------------------------- | -------------------------------- |
| Blocker  | Cannot submit exam; inaccessible primary action           | Must fix                         |
| Critical | Incorrect score state, data loss, severe overlap          | Must fix                         |
| Major    | Broken dark mode, missing offline state, unreadable chart | Fix before release unless waived |
| Minor    | Token drift, low-impact spacing mismatch                  | Track and fix in next iteration  |
