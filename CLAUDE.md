# Tut Care: rules for building screens

Flutter app. Full conventions are in `docs/architecture.md`; this file is the
short, binding version plus the list of design tokens. Read it at the start of
every session.

## Standing rule: screenshots are built with the EXISTING design system

When a screen is built from a screenshot:

- Take the **layout, content and order of elements** from the screenshot.
- Take **colours, font, radii, spacing and sizes from the tokens below**. Never
  estimate them from the image.
- **Reuse the shared widgets** in `lib/core/widgets` (buttons, app bar, cards,
  inputs, list rows, banner, chip, dialog...). Do not create a new one if a
  similar one exists.
- **No hardcoded colours, font sizes, radii, spacing or sizes inside a screen
  file.** Not even "just this once". No `Color(0x...)`, no `fontSize: 12`, no
  `Radius.circular(14)`, no `SizedBox(height: 10)`.
- Keep the same folder structure, naming, routing, state management and EN/AR
  localization as the existing screens (see "Where things go").
- Support EN/AR (true RTL) and light/dark. Theme follows the system.
- **Do not change** the core theme, shared widgets or finished screens without
  asking first.
- If the screenshot differs from the tokens, **use the closest token and say
  so**. If nothing fits, **stop and ask** before adding a new one.
- After each screen report: tokens used, widgets reused, anything that did not
  match.
- Copy: only the text shown in the design. Do not invent text or sample data
  that is not in the design. If something is unclear, ask.
- Only EN and AR copy (`assets/translations/en.json`, `ar.json`). Do not
  invent ES / DE / IT / FR.

## Design tokens (import `core/theme/theme.dart`)

Access in a widget: `context.tcColors`, `context.tcText`, `context.tcScale`,
`context.isRtl` (`lib/core/theme/tc_theme_context.dart`).

### Colours: `lib/core/theme/tc_colors.dart` (`TcColors.light` / `TcColors.dark`)

Always use the semantic name, never the hex. Light / dark values for reference:

