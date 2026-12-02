<a id="readme-top"></a>

<div align="center">

<img src="docs/readme/banner.svg" alt="Glass Morph Card Reveal — a glassmorphic Flutter card gallery" width="100%">

<br>

[![APK build](https://img.shields.io/github/actions/workflow/status/HammasT1/Glassmorph-Card-Reveal/build-apk.yml?style=for-the-badge&label=APK%20build&labelColor=06060B&color=52D1DC&logo=githubactions&logoColor=white)](https://github.com/HammasT1/Glassmorph-Card-Reveal/actions/workflows/build-apk.yml)
[![Latest release](https://img.shields.io/github/v/release/HammasT1/Glassmorph-Card-Reveal?style=for-the-badge&label=Release&labelColor=06060B&color=7C83FD&logo=android&logoColor=white)](https://github.com/HammasT1/Glassmorph-Card-Reveal/releases/latest)
![Flutter](https://img.shields.io/badge/Flutter-3.47-5BF4FF?style=for-the-badge&logo=flutter&logoColor=white&labelColor=06060B)
![Dart](https://img.shields.io/badge/Dart-3.9-FF7AC7?style=for-the-badge&logo=dart&logoColor=white&labelColor=06060B)
![State](https://img.shields.io/badge/State-Cubit-FFC857?style=for-the-badge&logo=bloc&logoColor=white&labelColor=06060B)

### A frosted-glass card gallery for Flutter

Swipe through cosmic cards that light up the whole screen in their colour, tilt them, flip them,<br>
and open each one in a full-screen reveal.

[**Download the APK**](https://github.com/HammasT1/Glassmorph-Card-Reveal/releases/latest) &nbsp;·&nbsp;
[Features](#-features) &nbsp;·&nbsp;
[Getting started](#-getting-started) &nbsp;·&nbsp;
[Releasing](#-building--releasing)

</div>

<img src="docs/readme/divider.svg" alt="" width="100%">

## ✦ Preview

<div align="center">

<img src="docs/readme/demo.gif" alt="Demo: closing the detail page, swiping between cards, and flipping a card" width="300">

<br><br>

<table>
  <tr>
    <td align="center"><img src="docs/readme/screen-home.jpg" alt="Gallery with the Aurora card in focus" width="200"><br><sub><b>Gallery</b></sub></td>
    <td align="center"><img src="docs/readme/screen-flip.jpg" alt="A card flipped to show its description and properties" width="200"><br><sub><b>Flipped card</b></sub></td>
    <td align="center"><img src="docs/readme/screen-detail.jpg" alt="Full-screen detail page for the Nebula card" width="200"><br><sub><b>Detail reveal</b></sub></td>
    <td align="center"><img src="docs/readme/screen-light.jpg" alt="The gallery in light theme" width="200"><br><sub><b>Light theme</b></sub></td>
  </tr>
</table>

</div>

## ✦ Features

<table>
  <tr>
    <td width="50%" valign="top">
      <h4>🌌 Ambient background</h4>
      Soft colour glows follow the card in focus and blend into the next card's colour mid-swipe, over a slowly twinkling starfield in dark mode.
    </td>
    <td width="50%" valign="top">
      <h4>💠 Glass cards with depth</h4>
      Text sits on a frosted-glass panel. The photo, panel and status chip shift by different amounts while you swipe or tilt, so the glass floats above the photo.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h4>☄️ Orbiting glow border</h4>
      Two comets of light circle the focused card's edge in its accent colour. The border is drawn on the card itself, so it tilts and flips with it.
    </td>
    <td valign="top">
      <h4>🪄 Hero reveal</h4>
      Tap a card and its photo flies into a full-screen header while the corners reshape; the title spells itself out letter by letter.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h4>🔄 Flip &amp; favourite</h4>
      Hold a card to flip it over for the full story and properties. Double-tap to favourite it with a particle burst.
    </td>
    <td valign="top">
      <h4>🌗 Dark &amp; light themes</h4>
      One tap switches themes; the glass, glows and text colours adapt to both.
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h4>🔤 Premium typography</h4>
      Syne for headings and Space Grotesk for body text, bundled with the app so they work offline with no flash of fallback font.
    </td>
    <td valign="top">
      <h4>📐 Fits every screen</h4>
      Layouts are checked on small phones, tablets, landscape and large system text: titles scale to fit and nothing overflows.
    </td>
  </tr>
</table>

### Gestures

| Gesture | On the card in focus | On a side card |
| --- | --- | --- |
| **Swipe** | Move to the next or previous card | — |
| **Tap** | Open the full-screen detail page | Scroll it to the centre |
| **Hold** | Flip the card over | — |
| **Tap** *(on a flipped card)* | Flip it back | — |
| **Double-tap** | Favourite with a particle burst | — |
| **Hover** *(desktop)* | Tilt the card in 3D | — |

<img src="docs/readme/divider.svg" alt="" width="100%">

## ✦ Design system

<img src="docs/readme/palette.svg" alt="Colour palette: Aurora #7C83FD, Nebula #FF7AC7, Cosmos #5BF4FF, Prism #FFC857, Tidal #52D1DC" width="100%">

Each card brings its own accent colour, and the background glows, glow border, subtitles and info panel all take it from the card in focus.

| Card | Accent | Hex | Used for |
| --- | :---: | --- | --- |
| Aurora · *Polar Lights* | ![#7C83FD](https://img.shields.io/badge/%20-%20-7C83FD?style=flat-square) | `#7C83FD` | Card accent and the Material theme seed |
| Nebula · *Stellar Bloom* | ![#FF7AC7](https://img.shields.io/badge/%20-%20-FF7AC7?style=flat-square) | `#FF7AC7` | Card accent |
| Cosmos · *Void Song* | ![#5BF4FF](https://img.shields.io/badge/%20-%20-5BF4FF?style=flat-square) | `#5BF4FF` | Card accent |
| Prism · *Light Sculpt* | ![#FFC857](https://img.shields.io/badge/%20-%20-FFC857?style=flat-square) | `#FFC857` | Card accent |
| Tidal · *Lunar Pull* | ![#52D1DC](https://img.shields.io/badge/%20-%20-52D1DC?style=flat-square) | `#52D1DC` | Card accent |
| Dark base | ![#000000](https://img.shields.io/badge/%20-%20-000000?style=flat-square) | `#000000` | Dark theme background |
| Light base | ![#F7F8FB](https://img.shields.io/badge/%20-%20-F7F8FB?style=flat-square) | `#F7F8FB` | Light theme background |

**Typography**

| Role | Typeface | Weights |
| --- | --- | --- |
| Headings, card titles, counters | [Syne](https://fonts.google.com/specimen/Syne) | 700, 800 |
| Everything else | [Space Grotesk](https://fonts.google.com/specimen/Space+Grotesk) | 400, 500, 600, 700 |

<img src="docs/readme/divider.svg" alt="" width="100%">

## ✦ Under the hood

- **Flutter 3.47 · Dart 3.9**, Material 3
- **State:** [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) (Cubit) over a repository interface
- **Motion:** [`flutter_animate`](https://pub.dev/packages/flutter_animate) for staggered entrances and the letter-by-letter title; `AnimationController`s for the flip, glow orbit and background drift
- **Rendering:** `CustomPainter` for the ambient background, starfield and orbiting border; `BackdropFilter` for frosted glass; `Matrix4` perspective transforms for tilt, coverflow and flip; `Hero` with a custom flight shuttle for the corner-morphing reveal
- **CI:** GitHub Actions builds a release APK and publishes it for every version tag

### Project structure

```text
lib/
├── main.dart                         # App, themes, BLoC provider
├── core/
│   └── theme/app_fonts.dart          # Bundled font families + licences
└── features/card_reveal/
    ├── domain/
    │   ├── entities/card_entity.dart   # GlassCardEntity
    │   └── repos/glass_card_repo.dart  # Repository contract
    ├── data/
    │   └── repos/glass_card_repo_impl.dart  # Card content
    └── presentation/
        ├── bloc/card_cubit.dart      # Loads cards
        ├── pages/
        │   ├── glass_card_page.dart  # Gallery: header, carousel, info panel
        │   └── card_detail_page.dart # Full-screen reveal
        └── widgets/
            ├── glass_morph_card.dart     # Card: tilt, flip, parallax, glow border
            ├── card_hero_image.dart      # Shared photo + hero flight
            ├── ambient_background.dart   # Colour-following glows + starfield
            └── stagger_text.dart         # Letter-by-letter text reveal
```

<img src="docs/readme/divider.svg" alt="" width="100%">

## ✦ Getting started

**You need:** Flutter **3.47** (stable) · Android SDK · JDK **17–21** (Gradle 8.14 doesn't run on newer JDKs)

<div align="center">
<img src="docs/readme/terminal.svg" alt="Terminal: git clone, cd Glassmorph-Card-Reveal, flutter pub get, flutter run" width="100%">
</div>

```bash
git clone https://github.com/HammasT1/Glassmorph-Card-Reveal.git
cd Glassmorph-Card-Reveal
flutter pub get
flutter run
```

> [!TIP]
> After changing fonts or other assets, stop the app and run it again. Hot reload doesn't pick up new assets.

> [!NOTE]
> Card photos load from Unsplash, so the device needs an internet connection.

## ✦ Building & releasing

**Locally**

```bash
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

**With GitHub Actions**: push a version tag and the [Build APK](.github/workflows/build-apk.yml) workflow builds the APK and publishes it as a GitHub Release:

<div align="center">
<img src="docs/readme/pipeline.svg" alt="Release pipeline: tag, push, GitHub Actions build, APK on GitHub Releases" width="100%">
</div>

```bash
git tag -a v1.1.0 -m "Glass Morph Card Reveal 1.1.0"
git push origin v1.1.0
```

- The version name comes from the tag (`v1.1.0` → `1.1.0`); the build number increases with every run.
- Tags with a dash (e.g. `v1.2.0-beta`) are published as pre-releases.
- You can also run the workflow by hand from the **Actions** tab; the APK is attached to the run as an artifact.

> [!IMPORTANT]
> Release builds are currently signed with a temporary debug key, so each new APK has a different signature. Uninstall the previous version before installing a newer one.

<img src="docs/readme/divider.svg" alt="" width="100%">

## ✦ Credits

- **Photography:** [Unsplash](https://unsplash.com), used under the [Unsplash License](https://unsplash.com/license)
- **Syne** by Bonjour Monde and **Space Grotesk** by Florian Karsten, both under the [SIL Open Font License 1.1](https://openfontlicense.org) (licence files in [`assets/fonts`](assets/fonts))
- Built with [Flutter](https://flutter.dev)

<br>

<div align="center">
<img src="docs/readme/footer.svg" alt="Thanks for stopping by" width="100%">

<sub>Made with Flutter by <a href="https://github.com/HammasT1">HammasT1</a> &nbsp;·&nbsp; <a href="#readme-top">Back to top ↑</a></sub>
</div>
