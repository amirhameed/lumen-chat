<!-- =================================================================== -->
<!-- 📖 LUMEN — A Flutter chat client for Google Gemini                  -->
<!-- =================================================================== -->

<div align="center">

# Lumen

**A polished Flutter chat client for Google Gemini.**
Real-time SSE streaming · Riverpod state · Clean architecture · Free tier friendly.

[![Flutter](https://img.shields.io/badge/Flutter-3.19+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.3+-0175C2?logo=dart)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-22D3EE.svg)](LICENSE)
[![Powered by Gemini](https://img.shields.io/badge/Powered_by-Gemini_2.5-4285F4?logo=google)](https://ai.google.dev)

[Features](#-features) · [Architecture](#-architecture) · [Run locally](#-run-locally) · [Tech stack](#-tech-stack)

</div>

---

> Built by **[Amir Hameed](https://github.com/amirhameed)** — Senior Flutter Developer
> 5+ years shipping cross-platform apps · Currently working on AI-mobile integrations
> [Portfolio](https://amirhameed.github.io) · [LinkedIn](https://linkedin.com/in/amir-hameed)

---

## ✨ Why this project

Most "ChatGPT clone" repos hard-code their API key, ship monolithic widgets, and ignore the realities of streaming HTTP. **Lumen** is the version a senior Flutter engineer would actually want to clone and study:

- **Real SSE parsing** that survives partial network chunks (TCP doesn't honor event boundaries — buffer correctly or your stream breaks).
- **Clean architecture** with strict layering: domain knows nothing about HTTP; data knows nothing about Riverpod; presentation knows nothing about JSON.
- **Riverpod 2** with `Notifier` / `AsyncNotifier` — the post-`StateNotifier` modern pattern.
- **Secure key handling** — the API key lives in `flutter_secure_storage`, never in source or bundled assets.
- **Free tier friendly** — uses Google Gemini, which offers a generous free tier (no credit card required) suitable for portfolio demos and small projects.
- **Tasteful UI** — restrained dark theme, refined typography, no neon-purple-gradient cliché.

## 🎯 Features

- ⚡ **Real-time streaming** — assistant tokens appear character-by-character as they arrive, with a proper streaming indicator and stop button.
- 🧠 **Multi-model** — switch between Gemini 2.5 Flash, Flash-Lite, and Pro from the settings page.
- 📝 **System prompt** — set persistent custom instructions per-conversation style.
- 📐 **Full Markdown rendering** — headers, bold, inline code, fenced code blocks, links, blockquotes.
- 🔒 **Encrypted key storage** — `flutter_secure_storage` on mobile, EncryptedSharedPreferences on Android, Keychain on iOS, browser-encrypted on web.
- 🛑 **Cancellable streams** — hit stop mid-generation, the in-flight HTTP request is properly torn down.
- 🚦 **Typed error mapping** — 401/429/500 each map to clear user-facing messages, not raw stack traces.
- 📱 **Responsive** — looks right on a phone, tablet, and 32-inch desktop.

## 📺 60-second demo

[![Watch Lumen in action](docs/screenshots/streaming.jpg)](https://youtu.be/BduzQxAgLu4)

*Click the image above to watch Lumen streaming a Gemini response in real time.*

## 📺 60-second demo

<a href="https://youtu.be/BduzQxAgLu4">
  <img src="docs/screenshots/streaming.jpg" alt="Watch the demo" width="380" />
</a>

*Click to watch Lumen streaming a Gemini response in real time.*

## 🎬 Screenshots

| Empty state | Streaming response | Settings |
|---|---|---|
| ![Empty](docs/screenshots/empty.jpg) | ![Stream](docs/screenshots/streaming.jpg) | ![Settings](docs/screenshots/settings.jpg) |

## 🏗 Architecture

Strict three-layer clean architecture. **Dependencies point inward only.**

```
┌────────────────────────────────────────────────────────────┐
│                      Presentation                          │
│  (Flutter widgets, Riverpod providers, navigation)         │
│                                                            │
│       ChatPage  ───>  ChatController  ───>  UseCase        │
└────────────────────────────────────┬───────────────────────┘
                                     │  depends on
                                     ▼
┌────────────────────────────────────────────────────────────┐
│                         Domain                             │
│   (Pure Dart: entities, repository interfaces, use cases)  │
│                                                            │
│       Message    ChatRepository (abstract)                 │
│                  StreamMessageUseCase                      │
└────────────────────────────────────▲───────────────────────┘
                                     │  implements
┌────────────────────────────────────┴───────────────────────┐
│                          Data                              │
│       (HTTP, SSE parsing, JSON models, secure storage)     │
│                                                            │
│   ChatRepositoryImpl ──> GeminiApiDataSource (SSE)         │
│                          buildRequestBody (JSON)           │
└────────────────────────────────────────────────────────────┘
```

The **domain** layer has zero Flutter or HTTP imports. You could lift it into a server-side Dart project unchanged, or swap the data source from Gemini to OpenAI/Claude/Ollama without touching anything else — exactly what was done to migrate this project.

### Folder layout

```
lib/
├── main.dart
├── core/
│   ├── config/app_constants.dart      ← API base URL, models, storage keys
│   ├── errors/exceptions.dart         ← Typed exceptions
│   └── theme/app_theme.dart           ← Color tokens, typography
└── features/
    ├── chat/
    │   ├── domain/                    ← Message, ChatRepository, UseCase
    │   ├── data/                      ← Gemini datasource, JSON model, repo impl
    │   └── presentation/              ← Page, Providers, Widgets
    └── settings/
        ├── data/                      ← SettingsRepository (secure storage)
        └── presentation/              ← Settings page, providers
```

### How streaming works

Gemini's `:streamGenerateContent` endpoint returns [Server-Sent Events](https://ai.google.dev/gemini-api/docs/text-generation#stream) when called with `?alt=sse`. Each event has the shape:

```
data: {"candidates":[{"content":{"parts":[{"text":"Hello"}],"role":"model"}}]}
```

The data source ([`gemini_api_datasource.dart`](lib/features/chat/data/datasources/gemini_api_datasource.dart)) does the following:

1. Sends a POST to `/v1beta/models/{model}:streamGenerateContent?alt=sse` with the API key in the `x-goog-api-key` header.
2. Decodes the response stream as UTF-8 → line-splits it.
3. Buffers `data:` lines until a blank line marks event end.
4. Parses the JSON payload, extracts text from `candidates[0].content.parts`.
5. Emits typed `MessageChunk` deltas.
6. Maps API errors (400, 401/403, 429, 5xx) to user-readable messages.

The presentation layer never sees a single byte of JSON.

## 🚀 Run locally

### Prerequisites

- Flutter 3.19+ ([install](https://docs.flutter.dev/get-started/install))
- A Gemini API key from [aistudio.google.com/apikey](https://aistudio.google.com/apikey) — **free, no credit card required**

### Steps

```bash
git clone https://github.com/amirhameed/lumen-chat.git
cd lumen-chat

# Generate platform folders (one time)
flutter create --platforms=android,ios,web,macos,windows,linux .

# Fetch dependencies and run
flutter pub get
flutter run                    # Pick your target: macOS, Windows, Linux, Android, iOS
```

On first launch, tap **Settings** → paste your API key → save. You're chatting.

### Run tests

```bash
flutter test
```

### Build for web

```bash
flutter build web --release
```

The web build is auto-deployed to GitHub Pages on push to `main` via [`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml).

> **Note on Flutter Web + CORS**: Gemini's API does send CORS headers for `generativelanguage.googleapis.com`, so the web build works directly without a proxy. However, putting your API key in a browser-side app is a poor security model — anyone can view it via DevTools. For production, deploy a thin server-side proxy and use Firebase App Check / etc. for auth. The web demo is fine for portfolio purposes since users bring their own key.

## 🛠 Tech stack

| Layer | Library | Why |
|---|---|---|
| State management | `flutter_riverpod` 2.5 | Compile-safe DI, reactive, testable |
| HTTP / streaming | `http` 1.2 | Built-in `StreamedResponse`, no extra dep |
| Secure storage | `flutter_secure_storage` 9 | Encrypted key storage cross-platform |
| Prefs | `shared_preferences` 2.3 | Non-sensitive settings |
| Markdown | `flutter_markdown` 0.7 | Renders code blocks, headers, etc. |
| Typography | `google_fonts` 6.2 | Plus Jakarta Sans + JetBrains Mono |
| IDs | `uuid` 4.5 | Stable message identity |
| Links | `url_launcher` 6.3 | External links to docs |

## 🧪 What I'd add next

- **Conversation persistence** — save chat history to local SQLite (Isar / Drift), with a sidebar of past sessions.
- **Token-aware truncation** — when the context window fills, summarize and prune older turns.
- **Multimodal** — accept image attachments via Gemini's vision capability (it's free!).
- **Function calling** — let Gemini invoke local tools (search, calculator, calendar).
- **On-device classification** — TensorFlow Lite to classify message intent before hitting the API.
- **Provider abstraction** — refactor to switch between Gemini/OpenAI/Claude/Ollama at runtime via Settings.

PRs welcome. See [Issues](https://github.com/amirhameed/lumen-chat/issues) for the current backlog.

## 📄 License

MIT — see [`LICENSE`](LICENSE).

## 🙌 Acknowledgments

Built by **Amir Hameed** while exploring AI-mobile integration patterns.
Inspired by Google's Gemini API docs and the Flutter Riverpod community.

---

<div align="center">
<sub>If this repo was useful to you, please ⭐ star it. It's the only metric that matters.</sub>
</div>
# lumen-chat
# lumen-chat
