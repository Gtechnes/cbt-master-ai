# 02 - Color System

## Color Roles

Color is semantic. Components consume roles, not raw hex values. Every light role has a dark counterpart and a tested contrast relationship.

| Role                | Light            | Dark             | Use                                   |
| ------------------- | ---------------- | ---------------- | ------------------------------------- |
| Primary             | `#176B4D`        | `#7CD7AA`        | Main action, active navigation, focus |
| On primary          | `#FFFFFF`        | `#063B27`        | Text/icon on primary                  |
| Primary container   | `#B8F1D0`        | `#0E4F36`        | Selected controls, calm emphasis      |
| Secondary           | `#A15C00`        | `#F7B96B`        | Progress, supporting action           |
| Secondary container | `#FFE0B2`        | `#6E3C00`        | Progress backgrounds                  |
| Tertiary            | `#315C87`        | `#A9C9F0`        | Information, links, charts            |
| Surface             | `#FFFBFE`        | `#121212`        | Main app surface                      |
| Surface container   | `#F2F0F3`        | `#211F21`        | Cards and grouped content             |
| Surface variant     | `#E4E1E5`        | `#48464A`        | Dividers, muted controls              |
| On surface          | `#1A1B1E`        | `#E6E1E5`        | Primary text                          |
| On surface variant  | `#45464A`        | `#C7C5CA`        | Secondary text                        |
| Error               | `#BA1A1A`        | `#FFB4AB`        | Errors and destructive states         |
| Error container     | `#FFDAD6`        | `#93000A`        | Error background                      |
| Success             | `#176B4D`        | `#7CD7AA`        | Correct answers and completion        |
| Scrim               | `#000000` at 32% | `#000000` at 60% | Modal overlays                        |

## Contrast

Normal text must meet 4.5:1, large text 3:1, and non-text UI boundaries 3:1 against adjacent colors. Do not use color alone to signal correct, incorrect, selected, flagged, or offline; pair color with icon, label, pattern, or shape.

## Dark Theme

Dark mode is a true semantic theme, not a color inversion. Use dark surfaces, preserve primary action contrast, reduce large bright areas, and avoid pure black except for system-level media. Test charts and question states independently in both themes.

## Flutter Mapping

Implement with `ColorScheme.fromSeed` only as a starting point; override every production role with the approved tokens. Use `ThemeData(colorScheme: ..., brightness: ...)`, `surfaceTintColor`, and Material 3 component themes. Never hard-code hex colors in feature widgets.
