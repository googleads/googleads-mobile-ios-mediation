## DT Exchange iOS Mediation Adapter Changelog

#### Next Version
- Fixed an issue where repeated ad load callbacks from the DT Exchange SDK could replace native ad assets or add duplicate banner layout constraints.
- Adapter now forwards the AdChoices position set in `GADNativeAdViewAdOptions` to the position of the DT Exchange native ad privacy icon. When the publisher doesn't set a position, the privacy icon follows the Google Mobile Ads SDK default, the top-right corner.
- Adapter now implements `didUntrackView:`: when a native ad view stops showing the DT Exchange ad, the ad no longer handles clicks, its privacy icon or its impression in that view.
- Added waterfall and bidding support for app open ad format.
- Now requires DT Exchange SDK version 8.6.0 or higher.

#### [Version 8.5.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.5.4.0.zip)
- Verified compatibility with DT Exchange SDK version 8.5.4.
- Removed calls to the deprecated `willDismissFullScreenView` mediation ad event delegate callback.
- Fixed an issue where repeated ad load callbacks from the DT Exchange SDK could overwrite the ad event delegate with `nil`.

Built and tested with:
- Google Mobile Ads SDK version 13.13.0.
- DT Exchange SDK version 8.5.4.

#### [Version 8.5.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.5.3.0.zip)
- Verified compatibility with DT Exchange SDK version 8.5.3.
- Updated the DT Exchange iOS SDK Swift Package Manager repository URL to
  `https://github.com/DigitalTurbine/DTExchangeSDK-iOS-SPM.git`.

Built and tested with:
- Google Mobile Ads SDK version 13.13.0.
- DT Exchange SDK version 8.5.3.

#### [Version 8.5.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.5.2.0.zip)
- Verified compatibility with DT Exchange SDK version 8.5.2.

Built and tested with:
- Google Mobile Ads SDK version 13.12.0.
- DT Exchange SDK version 8.5.2.

#### [Version 8.5.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.5.1.0.zip)
- Verified compatibility with DT Exchange SDK version 8.5.1.

Built and tested with:
- Google Mobile Ads SDK version 13.11.0.
- DT Exchange SDK version 8.5.1.

#### [Version 8.5.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.5.0.0.zip)
- Verified compatibility with DT Exchange SDK version 8.5.0.

Built and tested with:
- Google Mobile Ads SDK version 13.10.0.
- DT Exchange SDK version 8.5.0.

#### [Version 8.4.10.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.10.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.10.
- Now requires minimum iOS version `15.0`.

Built and tested with:
- Google Mobile Ads SDK version 13.7.0.
- DT Exchange SDK version 8.4.10.

#### [Version 8.4.8.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.8.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.8.
- Update the minimum iOS version to relax Google Mobile Ads SDK dependency to allow minor versions.

Built and tested with:
- Google Mobile Ads SDK version 13.6.0.
- DT Exchange SDK version 8.4.8.

#### [Version 8.4.7.1](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.7.1.zip)
- Adapter now forwards the `ageRestrictedTreatment` Google Mobile Ads SDK flag to DT Exchange SDK's COPPA API.

Built and tested with:
- Google Mobile Ads SDK version 13.3.0.
- DT Exchange SDK version 8.4.7.

#### [Version 8.4.7.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.7.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.7.

Built and tested with:
- Google Mobile Ads SDK version 13.3.0.
- DT Exchange SDK version 8.4.7.

#### [Version 8.4.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.6.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.6.

Built and tested with:
- Google Mobile Ads SDK version 13.2.0.
- DT Exchange SDK version 8.4.6.

#### [Version 8.4.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.5.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.5.

Built and tested with:
- Google Mobile Ads SDK version 13.0.0.
- DT Exchange SDK version 8.4.5.

#### [Version 8.4.4.1](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.4.1.zip)
- Added watermark for bidding ads.
- Updated the Google Mobile Ads SDK dependency to version 13.0.0.

Built and tested with:
- Google Mobile Ads SDK version 13.0.0.
- DT Exchange SDK version 8.4.4.

