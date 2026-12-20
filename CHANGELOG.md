## 1.0.34

* One release for both platforms: Cynopta Android SDK `1.0.30` and Cynopta iOS SDK `1.0.33`. `v1.0.33` has the iOS SDK
  `1.0.33` with the Android SDK `1.0.29`, and `v1.0.30` has the Android SDK `1.0.30` without iOS. Use `v1.0.34` or later.
* The package carries the Cynopta SDK License Agreement, version 1.3, as `cynopta-sdk-license-agreement-v1.pdf`.
* `LICENSE` names Cynopta Inc., the company that grants the license, and this React Native plugin.

## 1.0.33

* iOS: Cynopta iOS SDK `1.0.33`. Fewer false flags on real phones: narrower integrity checks, stronger evidence before
  the farm, rack and power findings, Android's perfect-swipe rule, and AssistiveTouch counted as assistive technology.
  Saved trust history starts again after the update. About 0.08 MB smaller in an app.
* Cynopta Android SDK dependency stays at `1.0.29`.

## 1.0.32

* iOS: Cynopta iOS SDK `1.0.32`. Each daily trust report now carries a `ReportID`, the same when it's resent, so
  Cynopta's backend can drop duplicate deliveries.
* The two license files can't be swapped silently any more: Android's build no longer falls back to `assets/cynopta.json`
  when it is an iOS license (its `"platform"` is `ios`), and `pod install` doesn't bundle an `assets/cynopta.json` made
  for another platform. Both say what's wrong.
* `CYNOPTA_REQUIRE_LICENSE=1 pod install` fails when the iOS license is missing or wrong, instead of warning (for CI).
* The pod always declares its `CynoptaReactNative` resource bundle, so `Podfile.lock` is the same with or without a
  license on the machine.
* Cynopta Android SDK dependency stays at `1.0.29`.

## 1.0.31

* iOS support: Cynopta iOS SDK `1.0.31`, downloaded on `pod install` from `Cynopta/ios-sdk-dist`, with the iOS license read from `assets/cynopta.json`.
* Cynopta Android SDK dependency stays at `1.0.29`.

## 1.0.30

* Android only: released from `main`, without the iOS support of `1.0.31` and `1.0.32`.
* Updated Cynopta Android SDK dependency to `1.0.30`.

## 1.0.29

* Updated Cynopta Android SDK dependency to `1.0.29`.

## 1.0.28

* Updated Cynopta Android SDK dependency to `1.0.28`.

## 1.0.27

* Initial React Native plugin release (`@cynopta/react-native`).
* Updated Cynopta Android SDK dependency to `1.0.27`.
