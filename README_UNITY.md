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
- Ludo, chess and Name & Family are represented in the home UI; their complete Unity game logic is not implemented yet.

## Open/build
1. Open this folder with Unity 2022.3 LTS and Android Build Support (SDK/NDK + OpenJDK).
2. Open the menu **Shabneshin > Build Android APK**. The editor script creates a bootstrap scene and builds `Build/Shabneshin.apk`.
3. Configure signing credentials in Unity before a Play Store / Cafe Bazaar release.

This repository contains source, not a prebuilt APK. A licensed Unity Editor installation is required to produce and test the Android build.
