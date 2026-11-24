# Design System

## Status

Phase one is implemented on `codex/premium-ui-ux-redesign`: centralized light/dark semantic tokens, a Material 3 theme, shared card and button styling, responsive ScreenUtil setup, a persisted system/light/dark theme choice, a five-section bottom navigation bar, a worship dashboard, and a searchable services center with locally saved favorites. This is not a claim that every legacy screen has been migrated. Quran page typography and rendering remain isolated from general UI typography.

## Proposed semantic palette

| Token | Light | Dark | Use |
|---|---|---|---|
| `primary` | `#047857` | `#34D399` | Main actions and selected navigation |
| `primaryContainer` | `#EAF4EE` | `#1C3026` | Soft cards and selected surfaces |
| `deepEmerald` | `#064E3B` | `#1C3026` | Emphasis and elevated surfaces |
| `accent` | `#C9A45C` | `#D4B574` | Limited highlights |
| `background` | `#F7F9F7` | `#0C1511` | Screen background |
| `surface` | `#FFFFFF` | `#14221B` | Cards and sheets |
| `primaryText` | `#17251E` | `#F2F6F3` | Main text |
| `secondaryText` | `#68786F` | `#A6B7AC` | Supporting text |
| `border` | `#E2E9E4` | `#2B4034` | Outlines and dividers |

These are implemented from the product prompt. Quran text remains styled by its existing Quran-specific theme and verified script assets.

## Component rules

- Put semantic colors and typography in the application theme; avoid screen-specific literal colors.
- Use Material 3 color schemes, with light and dark schemes derived from the same semantic token names.
- Use a consistent 4/8-point spacing scale, rounded surfaces, restrained shadows, and a single icon family.
- Use the device's Arabic-capable UI fallback for Arabic labels; keep Quran script fonts isolated to Quran text.
- Preserve RTL mirroring, text scaling, focus/keyboard behavior, and accessible target sizes.
- Use the same loading, empty, error, button, dialog, and bottom-sheet styles across features.
- Keep religious text high contrast, selectable, and visually distinct from translation and commentary.

## Implemented building blocks

- `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `AppShadows`, `AppIconSize`, `AppMotion`, and `AppSemanticColors` live in `lib/src/core/design/app_design_system.dart`.
- Shared Material 3 component defaults are in `lib/src/core/util/theme.dart`.
- Theme preference is persisted by `ThemeBloc`; old saved light/dark values are still read.
- `SiratCard` and `CustomElevatedButton` consume the shared tokens and theme.
- Main navigation follows Home, Quran, My Worship, Services, Settings; search and bookmarks are available from Services.
- Service favorites are stored locally using a versioned preferences key.

## Migration order

1. Define theme extensions/tokens and derive Material 3 light/dark schemes. **Done.**
2. Migrate primary navigation, common cards, buttons, and global inputs/dialogs. **Primary paths done; legacy screens remain.**
3. Migrate feature screens in small batches while keeping Quran typography separate. **In progress.**
4. Verify Arabic RTL, English LTR, dark/light themes, and large font sizes with emulator/device screenshots. **Pending device visual QA.**

Do not mark the design system complete until visual QA covers the major screens and device sizes.
