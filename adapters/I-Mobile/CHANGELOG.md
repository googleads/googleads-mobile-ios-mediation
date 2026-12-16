## i-mobile iOS Mediation Adapter Changelog

#### Next Version
- Fixed an issue where repeated ad load callbacks from the i-mobile SDK could overwrite the ad event delegate with `nil`.

#### [Version 2.3.4.8](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.8.zip)
- Updated the minimum iOS version to relax Google Mobile Ads SDK dependency to allow minor versions.

Built and tested with:
- Google Mobile Ads SDK version 13.7.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.4.7](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.7.zip)
- Filter age-restricted requests for i-mobile SDK when new `ageRestrictedTreatment` is set to `GADAgeRestrictedTreatmentChild`.

Built and tested with:
- Google Mobile Ads SDK version 13.4.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.4.6](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.6.zip)
- Filter age-restricted requests for i-mobile SDK because it cannot receive age-restricted signals.

Built and tested with:
- Google Mobile Ads SDK version 13.2.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.4.5](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.5.zip)
- Updated the Google Mobile Ads SDK dependency to version 13.0.0.

Built and tested with:
- Google Mobile Ads SDK version 13.0.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.4.4](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.4.zip)
- Updated the CocoaPods minimum iOS version to `13.0`.

Built and tested with:
- Google Mobile Ads SDK version 13.0.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.4.3](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.3.zip)
- Corrected the framework and umbrella header names in the `IMobileAdapter` modulemap.

Built and tested with:
- Google Mobile Ads SDK version 12.12.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.4.2](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.2.zip)
- Now requires Google Mobile Ads SDK version 12.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 12.0.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.4.1](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.1.zip)
- Updated `CFBundleShortVersionString` to have three components instead of four.

Built and tested with:
- Google Mobile Ads SDK version 11.10.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.4.0.zip)
- Verified compatibility with i-mobile SDK 2.3.4.
- Added support to return the i-mobile SDK version in `adSDKVersion`.

Built and tested with:
- Google Mobile Ads SDK version 11.2.0.
- i-mobile SDK version 2.3.4.

#### [Version 2.3.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.3.0.zip)
- Verified compatibility with i-mobile SDK 2.3.3.

Built and tested with:
- Google Mobile Ads SDK version 11.1.0.
- i-mobile SDK version 2.3.3.

#### [Version 2.3.2.1](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.2.1.zip)
- Removed the deprecated `willBackgroundApplication` delegate method from the banner, interstitial, and native ad implementations.
- Now requires minimum iOS version 12.0.
- Now requires Google Mobile Ads SDK version 11.0 or higher.
- Included `Info.plist` in the frameworks within `IMobileAdapter.xcframework`.

Built and tested with:
- Google Mobile Ads SDK version 11.0.1.
- i-mobile SDK version 2.3.2.

#### [Version 2.3.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.2.0.zip)
- Verified compatibility with i-mobile SDK 2.3.2.
- Removed support of the `armv7` architecture.
- Now requires minimum iOS version 11.0.
- Now requires Google Mobile Ads SDK version 10.4.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 10.4.0.
- i-mobile SDK version 2.3.2.

#### [Version 2.3.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.1.0.zip)
- Verified compatibility with i-mobile SDK 2.3.1.

Built and tested with:
- Google Mobile Ads SDK version 10.3.0.
- i-mobile SDK version 2.3.1.

#### [Version 2.3.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.0.1.zip)
- Now requires Google Mobile Ads SDK version 10.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 10.0.0.
- i-mobile SDK version 2.3.0.

#### [Version 2.3.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.3.0.0.zip)
- Verified compatibility with i-mobile SDK 2.3.0.
- Now requires Google Mobile Ads SDK version 9.8.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 9.13.0.
- i-mobile SDK version 2.3.0.

#### [Version 2.2.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.2.0.1.zip)
- Now requires Google Mobile Ads SDK version 9.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 9.0.0.
- i-mobile SDK version 2.2.0.

#### [Version 2.2.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.2.0.0.zip)
- Verified compatibility with i-mobile SDK version 2.2.0.

Built and tested with
- Google Mobile Ads SDK version 8.13.0.
- i-mobile SDK version 2.2.0.

#### [Version 2.1.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.1.0.1.zip)
- Relaxed dependency to Google Mobile Ads SDK version 8.0.0 or higher.

Built and tested with
- Google Mobile Ads SDK version 8.4.0.
- i-mobile SDK version 2.1.0.

#### [Version 2.1.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.1.0.0.zip)
- Verified compatibility with i-mobile SDK version 2.1.0.
- Now requires Google Mobile Ads SDK version 8.1.0 or higher.
- Updated the adapter to use the `.xcframework` format.

Built and tested with
- Google Mobile Ads SDK version 8.1.0.
- i-mobile SDK version 2.1.0.

#### [Version 2.0.33.1](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.0.33.1.zip)
- Added standardized adapter error codes and messages.
- Adapter now limits requesting of multiple interstitial ads using the same i-mobile Spot ID.
- Adapter now forwards the `-nativeAdWillLeaveApplication:` callback when native ads are tapped.
- Now requires Google Mobile Ads SDK version 7.68.0 or higher.

Built and tested with
- Google Mobile Ads SDK version 7.68.0.
- i-mobile SDK version 2.0.33.

#### [Version 2.0.33.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.0.33.0.zip)
- Verified compatibility with i-mobile SDK version 2.0.33.
- Now requires Google Mobile Ads SDK version 7.65.0 or higher.
- Now requires minimum iOS version of 9.0.

Built and tested with
- Google Mobile Ads SDK version 7.65.0.
- i-mobile SDK version 2.0.33.

#### [Version 2.0.32.0](https://dl.google.com/googleadmobadssdk/mediation/ios/imobile/IMobileAdapter-2.0.32.0.zip)
- Verified compatibility with i-mobile SDK version 2.0.32.
- Now requires Google Mobile Ads SDK version 7.60.0 or higher.
- Added support for scaling 320x50 and 320x100 ads to better fit adaptive banner request sizes.
- Removed support for the i386 architecture.

Built and tested with
- Google Mobile Ads SDK version 7.60.0.
- i-mobile SDK version 2.0.32.

#### Version 2.0.31.0
- Verified compatibility with i-mobile SDK version 2.0.31.

Built and tested with
- Google Mobile Ads SDK version 7.53.1.
- i-mobile SDK version 2.0.31.

#### Version 2.0.29.0
- Initial release!
- Added support for banner, interstitial, and native ads.

Built and tested with
- Google Mobile Ads SDK version 7.52.0.
- i-mobile SDK version 2.0.29.
