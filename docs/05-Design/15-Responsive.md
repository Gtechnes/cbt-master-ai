# 15 - Responsive Design

## Breakpoints

Flutter uses available width rather than device model names.

|      Width | Layout                                                            |
| ---------: | ----------------------------------------------------------------- |
|   < 360 dp | Compact phone: one column, reduced optional decoration            |
| 360-599 dp | Standard phone: bottom navigation, full content width             |
| 600-839 dp | Tablet/small landscape: navigation rail, split lists where useful |
|  >= 840 dp | Wide tablet: max-width reading column, persistent secondary panel |

## Responsive Rules

- Preserve a 16-24 dp content inset and never allow text to touch screen edges.
- Use `LayoutBuilder` and constrained columns, not device-specific hard-coded widths.
- On landscape practice, place the question navigator beside the content when it improves scanning; do not shrink the question below readable measure.
- Use a max content width of 680 dp for question reading and 960-1200 dp for dashboard grids.
- Keep primary actions visible above or within the bottom safe area.
- Support tablets without changing route semantics or state ownership.

## Orientation and Keyboard

Portrait is the default. Landscape is supported for exam simulation and analytics. When the keyboard appears, scroll the focused field into view and keep error text visible. Safe-area insets are applied to app bars, bottom navigation, sheets, and timer controls.

## Localization

Layouts must tolerate longer labels, translated strings, RTL direction, and locale-specific dates. Never size a button to the English string width alone.
