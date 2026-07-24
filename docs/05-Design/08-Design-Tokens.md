# 08 - Design Tokens

Tokens are the shared contract between Figma variables, Flutter `ThemeData`, and visual regression tests. Use semantic aliases in components; primitives are not consumed directly by feature screens.

## Token Groups

```text
color.primary
color.onPrimary
color.primaryContainer
color.surface
color.surfaceContainer
color.onSurface
color.onSurfaceVariant
color.error
color.success
space.0 ... space.16
radius.none, radius.small, radius.medium, radius.large
size.touch.minimum, size.control.button, size.control.field
type.body.large, type.body.medium, type.title.large, type.headline.medium
elevation.level0 ... elevation.level3
motion.duration.fast, motion.duration.standard, motion.duration.emphasis
```

## Canonical Values

| Token                      | Light value | Dark value |
| -------------------------- | ----------- | ---------- |
| `color.primary`            | `#176B4D`   | `#7CD7AA`  |
| `color.surface`            | `#FFFBFE`   | `#121212`  |
| `color.onSurface`          | `#1A1B1E`   | `#E6E1E5`  |
| `color.error`              | `#BA1A1A`   | `#FFB4AB`  |
| `space.4`                  | `16 dp`     | `16 dp`    |
| `radius.medium`            | `12 dp`     | `12 dp`    |
| `size.touch.minimum`       | `48 dp`     | `48 dp`    |
| `motion.duration.standard` | `250 ms`    | `250 ms`   |

## Flutter Contract

Expose tokens through `AppTheme.light()` and `AppTheme.dark()`. Use `ThemeExtension` for custom values such as score colors, chart palettes, offline surfaces, and CBT states. Tokens must support `MediaQuery.textScaler`, `Brightness`, localization, and reduced-motion settings.

## Naming and Versioning

Tokens use lowercase dot notation in documentation and camelCase in Dart. A token may be deprecated but not silently repurposed. Add a migration note when changing a color role, spacing value, typography metric, or component state.
