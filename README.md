# Quran Studio (native Flutter)

A fully native Flutter Android app for turning Qur'an recitations into
shareable videos for Reels, Shorts, TikTok and YouTube. It is a native
re-implementation of the web app at <https://app.quranstudio.bond/> and its
open-source project [`DashingMZA/quran-studio`](https://github.com/DashingMZA/quran-studio).

The app does **not** embed a WebView or a React bundle. The preview, editor,
playback and MP4 renderer are all implemented with Flutter and FFmpeg.

## Features

- All 114 surahs with ayah-range selection and a "surprise me" random passage.
- Uthmani (Amiri Quran) and IndoPak Nastaleeq scripts.
- 58 translations in 20 languages, including the Somali **Abdullah Hasan
  Yaqoub** (QuranEnc) translation, with normal, smooth karaoke and word-by-word
  subtitle highlighting.
- Smooth horizontal marquee highlight that glides with the reciter instead of
  switching abruptly between words.
- 19 reciters from the Quran.com QDC library, with real per-word timings.
- Custom audio URLs (word timings are distributed evenly across the track).
- Stream, Page and Single layouts; 9:16, 1:1 and 16:9 canvases.
- Theme presets, Quran style presets, translation styles, custom colours,
  fonts, sizes and vertical positions.
- MP3-player video card with Glass, Gold, Neon, Minimal, **Spotify**,
  **Apple Music**, **SoundCloud** and **YouTube Music** presets, an adjustable
  card height, centre/left/right alignment and editable **Ahluquran** branding.
- Optional Quran above the player, or the ayah inside the player with the
  translation inside or below it.
- Ornate surah-name header, bismillah calligraphy and ayah markers.
- Gradient, solid or gallery-image backgrounds with focus and overlay controls.
- Live preview with play/seek and smooth word highlighting.
- MP4 export (H.264 + AAC, 720p / 1080p / 2K / 4K, 15 / 20 / 24 / 30 / 60 fps)
  rendered on device with FFmpeg, saved to the Gallery in a **Quran Studio**
  album and shareable. Hardware encoding is used when available, with a
  software fallback.
- All UI and fonts are bundled; no external asset servers are required.

## Data and assets

- Qur'an text, translations and word timings: [Quran.com API](https://api.quran.com).
- Recitations: Quran.com QDC / QuranicAudio.com.
- Fonts: Amiri Quran (SIL OFL), Lato (SIL OFL), AlQuran IndoPak by QuranWBW,
  and the Surah Names calligraphy font.
- Bismillah vector artwork from the reference project.

Please review every video for accuracy before publishing. The Qur'an and its
translations are sacred content.

## Download

Prebuilt arm64 APKs are published on the
[Releases](https://github.com/caaqilyare/quranstudio/releases) page.
Every push to `main` also builds fresh APKs in GitHub Actions, and the
**Build Android APK** workflow uploads them as artifacts.

## Building

Requirements: Flutter 3.38+ (Dart 3.10+), Android SDK 24+, Java 17.

```bash
flutter pub get
flutter build apk --release --split-per-abi
```

The APKs are written to `build/app/outputs/flutter-apk/`. A debug build can be
produced with `flutter build apk --debug`.

The first Android build downloads the FFmpeg kit AAR (about 110 MB) from Maven,
so it can take several minutes on a slow connection.

## Project layout

| Path | Purpose |
| --- | --- |
| `lib/main.dart` | App bootstrap and dark theme |
| `lib/studio_screen.dart` | Editor screen, tabs, preview, export overlay |
| `lib/studio_controller.dart` | App state and data reloads |
| `lib/quran_repository.dart` | Quran.com verses, translations and timings |
| `lib/audio_engine.dart` | Range-limited playback with just_audio |
| `lib/video_exporter.dart` | Frame capture, FFmpeg encoding, gallery save |
| `lib/widgets/preview_canvas.dart` | Pixel-accurate video canvas |
| `lib/widgets/*_panel.dart` | Editor tabs |
| `assets/fonts`, `assets/svg` | Bundled fonts and bismillah artwork |

## Licence

This project is distributed under the **GNU General Public License v3.0**
(see `LICENSE`). It is based on the GPL-3.0 `quran-studio` project by Muhammad
Zaheer Ahmad (DashingMZA). The Android build uses the GPL build of FFmpeg Kit,
so the resulting APK must also be distributed under the GPL.
