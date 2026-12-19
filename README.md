# CodePlanet — Grade 1–6 Coding & AI Adventure

A native **SwiftUI** iOS coding & AI learning app for elementary school students (Grades 1–6, aligned with CSTA K–5 & AI literacy standards). Zero third-party dependencies, supports iPhone & iPad (`iOS 16.0+`), with automated **GitHub Actions + Apple Cloud Signing → TestFlight** deployment and full Apple privacy manifest.

- **Display Name**: `CodePlanet`
- **Bundle Identifier**: `com.cindy.CodePlanet`
- **Apple Team ID**: `G52H23284U`
- **Target Devices**: iPhone & iPad (`iOS 16.0+`)
- **Entry Point**: `CodePlanet.xcodeproj` (Scheme: `CodePlanet`)

## Highlights

- **Grades 1–6 Curriculum — 12 Units, 36 Verified Coding Levels**:
  - **Grade 1 (Icon Trail Planet)**: Sequences, turns, jump over water, and first debugging challenge.
  - **Grade 2 (Loop Magic Planet)**: Repeat loops, pattern recognition, switches & laser gates, and loop-count debugging.
  - **Grade 3 (Logic Gate Planet)**: `If / Else` conditionals, wall/water/switch sensors, and quantum portals.
  - **Grade 4 (Function Forge Planet)**: Custom `F1` functions, code reuse, looping function calls, and single-point bug fixes.
  - **Grade 5 (Python Bridge Planet)**: **Blocks ↔ Live Code dual view enabled by default** (real-time syntax-highlighted **Python / Swift** with active-line stepping), `while not bit.at_goal()`, and nested loops.
  - **Grade 6 (AI Future Planet)**: Autonomous obstacle-avoidance logic, multi-sensor coordination, prompt decomposition, interactive **AI Classifier Lab**, and Galaxy Graduation Boss.
- **Executable Block Engine & Step Debugger**:
  - Supports `Main` + `Func F1`, nested loops, nested `If / Else`, 5 sensors, infinite-loop protection (120-action / recursion guard), 1× / 2× animation speed, and single-step debugging with live block + code highlighting.
- **Creative Coding Studio**:
  - 6×6 interactive map painter, 4 starter templates, all 10 block types unlocked, one-tap Python / Swift code copy, and local saving for up to 12 creations.
- **Coding Arena**:
  - **Daily Challenge**, **AI Classifier Lab** (3 interactive datasets with live 2D centroid decision boundary), **Debug Camp** (6 bug-fixing missions that restore hearts), and **60-Second CS Concept Sprint**.
- **Robot Buddy "Bit"**:
  - Custom SwiftUI vector mascot with 5 evolution stages, energy battery feeding, and 6 wearable accessories.
- **Profile & Compliance**:
  - 7-day coding activity chart, Grade 1–6 mastery breakdown, 12 achievement badges, synthesized `AVAudioEngine` sound effects, haptics, `PrivacyInfo.xcprivacy`, and `ITSAppUsesNonExemptEncryption = false`.

## Interactive Web Preview

Open [`WebPreview/index.html`](WebPreview/index.html) in a browser to play the interactive preview of all 36 levels, Creative Studio, AI Classifier Lab, Debug Camp, and Robot Buddy.

## Automated TestFlight Deployment (GitHub Actions)

This repository includes [`.github/workflows/testflight.yml`](.github/workflows/testflight.yml), [`ExportOptions.plist`](ExportOptions.plist), and [`scripts/asc_helper.py`](scripts/asc_helper.py) using **GitHub Actions (`macos-15`) + Apple Cloud Signing**. Pushing to `main` automatically archives a Release build, increments the TestFlight build number, signs via App Store Connect API, and uploads to TestFlight.

## Running Locally in Xcode

1. Clone the repository and open `CodePlanet.xcodeproj` in Xcode 15+.
2. Select an iPhone or iPad simulator/device and press Run.
