## 1.0.36

* Updated the Cynopta Android SDK to `1.0.32` and the Cynopta iOS SDK to `1.0.35`.

## 1.0.35

* Updated the Cynopta Android SDK to `1.0.31` and the Cynopta iOS SDK to `1.0.34`.
* SDK reports identify this integration as React Native on both platforms.

## 1.0.33

* The published tag uses Cynopta Android SDK `1.0.29` and Cynopta iOS SDK `1.0.33`.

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