#### [Version 8.4.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.4.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.4.
- Added support for forwarding the `tagForChildDirectedTreatment` and `tagForUnderAgeOfConsent` Google Mobile Ads SDK parameters to the DT Exchange SDK.

Built and tested with:
- Google Mobile Ads SDK version 12.14.0.
- DT Exchange SDK version 8.4.4.

#### [Version 8.4.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.3.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.3.

Built and tested with:
- Google Mobile Ads SDK version 12.14.0.
- DT Exchange SDK version 8.4.3.

#### [Version 8.4.2.1](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.2.1.zip)
- Added support for bidding native ads.

Built and tested with:
- Google Mobile Ads SDK version 12.14.0.
- DT Exchange SDK version 8.4.2.

#### [Version 8.4.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.2.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.2.

Built and tested with:
- Google Mobile Ads SDK version 12.14.0.
- DT Exchange SDK version 8.4.2.

#### [Version 8.4.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.1.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.1.

Built and tested with:
- Google Mobile Ads SDK version 12.12.0.
- DT Exchange SDK version 8.4.1.

#### [Version 8.4.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.4.0.0.zip)
- Verified compatibility with DT Exchange SDK version 8.4.0.

Built and tested with:
- Google Mobile Ads SDK version 12.7.0.
- DT Exchange SDK version 8.4.0.

#### [Version 8.3.8.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.8.0.zip)
- Fixed bidding ad requests to no longer check for the Spot ID.
- Verified compatibility with DT Exchange SDK version 8.3.8.

Built and tested with:
- Google Mobile Ads SDK version 12.7.0.
- DT Exchange SDK version 8.3.8.

#### [Version 8.3.7.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.7.0.zip)
- Now requires minimum iOS version `13.0`.
- Added bidding support for banner, interstitial and rewarded ad formats.
- Verified compatibility with DT Exchange SDK version 8.3.7.

Built and tested with:
- Google Mobile Ads SDK version 12.5.0.
- DT Exchange SDK version 8.3.7.

#### [Version 8.3.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.6.0.zip)
- Enabled `-fobjc-arc` and `-fstack-protector-all` flags.
- Verified compatibility with DT Exchange SDK version 8.3.6.

Built and tested with:
- Google Mobile Ads SDK version 12.2.0.
- DT Exchange SDK version 8.3.6.

#### [Version 8.3.5.1](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.5.1.zip)
- Now requires Google Mobile Ads SDK version 12.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 12.0.0.
- DT Exchange SDK version 8.3.5.

#### [Version 8.3.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.5.0.zip)
- Verified compatibility with DT Exchange SDK version 8.3.5.

Built and tested with:
- Google Mobile Ads SDK version 11.13.0.
- DT Exchange SDK version 8.3.5.

#### [Version 8.3.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.4.0.zip)
- Verified compatibility with DT Exchange SDK version 8.3.4.

Built and tested with:
- Google Mobile Ads SDK version 11.13.0.
- DT Exchange SDK version 8.3.4.

#### [Version 8.3.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.3.0.zip)
- Verified compatibility with DT Exchange SDK version 8.3.3.

Built and tested with:
- Google Mobile Ads SDK version 11.12.0.
- DT Exchange SDK version 8.3.3.

#### [Version 8.3.2.1](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.2.1.zip)
- Removed deprecated usage of keywords.
- Fixed a bug which was causing interstitial and rewarded ads to disappear and a blank screen to be shown.
- Updated `CFBundleShortVersionString` to have three components instead of four.

Built and tested with:
- Google Mobile Ads SDK version 11.10.0.
- DT Exchange SDK version 8.3.2.

#### [Version 8.3.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.2.0.zip)
- Verified compatibility with DT Exchange SDK version 8.3.2.

Built and tested with:
- Google Mobile Ads SDK version 11.8.0.
- DT Exchange SDK version 8.3.2.

#### [Version 8.3.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.1.0.zip)
- Verified compatibility with DT Exchange SDK version 8.3.1.

Built and tested with:
- Google Mobile Ads SDK version 11.6.0.
- DT Exchange SDK version 8.3.1.

