# Setup — get this on your GitHub in 30 minutes

This is a Flutter project skeleton. Flutter needs to generate the platform folders (android/, ios/, web/, etc.) on your machine because those contain machine-specific config.

## 1. Get your free Gemini API key (5 minutes)

1. Open [aistudio.google.com/apikey](https://aistudio.google.com/apikey) in your browser
2. Sign in with any Google account (Gmail works)
3. Click **"Get API key"** → **"Create API key in new project"**
4. **Copy the key** — it starts with `AIzaSy...`
5. Paste it somewhere safe temporarily (a notes file)

**No credit card. No $5 minimum. No region restrictions.** The free tier gives you:
- 10 requests/min on Gemini 2.5 Flash, 250 requests/day
- 15 requests/min on Gemini 2.5 Flash-Lite, 1,000 requests/day

More than enough for testing your portfolio demo.

## 2. Generate platform folders + run

```bash
cd lumen_chat

# Generate Android/iOS/web/macOS/Windows/Linux folders
flutter create --platforms=android,ios,web,macos,windows,linux .

# Fetch dependencies
flutter pub get

# Run on your device of choice
flutter run -d chrome      # Web
flutter run -d macos       # macOS desktop
flutter run                # Whatever device is connected
```

The first build takes 3-7 minutes (downloading Gradle/CocoaPods/etc). Be patient — subsequent runs take ~20 seconds.

## 3. Add your API key in the app

1. Open the running app
2. Tap **Settings** (gear icon top-right)
3. Paste your key in the field
4. Optionally change the model (Flash is the default and fast)
5. Tap **SAVE**
6. Go back → start chatting

## 4. Push to GitHub

```bash
# 1. Create a new repo on github.com — name it lumen-chat
#    Don't initialize with README/LICENSE/.gitignore (we have those).

# 2. Initialize, commit, and push
git init
git branch -M main
git add .
git commit -m "Initial commit: Lumen — Flutter Gemini chat client"
git remote add origin https://github.com/amirhameed/lumen-chat.git
git push -u origin main
```

## 5. Enable GitHub Pages (for the web demo)

1. Repo on github.com → **Settings** → **Pages**
2. **Source**: GitHub Actions
3. Push to `main` — the workflow in `.github/workflows/deploy-web.yml` will build and deploy automatically.
4. Site appears at `https://amirhameed.github.io/lumen-chat/` after ~2 minutes.

⚠️ **Update the workflow first** — open `.github/workflows/deploy-web.yml` and confirm `--base-href "/lumen-chat/"` matches your repo name.

## 6. Update the README with your username

Search `README.md` and `SETUP.md` for `amirhameed` and replace with your actual GitHub username if different.

## 7. Record the demo video (optional but recommended)

1. Run the app: `flutter run -d macos` (or any non-web target)
2. Open Settings → paste your API key
3. Have a conversation that demonstrates:
   - Streaming (ask "explain the Flutter widget tree")
   - Code block rendering (ask "write me a Riverpod provider for paginated lists")
   - The stop button mid-stream
   - Model switching in settings
4. Screen-record with QuickTime (Cmd+Shift+5 on macOS) or OBS
5. Trim to ~60 seconds, upload to YouTube unlisted
6. Add the video URL near the top of the README

## 8. Take screenshots

While running the app:
- Empty state → save to `docs/screenshots/empty.png`
- Mid-stream conversation → save to `docs/screenshots/streaming.png`
- Settings page → save to `docs/screenshots/settings.png`

Commit and push — the README will show them automatically.

## 9. Add to your CV

Once the repo is live and looks good, add one line under Triaxo (or as its own section):

> **Lumen — Open-source Flutter + Google Gemini chat client** — Real-time SSE streaming, Clean Architecture, Riverpod. github.com/amirhameed/lumen-chat

This is now a *named, public, verifiable* AI project on your CV.

---

## Troubleshooting

**"Phone not detected by `flutter devices`"**
- Enable USB debugging in Developer Options on the phone
- Use the original USB cable (charge-only cables don't work)
- `adb kill-server && adb start-server`, then replug

**"Gradle build fails on first run"**
- Run `flutter doctor` and fix any flagged issues
- Run `flutter doctor --android-licenses` and accept all

**"API returns 400 / 401 / 403"**
- Verify your key by visiting [ai.google.dev](https://ai.google.dev) → API key dashboard
- Make sure you copied the *full* key (it's quite long)
- Regenerate if unsure

**"API returns 429"**
- You hit the free-tier rate limit (10 RPM on Flash). Wait 60 seconds.
- Or switch to Flash-Lite in Settings (15 RPM, 1000/day)

**"Model not found"**
- Google rotates model names. Update `lib/core/config/app_constants.dart` to use the current name from [ai.google.dev/gemini-api/docs/models](https://ai.google.dev/gemini-api/docs/models)
