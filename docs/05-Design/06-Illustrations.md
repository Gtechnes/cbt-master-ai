# 06 - Illustrations

## Illustration Language

Illustrations are sparse, editorial, and instructional: confident linework, simple geometric forms, warm paper surfaces, and the approved green/amber/ink palette. They should clarify an empty, offline, download, or completion state rather than decorate a screen.

## Asset Rules

- Prefer compressed SVG or small WebP/PNG assets with a meaningful accessible description.
- Keep illustrations under 100 KB when possible; never block the first practice flow on a remote image.
- Provide light and dark variants, plus a text-only fallback.
- Keep important meaning outside the image; illustrations are supplementary.
- Do not use stock student imagery in core learning states, oversized hero art, gradients, bokeh, or decorative blobs.

## Required States

| State             | Visual idea                           | Supporting copy                                           |
| ----------------- | ------------------------------------- | --------------------------------------------------------- |
| Empty history     | Open notebook with a single page      | `Complete a practice session to see your progress.`       |
| Offline           | Downloaded paper pack and signal mark | `You are offline. Downloaded practice remains available.` |
| Download          | Pack with downward arrow              | `Download on Wi-Fi to practice without data.`             |
| No search results | Magnifier over a blank page           | `No published questions match that search.`               |
| Completion        | Finished checklist, restrained accent | `Attempt submitted. Review your weak areas.`              |

Use `Semantics(label: ...)` and exclude decorative sub-elements from the accessibility tree.
