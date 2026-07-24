# 07 - Components

All components extend Flutter Material 3 themes and expose loading, disabled, error, focused, selected, offline, and dark states where relevant.

## Component Specifications

| Component           | Specification                                                                                           |
| ------------------- | ------------------------------------------------------------------------------------------------------- |
| App bar             | 64 dp, title `titleLarge`, one leading navigation action, no crowded action row                         |
| Bottom navigation   | 3-5 top-level destinations; icon plus label; selected indicator and semantic selected state             |
| Navigation rail     | Tablet/wide replacement for bottom navigation; same routes and labels                                   |
| Primary button      | Filled button, 48 dp, one primary action per screen, loading replaces label with progress semantics     |
| Secondary button    | Tonal or outlined button for alternatives; never visually equal to submit                               |
| Text field          | 56 dp, visible label, supporting/error text below, autofill and keyboard type configured                |
| Subject tile        | Surface container, subject name, progress indicator, explicit percentage label                          |
| Question option     | Full-width selectable surface, 48 dp minimum, radio/selected marker, keyboard and screen-reader state   |
| Question navigator  | Compact numbered grid with labels for answered, unanswered, flagged, and current; never color-only      |
| Timer               | Monospaced numeric value, text label, warning threshold, announced changes only at meaningful intervals |
| Progress bar        | Determinate only when total is known; pair with `Question 4 of 20`                                      |
| Result summary      | Score, accuracy, duration, and review action; use semantic labels, not only charts                      |
| Snackbar            | Short recovery/status feedback; persistent errors use inline state                                      |
| Dialog/bottom sheet | Confirm consequential actions; focus trapped and dismiss action explicit                                |
| Offline banner      | Persistent but compact `Offline` state with last sync time and retry action                             |
| Skeleton            | Shape-matched loading placeholder; never use moving shimmer for long periods on low-end devices         |

## CBT-Specific Rules

The question screen prioritizes question text, options, timer, progress, and navigation. Hide secondary analytics until submission. `Submit exam` is separated from ordinary next/previous actions and requires a confirmation step unless time has expired. Use a 5-second undo opportunity where the product requirement calls for it.

## Component States

Every interactive component documents: default, pressed, hovered (web/admin), focused, disabled, error, selected, loading, offline, and high-contrast behavior. Component variants are named with semantic properties such as `state=selected`, not visual names such as `green`.