#### [Version 8.3.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.3.0.0.zip)
- Verified compatibility with DT Exchange SDK version 8.3.0.

Built and tested with:
- Google Mobile Ads SDK version 11.5.0.
- DT Exchange SDK version 8.3.0.

#### [Version 8.2.8.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.8.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.8.

Built and tested with:
- Google Mobile Ads SDK version 11.3.0.
- DT Exchange SDK version 8.2.8.

#### [Version 8.2.7.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.7.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.7.

Built and tested with:
- Google Mobile Ads SDK version 11.2.0.
- DT Exchange SDK version 8.2.7.

#### [Version 8.2.6.1](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.6.1.zip)
- Added `didFailToPresentWithError` callbacks in rewarded ad.
- Added `IAAdDidExpire` delegate method in interstitial and rewarded ads.
- Now requires minimum iOS version 12.0.
- Now requires Google Mobile Ads SDK version 11.0 or higher.
- Included `Info.plist` in the frameworks within `DTExchangeAdapter.xcframework`.

Built and tested with:
- Google Mobile Ads SDK version 11.0.1.
- DT Exchange SDK version 8.2.6.

#### [Version 8.2.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.6.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.6.
- Removed the deprecated `willBackgroundApplication` delegate methods from the banner and interstitial ad implementations.

Built and tested with:
- Google Mobile Ads SDK version 10.14.0.
- DT Exchange SDK version 8.2.6.

#### [Version 8.2.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.5.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.5.

Built and tested with:
- Google Mobile Ads SDK version 10.14.0.
- DT Exchange SDK version 8.2.5.

#### [Version 8.2.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.4.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.4.

Built and tested with:
- Google Mobile Ads SDK version 10.9.0.
- DT Exchange SDK version 8.2.4.

#### [Version 8.2.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.3.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.3.

Built and tested with:
- Google Mobile Ads SDK version 10.7.0.
- DT Exchange SDK version 8.2.3.

#### [Version 8.2.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.2.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.2.

Built and tested with:
- Google Mobile Ads SDK version 10.5.0.
- DT Exchange SDK version 8.2.2.

#### [Version 8.2.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.1.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.1.
- Removed support of the `armv7` architecture.
- Now requires minimum iOS version 11.0.
- Now requires Google Mobile Ads SDK version 10.4.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 10.4.0.
- DT Exchange SDK version 8.2.1.

#### [Version 8.2.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.2.0.0.zip)
- Verified compatibility with DT Exchange SDK version 8.2.0.

Built and tested with:
- Google Mobile Ads SDK version 10.2.0.
- DT Exchange SDK version 8.2.0.

#### [Version 8.1.9.1](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.1.9.1.zip)
- Now requires Google Mobile Ads SDK version 10.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 10.0.0.
- DT Exchange SDK version 8.1.9.

#### [Version 8.1.9.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.1.9.0.zip)
- Removed use of deprecated gender, birthday and location mediation APIs.
- Verified compatibility with DT Exchange SDK version 8.1.9.

Built and tested with:
- Google Mobile Ads SDK version 9.14.0.
- DT Exchange SDK version 8.1.9.

#### [Version 8.1.7.0](https://dl.google.com/googleadmobadssdk/mediation/ios/dtexchange/DTExchangeAdapter-8.1.7.0.zip)
- Verified compatibility with DT Exchange SDK version 8.1.7.
- Adapter is rebranded to "DT Exchange".

Built and tested with:
- Google Mobile Ads SDK version 9.13.0.
- DT Exchange SDK version 8.1.7.

#### [Version 8.1.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.1.6.0.zip)
- Added support for passing `muteAudio` extra in `GADMAdapterFyberExtras` class.
- Updated the adapter to use the `didRewardUser` API.
- Now requires Google Mobile Ads SDK version 9.8.0 or higher.
- Verified compatibility with Fyber Marketplace SDK version 8.1.6.

Built and tested with:
- Google Mobile Ads SDK version 9.11.0.
- Fyber Marketplace SDK version 8.1.6.

