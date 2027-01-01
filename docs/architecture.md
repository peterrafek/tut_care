# Tut Care — architecture & UI conventions

Source of truth for the UI: Figma **"Tut Care v2 — System & Screens"** (v2.3).
Screens are built one at a time from that page; don't redesign them.

## Folder structure

```
lib/
  core/
    theme/          Design tokens from Figma "03 · Foundations"
      tc_colors.dart       TcColors — 39 semantic colours, light + dark
      tc_typography.dart   TcTextStyles — EN (Inter) / AR (Cairo) styles
      tc_dimensions.dart   TcSpacing · TcRadius · TcSizes · TcBorders
      tc_shadows.dart      Elevation/1, Elevation/2, bottom nav
      tc_theme.dart        TcTheme.light/dark(isArabic:) → ThemeData
      tc_theme_context.dart  context.tcColors / tcText / tcScale / isRtl
      theme.dart           barrel — import this
    widgets/        Components from Figma "04 · Components" (barrel: widgets.dart)
    accessibility/  AppPreferences(+Cubit): theme, text size, contrast, bold, motion
                    TcAccessibilityScope applies them app-wide (MaterialApp.builder)
    l10n/           LocaleKeys (translation keys), TcDigits (Arabic digits)
    router/  di/  cache/  ...   (existing)
  api/ data/ domain/            (existing clean-architecture layers)
  presention/<feature>/<screen>/
    views/          the screen widget + screen-only widgets
    views_model/    <name>_cubit.dart · <name>_intent.dart · <name>_state.dart
```

New features follow the existing `presention/auth/login` layout and the
Cubit + Intent pattern (`cubit.doIntent(intent: …)`).

## Rules for every screen

1. **No hardcoded colours, sizes or fonts.** Use `context.tcColors.*`,
   `context.tcText.*`, `TcSpacing`, `TcRadius`, `TcSizes`, `TcBorders`.
2. **Reuse `core/widgets`** before writing new UI. If a Figma component is
   missing, add it to `core/widgets` (not inside the screen) once it's needed.
3. **RTL-safe layout:** `EdgeInsetsDirectional`, `AlignmentDirectional`,
   `start/end` — never `left/right`. Directional icons (chevrons, back) use
   `TcIcon(..., matchTextDirection: true)`.
4. **Text scaling:** never use ScreenUtil `.sp/.w/.h` for new UI. Text is
   scaled once by `MediaQuery.textScaler`; multiply control sizes and gaps by
   `context.tcScale`. Use `minHeight` constraints, not fixed heights, so
   layouts grow up to 200% without clipping. Make screens scrollable.
5. **Copy:** every visible string goes in `assets/translations/en.json` and
   `ar.json` (copy taken from the EN and AR Figma frames) with a constant in
   `LocaleKeys`.
6. **Accessibility:** icon-only buttons need a semantic label; each card is
   one focusable element with a summary; screen titles are headers
   (`Semantics(header: true)`); state is never shown by colour alone; follow
   the "Dev & a11y notes" next to each Figma frame.
7. **Verify** each screen against all four Figma frames: EN-Light, EN-Dark,
   AR-Light, AR-Dark.

## Setup after pulling

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # injectable / retrofit
flutter analyze
```
