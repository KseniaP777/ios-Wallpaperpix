# Serene Moment

The fourth take on the calming chakra-wallpaper concept — designed around one
goal: **calm the person first, then help them pick a wallpaper.**

## The design

**Morning mist**: a very pale, cool lavender-blue wash, feather-light type,
barely-there "veil" cards, and lots of quiet space. The signature isn't a
screen — it's a **ritual**:

1. **Take a moment** — a slowly pulsing ring invites you to pause
2. **Name the feeling** — "How does your mind feel right now?" (7 states,
   each mapped to the chakra that soothes it)
3. **Three slow breaths** — a guided pause; the ring breathes with you
4. **Your colour today** — the matched chakra, its affirmation, and its
   wallpapers to save

For direct picking there's a **Browse** tab (all 42, chakra filter chips),
plus Breathe, Saved and Settings.

The wallpapers are the most minimal of the family — near-empty, meditative
scenes: **Wash · Ring · Sands · Petals · Lake · Dawn**.

## The Serene family

| App | Design | Signature |
| --- | --- | --- |
| Serene | dark ambient | glow & glass |
| Serene Air | light gallery | framed prints |
| Serene Flow | immersive full-bleed | Weather-style chakra pager |
| **Serene Moment** | morning mist | guided check-in ritual |

Feature parity: 42 wallpapers (21 free / 21 premium), box breathing,
Bright↔Calm palette toggle, favourites, StoreKit 2 subscriptions
(`com.ksenia.serenemoment.premium.*`, testable via `Configuration.storekit`).

## Build

Open `SereneMoment.xcodeproj`, ⌘R (iOS 17+). Bundle id
`com.ksenia.serenemoment` — installs side-by-side with the other three.