| Group | Tokens |
|---|---|
| Backgrounds | `bgCanvas` (screen: #FFFFFF / #162A3B), `bgSurface` (#F6F8FA / #12232F), `bgSurfaceRaised` (cards: #FFFFFF / #1D3448), `bgSurfaceSunken`, `bgBrand` (#083B66 / #7DD3F5), `bgBrandPressed`, `bgBrandSubtle` (#EEF6FB / #1C3D54), `bgAccent` (#60CAED / #58C3EB), `bgDanger`, `bgDangerSubtle` (#FDE8E8 / #3D1F27), `bgSuccessSubtle`, `bgWarningSubtle`, `bgDisabled`, `bgOverlay`, `bgChoice`, `bgChoiceTile` |
| Borders | `borderDefault` (#7F8F9C / #6B8AA2), `borderSubtle` (#DCE3E8 / #284259), `borderStrong` (#083B66 / #58C3EB), `borderFocus`, `borderDanger`, `borderChoice` |
| Text | `textPrimary` (#002B41 / #EAF4FA), `textSecondary` (#4F5D69 / #A9BDCC), `textBrand` (#083B66 / #58C3EB), `textOnBrand` (#FFFFFF / #0E1F2C), `textDanger`, `textOnDanger`, `textSuccess`, `textWarning`, `textDisabled`, `textOnChoice`, `textOnChoiceMuted`, `textChoiceAccent` |
| Role (assistant) | `roleAssistantBg`, `roleAssistantBgPressed`, `roleAssistantBorder`, `roleAssistantSubtle`, `roleAssistantText` |
| Shadow base | `shadow` (#001C2B) |

`lib/core/constans/app_colors.dart` and `lib/core/app_theme.dart` are old and
unused. Do not use them.

### Font and text styles: `lib/core/theme/tc_typography.dart`

Font family: `TcFonts.english` = **Inter**, `TcFonts.arabic` = **Cairo**
(`assets/fonts/cairo/`). The right set is picked from the locale; just use
`context.tcText.<style>.copyWith(color: ...)`. Sizes are not pre-scaled (no
`.sp`); text scaling is applied once through `MediaQuery.textScaler`.

| Style | EN (Inter) | AR (Cairo) |
|---|---|---|
| `display` | 32/40 Bold, -0.5 | 32/46 Bold |
| `titleLarge` | 24/32 Bold, -0.2 | 24/37 Bold |
| `titleMedium` | 20/28 SemiBold | 20/32 SemiBold |
| `bodyLarge` | 18/28 Regular | 18/32 Regular |
| `bodyMedium` | 16/24 Regular | 16/28 Regular |
| `labelLarge` (buttons, row titles) | 18/24 SemiBold | 18/28 SemiBold |
| `labelMedium` | 16/22 SemiBold | 16/25 SemiBold |
| `caption` | 14/20 Medium | 14/23 SemiBold |

Only `.copyWith(color: ...)` (and weight when the design clearly asks for it).
Do not set `fontSize` or `height` in a screen.

### Spacing, radii, sizes, borders: `lib/core/theme/tc_dimensions.dart`

- **Spacing (`TcSpacing`)**: `s4`, `s8`, `s12`, `s16`, `s20`, `s24`, `s32`, `s40`.
  `screenMargin` = `s24` (every screen's side margin), `cardPadding` = `s16`,
  `screenPadding` = `EdgeInsetsDirectional.symmetric(horizontal: 24)`.
- **Radii (`TcRadius`)**: `sm` 10, `md` 14 (fields, icon tiles, banners), `lg` 20
  (cards), `xl` 28, `full` 999 (buttons, chips, pills). Also `smAll`, `mdAll`,
  `lgAll`, `xlAll`, `fullAll`.
- **Sizes (`TcSizes`)**: `touchMin` 48 (every tappable), `touchPrimary` 56 (main
  buttons, fields), `listRowMin` 64, `icon` 24, `iconInTile` 28, `iconTile` 56,
  `listLeading` 40, `fieldVoiceButton` 44, `contentMaxWidth` 600 (tablets).
- **Borders (`TcBorders`)**: `regular` 1.5 (fields, cards), `medium` 2
  (secondary button, radio), `strong` 2.5, `focus` 3 (selected card, focus ring).
- **Scale**: multiply every control size and gap by `context.tcScale` (the
  user's text and button size). Use `minHeight`, not fixed heights.

### Shadows: `lib/core/theme/tc_shadows.dart`

`TcShadows.elevation1(c.shadow)` (cards: #001C2B @8%, (0,2), blur 8),
`elevation2` (sheets: @14%, (0,-4), blur 20), `bottomNav`.

### Heights

Button: min 56 (`TcSizes.touchPrimary`), pill, padding 24, in-card links 48
(`TcButton.minHeight`). Text field: min 56, radius `md`, padding start 16 / end
8 (`TcTextField`). List row: min 64. App bar: min 64, 48x48 back button.

### Icons: `lib/core/constans/app_icons.dart` + `TcIcon`

24px, 2px stroke, single-colour SVGs in `assets/icons/`, tinted by `TcIcon`
(`TcIcon(AppIcons.x, size:, color:, matchTextDirection: true)` for directional
icons). Default size `TcSizes.icon`; in tiles `TcSizes.iconInTile`. A new icon
goes into `assets/icons/` and `AppIcons` (same style as the others).

## Shared widgets: `lib/core/widgets/widgets.dart`

`TcAppBar`, `TcButton` (primary / secondary / tertiary / danger, `loading`),
`TcBanner`, `TcBottomNav`, `TcContentWidth` (tablet max width, wrap scroll
content in it), `TcDialog` / `showTcDialog`, `TcIcon`, `TcListRow`,
`TcSelectableCard` (role / language / theme / voice choices, 3px strong border
when selected), `TcSizeControl`, `TcSwitch`, `TcStickyActions` (pinned action
bar, padding 24/16/24/20, top hairline), `TcStatusChip`, `TcStatusMessage`,
`TcSystemUiRegion` (wrap every screen), `TcTextField`, `TcSliderShapes`.

## Where things go

- Screen: `lib/presention/<feature>/<screen>/views/<name>_view.dart`; state in
  `views_model/<name>_cubit.dart`, `_intent.dart`, `_state.dart` (Cubit + Intent,
  `cubit.doIntent(intent: ...)`, `@injectable`).
- A screen's shell: `TcSystemUiRegion` > `Scaffold(bgCanvas)` > `SafeArea` >
  `TcAppBar` + scrollable content in `TcContentWidth` with side padding
  `TcSpacing.s24 * scale`; pinned actions in `TcStickyActions`.
- Routes: constant in `lib/core/router/route_names.dart`, case in
  `app_routes.dart`.
- DI: `lib/core/di/di.config.dart` is generated by build_runner; entries have
  been added by hand when build_runner was not run, in the same style.
- Copy: `assets/translations/en.json` + `ar.json`, constant in
  `lib/core/l10n/locale_keys.dart`. Arabic numbers use Arabic-Indic digits in
  the copy (`TcDigits`, `context.localDigits`).
- RTL: `EdgeInsetsDirectional`, `AlignmentDirectional`, start/end; never
  left/right.
- Accessibility: semantic labels, header on titles, 48px tap targets, state not
  by colour alone, text scaling to 200% without clipping (`lib/core/accessibility`).
- Tests: `test/presention/<feature>/` (widget + unit), helpers in
  `test/helpers/` (`pump_app.dart`, `fake_services.dart`); add the new route to
  `test/l10n/all_languages_layout_test.dart`.

## Known precedent (do not copy without asking)

A few finished screens keep colours that are not tokens in a small private file
(`lib/presention/to_pickup/views/pickup_colors.dart`). That was done with the
user's agreement for that screen only. For new screens, ask first.
