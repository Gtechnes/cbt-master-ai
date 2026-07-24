# 11 - Wireframes

Wireframes describe hierarchy and behavior before visual polish. Each frame must show loading, empty, error, offline, and text-scaled variants.

## Home

Top app bar with greeting and offline indicator; one primary `Continue practice` action; compact progress summary; subject cards with accuracy; recommendation section; recent attempts. Keep the first viewport task-oriented.

## Practice Catalog

Title and search/filter row; exam selector; subject list; topic drill-down; download affordance with size; `Quick practice` action. Use a list on phones and a two-column list/detail layout on tablets.

## Question Screen

Top bar: back/resume affordance, attempt title, timer. Main body: question number, question text, four options, flag action. Bottom: previous, question navigator, next. Submit is visually separated in the navigator or top action menu.

## Results

Score and accuracy summary; duration; correct/total; subject/topic breakdown; two primary actions: `Review answers` and `Practice weak areas`. Charts have equivalent text summaries.

## Analytics

Period selector; score trend; subject accuracy; weak topics list; streak. Start with data explanation and avoid dashboards that require interpreting color alone.

## Downloads

Storage summary; active downloads; available packs; version/checksum; delete pack action. Show last verified date and offline availability.

## Profile and Settings

Identity, target exam, theme control, notification time, privacy/export/delete, and sign out. Group settings by task and preserve system theme option.

## Admin Wireframes

Next.js admin uses dense but readable tables: question workflow queue, review drawer, import progress, user search, audit history, and health status. Admin screens are not mobile replicas; they prioritize scanning, filters, keyboard navigation, and explicit destructive actions.
