# YT Studio (iOS / SwiftUI)

This is the iPhone (SwiftUI) version converted from your Android Studio project (`last-final-link-yt-studio-by-mraarif.zip`), complete with a **GitHub Actions workflow** to compile the **`.ipa` file without a Mac**.

## How to get your `.ipa` file (no Mac required)

1. Create a new repository on **GitHub** (public or private).
2. Upload/extract the contents of this zip to that repository (including the hidden `.github/workflows/build-ipa.yml` file).
3. Go to the **Actions** tab on GitHub -> click **Build iOS IPA** -> **Run workflow**.
4. Wait ~2–3 minutes for the `macos-latest` server to finish building.
5. Download **`YTStudio-iOS-IPA`** from the **Artifacts** section and extract `YTStudio-iOS.ipa`.

## Notes
- The generated `.ipa` is **unsigned**, so to install it on a physical iPhone you can sideload it with **AltStore**, **Sideloadly**, or **TrollStore**, or sign it with your Apple Developer account in Xcode.
- Minimum iOS version: **iOS 16.0**
