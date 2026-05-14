# Security & deployment notes

## API key exposure on web builds

When you deploy Lumen as a Flutter Web app, the API key the user pastes into Settings is stored in **browser storage** (IndexedDB / localStorage). This is fine for a **personal portfolio demo** where each user supplies their own key — they can only abuse their own.

It is **not fine** if you ship a public web app where users expect to chat without bringing their own key. In that case:

### The correct production pattern

```
┌─────────────┐    HTTPS    ┌──────────────┐    HTTPS    ┌──────────────┐
│  Flutter    │ ──────────> │  Your proxy  │ ──────────> │  Gemini API  │
│  Web client │             │  (Cloud Fn,  │             │   (Google)   │
│             │             │   Vercel,    │             │              │
│  No API key │             │   etc.)      │             │              │
└─────────────┘             └──────────────┘             └──────────────┘
                                   ▲
                              API key lives
                              ONLY here
```

The proxy:
1. Holds your API key in server-side environment variables
2. Authenticates your users (Firebase Auth, etc.)
3. Forwards requests to Gemini with the key attached
4. Streams the response back

### Example Vercel Edge function

```typescript
// api/gemini.ts
export const config = { runtime: 'edge' };

export default async function handler(req: Request) {
  // 1. Authenticate the user here (Firebase Auth, JWT, etc.)
  //    if (!isAuthorized(req)) return new Response('Unauthorized', { status: 401 });

  const { model, body } = await req.json();

  const upstream = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/${model}:streamGenerateContent?alt=sse`,
    {
      method: 'POST',
      headers: {
        'x-goog-api-key': process.env.GEMINI_API_KEY!,
        'content-type': 'application/json',
      },
      body: JSON.stringify(body),
    }
  );

  return new Response(upstream.body, {
    status: upstream.status,
    headers: {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache',
    },
  });
}
```

Then change `geminiApiBaseUrl` in `lib/core/config/app_constants.dart`:

```dart
static const String geminiApiBaseUrl = 'https://your-app.vercel.app/api';
```

## Key storage on mobile/desktop

On native targets, `flutter_secure_storage` uses the platform's secure keystore:

| Platform | Backend |
|---|---|
| Android | EncryptedSharedPreferences (AES-256-GCM) |
| iOS / macOS | Keychain |
| Windows | DPAPI |
| Linux | libsecret (gnome-keyring / KWallet) |

This is the standard "secure enough" tier — appropriate for personal API keys but not for compliance-grade secrets.

## Rate limiting your proxy

If you go with the proxy approach and your demo gets popular, you'll want:

- **Per-IP rate limit** at the proxy edge (Vercel, Cloudflare both support this in 1-2 lines of config)
- **Daily budget cap** on your Gemini billing dashboard so a runaway loop can't drain your account
- **Optional captcha** if you see abuse patterns

For a portfolio demo with <100 visitors/day, none of this is necessary.
