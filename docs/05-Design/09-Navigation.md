# 09 - Navigation

## Information Architecture

```mermaid
flowchart TD
    Splash --> Auth{Authenticated?}
    Auth -->|No| Onboarding[Onboarding / sign in]
    Auth -->|Yes| Home[Home]
    Home --> Practice[Practice]
    Home --> Analytics[Analytics]
    Home --> Downloads[Downloads]
    Home --> Profile[Profile]
    Practice --> Subject[Subject]
    Subject --> Topic[Topic]
    Topic --> Session[Practice session]
    Practice --> Mock[Mock exam]
    Session --> Results[Results]
    Results --> Review[Question review]
```

## Phone Navigation

Use a bottom navigation shell with `Home`, `Practice`, `Analytics`, and `Profile`; downloads are reachable from Practice and Profile rather than becoming a fifth primary destination. Preserve tab state when switching destinations. Use `go_router` deep links for results, question packs, and auth callbacks.

## Tablet and Wide Layout

Replace bottom navigation with a navigation rail when width is at least 600 dp. At least 840 dp, use a two-column layout for catalog/analytics and a persistent question navigator during practice. The route tree remains identical.

## Back Behavior

Back dismisses transient UI first, then returns to the previous route. During an active attempt, show a non-blocking save/resume confirmation rather than discarding progress. System back never submits or abandons an exam without confirmation.

## Offline Navigation

Downloaded packs and in-progress sessions remain reachable offline. Mark unavailable server-only destinations with an explicit offline state and preserve the intended route for retry when connectivity returns.
