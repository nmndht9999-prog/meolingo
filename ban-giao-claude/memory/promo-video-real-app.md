---
name: promo-video-real-app
description: "MeoLingo promo video must show the real running app being used, never design mockup images"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 076e5288-1d97-4004-abb7-2d0cfa2e9b5a
  modified: 2026-12-14T12:40:57.985Z
---

The MeoLingo intro/promo video must show real interaction with the actual running app (real taps, real screens), not still images cropped from the design mockups in `design/`.

**Why:** The user stopped the build when mockup screenshots were being used: "không dùng hình ảnh như trên đâu mà phải tương tác với app thật cơ" (2026-12-14).

**How to apply:** Source footage from the real app. Either the user screen-records their iPhone, or an iOS Simulator recording on the GitHub Actions macOS runner, driven by XCUITest. Mockups may only serve as a style reference. Related: [[ios-build-and-install-path]].
