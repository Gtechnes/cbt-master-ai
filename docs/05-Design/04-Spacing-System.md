# 04 - Spacing System

## Base Grid

Use a 4 dp base unit. Most layouts use multiples of 4; 2 dp is reserved for optical adjustments and 1 dp for dividers.

| Token     | Value | Use                          |
| --------- | ----: | ---------------------------- |
| `space0`  |     0 | Reset                        |
| `space1`  |     4 | Icon-to-label, micro gap     |
| `space2`  |     8 | Tight control padding        |
| `space3`  |    12 | Compact list gap             |
| `space4`  |    16 | Standard inset and field gap |
| `space5`  |    20 | Group separation             |
| `space6`  |    24 | Section padding              |
| `space8`  |    32 | Major section gap            |
| `space10` |    40 | Screen top/bottom rhythm     |
| `space12` |    48 | Large separation             |
| `space16` |    64 | Empty-state breathing room   |

## Layout Rules

- Minimum screen horizontal inset: 16 dp on phones, 24 dp on tablets.
- Minimum touch target: 48 x 48 dp; preferred target: 48-56 dp.
- Standard card inset: 16 dp; dense CBT grid inset: 12 dp.
- Inter-field gap: 16 dp; label-to-field gap: 8 dp.
- Use 1 dp dividers only where grouping cannot be communicated by spacing or surface tone.
- Keep the primary action inside the thumb-reachable bottom region on phones.

## Dimensions

| Element           |                     Phone |              Tablet/wide |
| ----------------- | ------------------------: | -----------------------: |
| Top app bar       |                     64 dp |                    64 dp |
| Bottom navigation | 80 dp including safe area | 80 dp or navigation rail |
| Button height     |                     48 dp |                    48 dp |
| Input height      |                     56 dp |                    56 dp |
| Dialog max width  |                    360 dp |                   480 dp |
| Reading column    |   Full width minus insets |           560-680 dp max |

Avoid fixed heights for content-bearing cards. Use minimum constraints and allow localized or scaled text to wrap.
