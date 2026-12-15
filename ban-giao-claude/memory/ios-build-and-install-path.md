---
name: ios-build-and-install-path
description: "English App iOS: user on Windows, builds IPA via GitHub Actions, installs with free Apple ID via Sideloadly"
metadata:
  node_type: memory
  type: project
  originSessionId: f4a3c186-00b7-4a10-8a27-0188c0f01daa
  modified: 2026-12-14T04:46:53.219Z
---

User wants an English-learning iPhone app delivered as an IPA. They are on Windows with no Mac, chose GitHub Actions (macOS runner, unsigned build) and have no paid Apple Developer account, so they sideload with a free Apple ID (Sideloadly; 7-day expiry, max 3 apps). As of 2026-12-14 they said they will send the feature list together with UI designs later; only a placeholder SwiftUI screen exists so far. On 2026-12-14, after hearing what TestFlight needs (the $99 Developer Program plus an App Store Connect API key for cloud signing in CI), they chose to stay on Sideloadly; don't push TestFlight unless they bring it up again.

**Why:** No local Swift toolchain, so CI is the only compile check; signing must stay off in CI.
**How to apply:** Keep the app buildable with xcodebuild CODE_SIGNING_ALLOWED=NO, avoid capabilities that need paid-account entitlements (push notifications, iCloud, etc.), and build features from the user's designs once they arrive.
