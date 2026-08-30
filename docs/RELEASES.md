# 📦 dooms. Release Distribution Guide

Pre-compiled Android release binaries (`.apk` and `.aab`) are distributed directly via **GitHub Releases** to maintain a lean repository size and facilitate instant testing.

---

## 📲 Direct APK Download

Download the latest production release build directly from the repository's **Releases** tab:

👉 **[Download Latest APK from GitHub Releases](https://github.com/VardhanChinthirala/dooms_app/releases/latest)**

### Available Binary Assets:
- `dooms-v1.0.0-arm64-release.apk` (Targeted 64-bit ARM Android build — ~14 MB)
- `dooms-v1.0.0-release.apk` (Universal multi-architecture Android build — ~29 MB)

---

## 🛠️ Installing the APK on Android

1. Download `dooms-v1.0.0-arm64-release.apk` directly onto your Android device or drag-and-drop into an Android emulator.
2. If prompted, enable **"Install from unknown sources"** for your browser / file manager.
3. Tap **Install** and open **dooms.**.
4. The app will launch immediately with full offline capability and local synthetic intelligence active out-of-the-box.

---

## 🏗️ Building the APK from Source

If you prefer to compile the release binary yourself:

```bash
# Clone the repository
git clone https://github.com/VardhanChinthirala/dooms_app.git
cd dooms_app

# Install Flutter dependencies
flutter pub get

# Build Release APK with environment variables
flutter build apk --release \
  --dart-define=GEMINI_API_KEY=your_gemini_api_key \
  --dart-define=SUPABASE_URL=your_supabase_url \
  --dart-define=SUPABASE_ANON_KEY=your_anon_key

# Output APK path:
# build/app/outputs/flutter-apk/app-release.apk
```