#### [Version 8.1.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.1.5.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 8.1.5.

Built and tested with:
- Google Mobile Ads SDK version 9.5.0.
- Fyber Marketplace SDK version 8.1.5.

#### [Version 8.1.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.1.4.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 8.1.4.
- Added support for the arm64 simulator architecture.

Built and tested with:
- Google Mobile Ads SDK version 9.1.0.
- Fyber Marketplace SDK version 8.1.4.

#### [Version 8.1.3.1](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.1.3.1.zip)
- Verified compatibility with Google Mobile Ads SDK version 9.0.0.
- Now requires Google Mobile Ads SDK version 9.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 9.0.0.
- Fyber Marketplace SDK version 8.1.3.

#### [Version 8.1.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.1.3.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 8.1.3.

Built and tested with:
- Google Mobile Ads SDK version 8.13.0.
- Fyber Marketplace SDK version 8.1.3.

#### [Version 8.1.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.1.2.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 8.1.2.

Built and tested with:
- Google Mobile Ads SDK version 8.13.0.
- Fyber Marketplace SDK version 8.1.2.

#### [Version 8.1.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.1.1.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 8.1.1.

Built and tested with:
- Google Mobile Ads SDK version 8.12.0.
- Fyber Marketplace SDK version 8.1.1.

#### [Version 8.1.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.1.0.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 8.1.0.

Built and tested with:
- Google Mobile Ads SDK version 8.12.0.
- Fyber Marketplace SDK version 8.1.0.

#### [Version 8.0.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-8.0.0.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 8.0.0.

Built and tested with:
- Google Mobile Ads SDK version 8.12.0.
- Fyber Marketplace SDK version 8.0.0.

#### [Version 7.9.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.9.0.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.9.0.

Built and tested with:
- Google Mobile Ads SDK version 8.11.0.
- Fyber Marketplace SDK version 7.9.0.

#### [Version 7.8.9.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.8.9.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.8.9.

Built and tested with:
- Google Mobile Ads SDK version 8.10.0.
- Fyber Marketplace SDK version 7.8.9.

#### [Version 7.8.8.1](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.8.8.1.zip)
- Moved ad event `didEndVideo` to rewarded ad callback `IAAdDidReward`.

Built and tested with:
- Google Mobile Ads SDK version 8.9.0.
- Fyber Marketplace SDK version 7.8.8.

#### [Version 7.8.8.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.8.8.0.zip)
- Now requires minimum iOS version 10.0.
- Verified compatibility with Fyber Marketplace SDK version 7.8.8.

Built and tested with:
- Google Mobile Ads SDK version 8.9.0.
- Fyber Marketplace SDK version 7.8.8.

#### [Version 7.8.7.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.8.7.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.8.7.

Built and tested with:
- Google Mobile Ads SDK version 8.8.0.
- Fyber Marketplace SDK version 7.8.7.

#### [Version 7.8.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.8.6.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.8.6.

Built and tested with:
- Google Mobile Ads SDK version 8.5.0.
- Fyber Marketplace SDK version 7.8.6.

#### [Version 7.8.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.8.5.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.8.5.
- Now requires building against Xcode 12.5 or higher.

Built and tested with:
- Google Mobile Ads SDK version 8.5.0.
- Fyber Marketplace SDK version 7.8.5.

#### [Version 7.8.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.8.1.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.8.1.
- Relaxed dependency to Google Mobile Ads SDK version 8.0.0 or higher.
- Added standardized adapter error codes and messages.
- Updated the adapter to use the `.xcframework` format.

Built and tested with:
- Google Mobile Ads SDK version 8.0.0.
- Fyber Marketplace SDK version 7.8.1.

#### [Version 7.8.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.8.0.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.8.0.

Built and tested with:
- Google Mobile Ads SDK version 7.69.0.
- Fyber Marketplace SDK version 7.8.0.

#### [Version 7.7.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.7.3.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.7.3.
- Now requires Google Mobile Ads SDK version 7.69.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 7.69.0.
- Fyber Marketplace SDK version 7.7.3.

