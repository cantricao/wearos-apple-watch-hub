# Shared Design Tokens

Both `PulseFlowTheme` (Wear OS) and `PulseTheme` (watchOS) share the exact same color palette calibrated for OLED watch displays.

## Color Palette

| Token | Hex | Purpose |
| --- | --- | --- |
| `Background` | `#000000` | True OLED black canvas to minimize battery draw and blend with watch bezels |
| `Surface` | `#14181F` | Navigation cards and elevated rows |
| `SurfaceVariant` | `#1F2631` | Secondary action buttons and inactive chips |
| `Steps` | `#2DD4BF` | Outer activity ring and primary accent (Teal 400) |
| `Calories` | `#FB923C` | Middle activity ring (Orange 400) |
| `Hydration` | `#38BDF8` | Inner activity ring and hydration gauge (Sky 400) |
| `HeartRate` | `#FB7185` | Live BPM badge, pulsing heart, and sparkline bars (Rose 400) |
| `Breath` | `#A78BFA` | Breathing orb and timer controls (Violet 400) |
| `OnSurface` | `#F8FAFC` | Primary high-contrast numerals and titles |
| `OnSurfaceMuted` | `#94A3B8` | Supporting units and subtitles |

## Watch Ergonomics Guidelines

- **True-black surfaces**: Keep root backgrounds `#000000` instead of dark gray so active pixels are minimized.
- **Tap targets**: Keep primary interactive buttons at least `44dp` / `44pt` tall/wide where space allows.
- **Glanceable typography**: Prioritize bold tabular/rounded numbers for steps, milliliters, countdown timers, and BPM.
- **Minimal text per screen**: Limit each watch view to a single primary task and one supporting metric or action row.
- **Subtle haptics**: Reserve stronger haptics for goal/start confirmations and lighter clicks for step decrements or rotary detents.
