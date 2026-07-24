# 12 - High-Fidelity Screen Specifications

## Home

Surface `color.surface`; 16 dp side inset; 24 dp section spacing. Use `headlineMedium` for the greeting, a single primary filled action, and subject cards with `titleMedium`, `bodyMedium`, and a labeled progress bar. Limit visible cards to the next useful actions; do not stack more than two promotional or recommendation blocks.

## Practice Session

Use a quiet surface with strong question text contrast. Timer is `titleLarge` with a semantic label and amber warning at 20% remaining; error is reserved for expired state. Options use 12 dp radius, 16 dp inset, 12 dp vertical gap, and a full selected border plus icon. Never reveal correct answer before submission.

## Results

Lead with the score as text plus a labeled circular/linear visualization. Green means correct only when paired with `Correct`; red means incorrect only when paired with `Review`. The result screen must remain useful in grayscale and at 200% text scale.

## Offline State

Use a persistent but compact banner below the app bar: `Offline - downloaded practice is available`. Include a retry icon button with label and last sync time. Do not cover the question text or timer.

## Dark Theme

Use dark surface containers with a clear elevation hierarchy, avoid saturated green on large surfaces, and preserve chart/answer semantics with icons and labels. Verify screenshots on a low-brightness Android device.

## High-Fidelity Handoff

Each screen spec includes route, viewport, theme, state, component IDs, token references, content strings, interaction notes, analytics events, and accessibility annotations. A screenshot without state annotations is not handoff-complete.
