# @cynopta/react-native

React Native plugin for the **Cynopta SDK** on Android and iOS.

Automatically bundles the native Cynopta SDKs — Android (`com.github.Cynopta:android-sdk-dist`) and iOS ([`Cynopta/ios-sdk-dist`](https://github.com/Cynopta/ios-sdk-dist), downloaded on `pod install`) — and packages your `cynopta.json` license files. **No native Kotlin/Java, Swift, Gradle, Podfile or Xcode edits required.**

> **iOS:** tags up to `v1.0.29` support Android only. iOS needs the first release listed with iOS in the [CHANGELOG](CHANGELOG.md).

## Requirements

- React Native 0.72 or later.
- **iOS:** iOS 13.0 or later, Xcode 26.4 or later, CocoaPods. The first `pod install` needs network access to download the Cynopta iOS SDK from GitHub.

## Setup

### 1. Install the Plugin
```bash
npm install https://github.com/Cynopta/cynopta-react-native.git#v1.0.29
```
Or in `package.json`:
```json
{
  "dependencies": {
    "@cynopta/react-native": "https://github.com/Cynopta/cynopta-react-native.git#v1.0.29"
  }
}
```

### 2. Place the License Files
Each platform has its own license file with its own key: download one from Cynopta's setup page for your **Android package name** and one for your **iOS bundle ID**.

```text
your_rn_app/
├── package.json
├── cynopta.json          <-- Android license (auto-bundled at Android build time)
├── assets/
│   └── cynopta.json      <-- iOS license (bundled by pod install)
└── App.tsx
```

- Keep both files. Android's build uses `assets/cynopta.json` only when the root file is missing, and the iOS license doesn't list your Android package name.
- An Android-only app needs only the root file.

### 3. iOS: Install the Pods
```bash
cd ios && pod install
```
This downloads the Cynopta iOS SDK and bundles `assets/cynopta.json` into the app. Run `pod install` again whenever you replace `assets/cynopta.json`. If the file is missing, `pod install` warns, and every trust evaluation returns `UNAUTHORIZED_LICENSE`.

---

## Usage in TypeScript / JavaScript
```ts
import { Cynopta } from '@cynopta/react-native';

async function verifyCheckout() {
  const evalResult = await Cynopta.evaluateActionTrust('CHECKOUT_SUBMIT');
  if (evalResult.score < 0.35) {
    // Trigger MFA or block request
  } else {
    // Forward evalResult.attestationPayload in the X-Cynopta-Attestation header
  }
}

// Optional: toggle periodic telemetry reporting at runtime
await Cynopta.setReportingEnabled(true);
const isReporting = await Cynopta.isReportingEnabled();
```

## iOS Details

- **SDK:** Cynopta iOS SDK 1.0.31, from [`Cynopta/ios-sdk-dist`](https://github.com/Cynopta/ios-sdk-dist), checked against a pinned SHA-256.
- **Startup:** the SDK starts itself when the app finishes launching, unless `cynopta.json` sets `"autoStart": false` or the app called `Cynopta.stop()` (then it waits for `Cynopta.start()`, across launches), as on Android.
- **Expo:** works with development builds and `expo prebuild`. Keep `assets/cynopta.json` outside `ios/`, which `prebuild --clean` regenerates. Expo Go can't load native modules.
- **App Store:** what the SDK reads and sends, the App Privacy answers and a paragraph for App Review's notes are in the ["Privacy and App Review" section](https://github.com/Cynopta/ios-sdk-dist#3-privacy-and-app-review) of `ios-sdk-dist`'s README.
- **Simulator and debugger:** on the iOS Simulator, and with Xcode's debugger attached, evaluations are vetoed (score 0). Use a Release build on a phone to see real scores.
