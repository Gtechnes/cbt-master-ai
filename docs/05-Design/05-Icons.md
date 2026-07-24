# 05 - Icons

## Source

Use Material Symbols Rounded through Flutter's Material icon set for common actions. Use a single icon family per platform surface. Custom icons require an SVG/Flutter asset, a 24 dp grid, filled and outlined states where needed, and an accessibility name.

## Sizes

|  Size | Use                                             |
| ----: | ----------------------------------------------- |
| 16 dp | Inline metadata only                            |
| 20 dp | Compact trailing action                         |
| 24 dp | Standard navigation/action icon                 |
| 28 dp | Prominent empty state or result                 |
| 40 dp | Illustration-like status, never a dense toolbar |

The icon's touch target is always at least 48 dp, even when the visual glyph is 20-24 dp.

## Semantic Mapping

| Meaning           | Icon guidance                         |
| ----------------- | ------------------------------------- |
| Practice          | `menu_book` or `edit_note`            |
| Analytics         | `insights`                            |
| Downloads/offline | `download` / `cloud_off`              |
| Correct           | `check_circle` plus text              |
| Incorrect         | `cancel` plus explanation             |
| Flagged           | `flag` with selected state            |
| AI recommendation | `auto_awesome` with explanatory label |
| Settings          | `settings`                            |
| Search            | `search`                              |

Do not use icons as the only label for unfamiliar actions. Every icon-only button needs a tooltip on wide layouts and a semantic label for TalkBack/VoiceOver. Do not use warning/error icons as decoration.
