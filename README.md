# Dialbridge iOS SDK

A thin Swift client for **Dialbridge** masked calling. Bridge two real phone numbers
through a virtual number — the other party's phone rings as a **normal cellular call**
(no app, no internet on their side), and neither party sees the other's real number.

No VoIP, no audio in the app — the operator places the real call. The SDK is just a small
REST client.

## Install (Swift Package Manager)

In Xcode: **File ▸ Add Package Dependencies…**, enter the repository URL, and add
`DialbridgeSDK` to your app target.

```
https://github.com/Apudo21230/dialbridge-ios-sdk.git
```

Or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Apudo21230/dialbridge-ios-sdk.git", from: "1.0.0")
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "DialbridgeSDK", package: "dialbridge-ios-sdk")
    ])
]
```

Requires iOS 15+ / macOS 13+.

## Usage

The app authenticates with a short-lived **client token** that **your backend** mints
(your secret API key never ships in the app):

```http
POST https://<dialbridge-host>/client-tokens
Authorization: Bearer db_live_your_api_key
{ "userRef": "fan_4821" }
→ { "token": "eyJ…", "expiresIn": 900 }
```

Then in the app:

```swift
import DialbridgeSDK

let client = DialbridgeClient(baseURL: "https://<dialbridge-host>", clientToken: token)

// Start a masked call
let call = try await client.createCall(
    creatorNumber: "+9198XXXXXXXX",
    fanNumber:     "+9199XXXXXXXX"
)
// call.status == "ringing"   → the creator's phone rings (normal cellular call)
// call.virtualNumber         → the masked line both parties see

// Poll for status
let latest = try await client.getCall(sessionId: call.sessionId)
// "ringing" → "in_progress" → "completed"
```

### API

| | |
|---|---|
| `DialbridgeClient(baseURL:clientToken:transport:)` | `baseURL` must be `https://` (http allowed only for `localhost`). |
| `createCall(creatorNumber:fanNumber:bookingId:)` | Starts a masked call → `CallSession`. |
| `getCall(sessionId:)` | Latest status → `CallSession`. |
| `CallSession` | `{ sessionId, status, virtualNumber }` |
| `DialbridgeError` | `{ status, message }` |

The HTTP layer is pluggable (`HTTPTransport`) so you can unit-test without a network.

## License

MIT — see [LICENSE](LICENSE).
