# 17 - Figma Structure

## File Organization

```text
CBT Master AI Design System
├── 00 Cover and Changelog
├── 01 Foundations
│   ├── Brand
│   ├── Color modes
│   ├── Typography
│   ├── Spacing and layout
│   ├── Icons
│   └── Tokens
├── 02 Components
│   ├── Navigation
│   ├── Inputs and actions
│   ├── CBT components
│   ├── Feedback and overlays
│   └── Data display
├── 03 Mobile Flows
│   ├── Auth and onboarding
│   ├── Practice
│   ├── Results and analytics
│   ├── Offline
│   └── Settings
├── 04 Admin
├── 05 Prototypes
├── 06 Accessibility and QA
└── 99 Archive
```

## Naming

Components use `Component / Variant / State`, for example `Button / Filled / Loading`, `QuestionOption / SingleChoice / Selected`, and `Theme / Dark`. Frames use `Screen / Route / State / Viewport`, for example `PracticeSession / active / offline / phone-390`.

## Variables and Libraries

Use Figma Variables for primitives and semantic aliases with Light/Dark modes. Publish the component library only after component properties, states, focus rings, and accessibility notes are complete. Use component properties rather than duplicated detached frames.

## Prototype and Handoff

Prototype the first practice flow, mock exam, offline recovery, and account deletion. Attach token references and Flutter route names to high-fidelity frames. Include content strings, API states, analytics event names, and acceptance notes in the description, not only in a visual annotation layer.
