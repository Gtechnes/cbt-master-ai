# 03 - Typography

## Type Families

Use **Atkinson Hyperlegible** for body and UI text where licensing and bundle size permit, with **Noto Sans** as the localization fallback. Use **Noto Sans Display** for large display headings. The type choice prioritizes readable letterforms on low-resolution Android screens and clear distinction between similar characters.

## Scale

| Token            | Size | Line height | Weight | Use                          |
| ---------------- | ---: | ----------: | -----: | ---------------------------- |
| `displayLarge`   |   36 |          44 |    700 | Rare score/result headline   |
| `headlineLarge`  |   32 |          40 |    700 | Screen title on wide layouts |
| `headlineMedium` |   28 |          36 |    700 | Primary mobile title         |
| `titleLarge`     |   22 |          28 |    700 | Section title                |
| `titleMedium`    |   16 |          24 |    600 | Card and control title       |
| `bodyLarge`      |   16 |          24 |    400 | Reading and question body    |
| `bodyMedium`     |   14 |          20 |    400 | Supporting content           |
| `labelLarge`     |   14 |          20 |    600 | Buttons and tabs             |
| `labelMedium`    |   12 |          16 |    600 | Metadata and compact labels  |
| `labelSmall`     |   11 |          16 |    600 | Only non-critical metadata   |

Never use text smaller than 14 sp for essential content. Allow system text scaling up to 200% without clipping or hiding required actions. Letter spacing is 0 unless a platform component requires a documented adjustment.

## Reading Rules

- Question text uses `bodyLarge`, maximum readable measure 65 characters where space permits.
- Use sentence case, short paragraphs, and explicit labels.
- Do not communicate hierarchy through weight alone; combine size, spacing, and placement.
- Numeric scores use tabular numerals where available.
- Support English first and future Yoruba, Hausa, Igbo, and RTL expansion through localized strings and flexible containers.

## Flutter Guidance

Define a `TextTheme` from the tokens and expose semantic text styles through the theme. Do not use `MediaQuery` to scale font size with viewport width. Use layout constraints, wrapping, and adaptive spacing instead.