#### [Version 7.7.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.7.2.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.7.2.
- Now requires Google Mobile Ads SDK version 7.67.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 7.67.0.
- Fyber Marketplace SDK version 7.7.2.

#### [Version 7.7.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.7.1.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.7.1.
- Now requires Google Mobile Ads SDK version 7.66.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 7.66.0.
- Fyber Marketplace SDK version 7.7.1.

#### [Version 7.6.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.6.4.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.6.4.
- Now requires Google Mobile Ads SDK version 7.65.0 or higher.
- Added GADMAdapterFyberExtras class, enabling publishers to pass keywords and userData to Fyber Marketplace SDK.

Built and tested with:
- Google Mobile Ads SDK version 7.65.0.
- Fyber Marketplace SDK version 7.6.4.

#### [Version 7.6.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.6.3.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.6.3.

Built and tested with:
- Google Mobile Ads SDK version 7.64.0.
- Fyber Marketplace SDK version 7.6.3.

#### [Version 7.6.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.6.2.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.6.2.
- Now requires Google Mobile Ads SDK version 7.64.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 7.64.0.
- Fyber Marketplace SDK version 7.6.2.

#### [Version 7.6.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.6.0.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.6.0.
- Now requires Google Mobile Ads SDK version 7.62.0 or higher.
- Updated the adapter to support inline adaptive banner requests.
- Added support for rewarded HTML.
- Added new reward callback: IAAdDidReward (for both rewarded video and rewarded HTML). IAVideoCompleted is no longer used for rewarding.

Built and tested with:
- Google Mobile Ads SDK version 7.62.0.
- Fyber Marketplace SDK version 7.6.0.

#### Version 7.5.6.1
- Temporarily removed Fyber Marketplace SDK-specific logging.

Built and tested with:
- Google Mobile Ads SDK version 7.60.0.
- Fyber Marketplace SDK version 7.5.6.

#### [Version 7.5.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.5.6.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.5.6.
- Updated the minimum required Google Mobile Ads SDK version to 7.60.0.

Built and tested with:
- Google Mobile Ads SDK version 7.60.0.
- Fyber Marketplace SDK version 7.5.6.

#### [Version 7.5.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/fyber/FyberAdapter-7.5.5.0.zip)
- Verified compatibility with Fyber Marketplace SDK version 7.5.5.
- Updated the minimum required Google Mobile Ads SDK version to 7.59.0.

Built and tested with:
- Google Mobile Ads SDK version 7.59.0.
- Fyber Marketplace SDK version 7.5.5
.
#### Version 7.5.4.0
- Verified compatibility with Fyber Marketplace SDK version 7.5.4.
- Removed support for the i386 architecture.

Built and tested with:
- Google Mobile Ads SDK version 7.57.0.
- Fyber Marketplace SDK version 7.5.4.

#### Version 7.5.3.0
- Verified compatibility with Fyber Marketplace SDK version 7.5.3.

Built and tested with:
- Google Mobile Ads SDK version 7.55.0.
- Fyber Marketplace SDK version 7.5.3.

#### Version 7.5.1.0
- Verified compatibility with Fyber Marketplace SDK version 7.5.1.
- Fixed a crash that occurred when initializing the Fyber SDK.

Built and tested with:
- Google Mobile Ads SDK version 7.55.0.
- Fyber Marketplace SDK version 7.5.1.

#### Version 7.5.0.0 (Deprecated)
- This version has been removed. Please use version 7.5.1.0 or higher.
- Verified compatibility with Fyber Marketplace SDK version 7.5.0.
- Adapter will now initialize the Fyber SDK before making an ad request if the Fyber SDK has not been initialized yet.

Built and tested with:
- Google Mobile Ads SDK version 7.53.0.
- Fyber Marketplace SDK version 7.5.0.

#### Version 7.4.0.0
- Initial release!
- Added support for banner, interstitial and rewarded ad formats.

Built and tested with:
- Google Mobile Ads SDK version 7.52.0.
- Fyber Marketplace SDK version 7.4.0.
