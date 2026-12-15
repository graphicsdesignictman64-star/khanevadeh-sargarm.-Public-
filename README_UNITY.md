# Shabneshin — Unity prototype

A separate Unity implementation branch for the offline Persian party-game app.

- Unity Editor: 2022.3 LTS
- Android package ID: `ir.shabneshin.game` (independent of Family Fun)
- Portrait Android UI, offline-first, no networking permissions or online services.
- Graphic-first UI: bold icon tiles, colorful game cards, large touch targets, compact Persian labels.

## Implemented prototype
- Tic-tac-toe: playable two-player local game.
- Word guessing: local Persian prompts and hints.
- Party challenge wheel: random offline prompts.
- Memory match: 16 shuffled cards, 8 pairs, mismatch reveal and local completion tracking.
- Name & Family: random Persian letter, five answer categories and automatic local scoring.
- Ludo: playable local four-player prototype with dice, turn rotation, start-on-six, captures, safe start squares and exact-finish rule; one pawn per player.
- Chess: local two-player 8×8 board with selectable pieces, basic pawn/rook/bishop/knight/queen/king movement, captures and automatic pawn promotion. Includes check detection, legal-move filtering to protect the moving side's king, checkmate/stalemate detection, castling, en passant and automatic queen promotion. Also detects threefold position repetition, the fifty-move draw rule and basic insufficient-material draws.

## Open/build
1. Open this folder with Unity 2022.3 LTS and Android Build Support (SDK/NDK + OpenJDK).
2. Choose **Shabneshin > Prepare Scene** to create/open the starter scene, then press Play to test.
3. Choose **Shabneshin > Build Android APK** to build `Build/Shabneshin.apk`.
4. Configure signing credentials in Unity before a Play Store / Cafe Bazaar release.

This repository contains source, not a prebuilt APK. A licensed Unity Editor installation is required to produce and test the Android build.

## Automated Android build

A GitHub Actions workflow is available at **Actions → Build Shabneshin Unity Android APK** (or it runs when Unity project files change on `shabneshin/unity-prototype`). Before running it, add a valid Unity license file as the repository Actions secret `UNITY_LICENSE`. The workflow uses Unity 2022.3.62f1 and the existing `ShabneshinAndroidBuild.Build` method, then uploads `Build/Shabneshin.apk` as the `shabneshin-unity-android-apk` artifact for 14 days.

The workflow has been configured in source control, but it has not yet been executed. An APK is not available until a successful run completes with a valid Unity license and Android build support.
