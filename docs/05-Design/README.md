# CBT Master AI Design System

**Status:** Production design baseline
**Platform:** Flutter Material 3, Android 7+ and iOS 14+
**Primary audience:** Nigerian and West African students using budget devices and intermittent connectivity
**Accessibility target:** WCAG 2.2 AA, with native TalkBack and VoiceOver support

## Design Direction

CBT Master AI should feel focused, credible, calm under exam pressure, and unmistakably useful. The visual language combines a warm paper-like light surface, a deep ink tone for legibility, a trustworthy green primary action, and a restrained amber signal for progress and attention. It should resemble a dependable study instrument, not a gamified casino or a generic dashboard.

## Documents

| Document                                          | Purpose                                            |
| ------------------------------------------------- | -------------------------------------------------- |
| [01 Brand Guidelines](01-Brand-Guidelines.md)     | Voice, visual principles, and brand expression     |
| [02 Color System](02-Color-System.md)             | Light/dark palettes and contrast rules             |
| [03 Typography](03-Typography.md)                 | Type families, scale, and text behavior            |
| [04 Spacing System](04-Spacing-System.md)         | Grid, dimensions, and layout rhythm                |
| [05 Icons](05-Icons.md)                           | Icon source, sizing, and semantics                 |
| [06 Illustrations](06-Illustrations.md)           | Illustration language and asset rules              |
| [07 Components](07-Components.md)                 | Material 3 component specifications                |
| [08 Design Tokens](08-Design-Tokens.md)           | Shared token contract for Figma and Flutter        |
| [09 Navigation](09-Navigation.md)                 | Mobile information architecture and route behavior |
| [10 User Flows](10-User-Flows.md)                 | Core task flows and edge cases                     |
| [11 Wireframes](11-Wireframes.md)                 | Low-fidelity screen descriptions                   |
| [12 High Fidelity](12-High-Fidelity.md)           | Screen-level visual specifications                 |
| [13 Accessibility](13-Accessibility.md)           | WCAG 2.2 AA and Flutter accessibility rules        |
| [14 Micro Interactions](14-Micro-Interactions.md) | Feedback, states, and tactile details              |
| [15 Responsive](15-Responsive.md)                 | Phone, tablet, landscape, and text scaling         |
| [16 Animation](16-Animation.md)                   | Motion principles and timing                       |
| [17 Figma Structure](17-Figma-Structure.md)       | File, page, library, and naming organization       |
| [18 Design QA](18-Design-QA.md)                   | Handoff, review, and release checklist             |

## Core Principles

1. **Mobile-first:** design for the smallest supported phone, intermittent connectivity, and thumb-reachable actions before expanding to tablets.
2. **Exam confidence:** interactions should reduce uncertainty and help students act quickly.
3. **Readable first:** hierarchy and contrast take priority over decoration.
4. **Low-bandwidth respect:** cached content, compact visuals, and clear offline states are part of the experience.
5. **Authentic practice:** practice screens mirror the focus and sequencing of real CBT sessions.
6. **Transparent intelligence:** AI suggestions explain the reason and never pretend to know more than the data supports.
7. **Inclusive by default:** accessibility, localization, dark mode, and low-end performance are designed from the first frame.

## Source of Truth

Figma owns visual composition and component variants. Flutter owns runtime behavior, theming, semantics, and responsive implementation. Tokens in [08-Design-Tokens.md](08-Design-Tokens.md) are the contract between them.
