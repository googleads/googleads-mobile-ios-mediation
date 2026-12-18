## Chartboost iOS Mediation Adapter Changelog

#### Next Version

- Removed calls to the deprecated `willDismissFullScreenView` mediation ad event delegate callback.
- Updated the adapter to report the Chartboost SDK's error code and error domain
  when the Chartboost SDK fails to initialize instead of reporting the
  adapter-defined error code 102 and adapter-defined error domain
  "com.google.mediation.chartboost".
- Deprecated `GADMAdapterChartboostErrorInitializationFailure`. It will be
  removed in a future adapter release.
- Fixed an issue where repeated ad load callbacks from the Chartboost SDK could overwrite the ad event delegate with `nil`.

#### [Version 9.14.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.14.2.0.zip)
- Verified compatibility with Chartboost SDK version 9.14.2.

Built and tested with:
- Google Mobile Ads SDK version 13.10.0.
- Chartboost SDK version 9.14.2.

#### [Version 9.14.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.14.1.0.zip)
- Verified compatibility with Chartboost SDK version 9.14.1.

Built and tested with:
- Google Mobile Ads SDK version 13.10.0.
- Chartboost SDK version 9.14.1.

#### [Version 9.14.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.14.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.14.0.
- Migrated `GADMAdapterChartboostConstants` and `GADMChartboostError` classes to Swift.

Built and tested with:
- Google Mobile Ads SDK version 13.9.0.
- Chartboost SDK version 9.14.0.

#### [Version 9.13.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.13.0.0.zip)
- Adapter now automatically forwards GDPR consent found inside `IABTCF_AddtlConsent` to the Chartboost SDK if GDPR applies.
- Updated the minimum Google Mobile Ads iOS SDK version to `13.3` to relax and allow minor versions.
- Verified compatibility with Chartboost SDK version 9.13.0.

Built and tested with:
- Google Mobile Ads SDK version 13.6.0.
- Chartboost SDK version 9.13.0.

#### [Version 9.12.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.12.0.1.zip)
- Adapter now forwards the `ageRestrictedTreatment` Google Mobile Ads SDK flag to Chartboost SDK's COPPA API.

Built and tested with:
- Google Mobile Ads SDK version 13.4.0.
- Chartboost SDK version 9.12.0.

#### [Version 9.12.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.12.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.12.0.

Built and tested with:
- Google Mobile Ads SDK version 13.3.0.
- Chartboost SDK version 9.12.0.

#### [Version 9.11.0.3](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.11.0.3.zip)
- Updated Google Mobile Ads SDK dependency to version 13.0.0.

Built and tested with:
- Google Mobile Ads SDK version 13.0.0.
- Chartboost SDK version 9.11.0.

#### [Version 9.11.0.2](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.11.0.2.zip)
- Updated the CocoaPods minimum iOS version to `13.0`.

Built and tested with:
- Google Mobile Ads SDK version 13.0.0.
- Chartboost SDK version 9.11.0.

#### [Version 9.11.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.11.0.1.zip)
- Added support for forwarding the `tagForChildDirectedTreatment` and `tagForUnderAgeOfConsent` Google Mobile Ads SDK parameters to the Chartboost SDK.

Built and tested with:
- Google Mobile Ads SDK version 12.14.0.
- Chartboost SDK version 9.11.0.

#### [Version 9.11.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.11.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.11.0.

Built and tested with:
- Google Mobile Ads SDK version 12.14.0.
- Chartboost SDK version 9.11.0.

#### [Version 9.10.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.10.1.0.zip)
- Verified compatibility with Chartboost SDK version 9.10.1.

Built and tested with:
- Google Mobile Ads SDK version 12.12.0.
- Chartboost SDK version 9.10.1.

#### [Version 9.10.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.10.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.10.0.

Built and tested with:
- Google Mobile Ads SDK version 12.11.0.
- Chartboost SDK version 9.10.0.

#### [Version 9.9.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.9.3.0.zip)
- Verified compatibility with Chartboost SDK version 9.9.3.

Built and tested with:
- Google Mobile Ads SDK version 12.11.0.
- Chartboost SDK version 9.9.3.

#### [Version 9.9.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.9.2.0.zip)
- Verified compatibility with Chartboost SDK version 9.9.2.

Built and tested with:
- Google Mobile Ads SDK version 12.8.0.
- Chartboost SDK version 9.9.2.

#### [Version 9.9.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.9.1.0.zip)
- Verified compatibility with Chartboost SDK version 9.9.1.

Built and tested with:
- Google Mobile Ads SDK version 12.7.0.
- Chartboost SDK version 9.9.1.

#### [Version 9.9.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.9.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.9.0.

Built and tested with:
- Google Mobile Ads SDK version 12.5.0.
- Chartboost SDK version 9.9.0.

#### [Version 9.8.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.8.1.0.zip)
- Verified compatibility with Chartboost SDK version 9.8.1.

Built and tested with:
- Google Mobile Ads SDK version 12.0.0.
- Chartboost SDK version 9.8.1.

#### [Version 9.8.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.8.0.1.zip)
- Now requires Google Mobile Ads SDK version 12.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 12.0.0.
- Chartboost SDK version 9.8.0.

#### [Version 9.8.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.8.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.8.0.

Built and tested with:
- Google Mobile Ads SDK version 11.11.0.
- Chartboost SDK version 9.8.0.

#### [Version 9.7.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.7.0.1.zip)
- Updated `CFBundleShortVersionString` to have three components instead of four.

Built and tested with:
- Google Mobile Ads SDK version 11.10.0.
- Chartboost SDK version 9.7.0.

#### [Version 9.7.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.7.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.7.0.

Built and tested with:
- Google Mobile Ads SDK version 11.2.0.
- Chartboost SDK version 9.7.0.

#### [Version 9.6.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.6.0.1.zip)
- Now requires minimum iOS version 12.0.
- Now requires Google Mobile Ads SDK version 11.0 or higher.
- Included `Info.plist` in the frameworks within `ChartboostAdapter.xcframework`.

Built and tested with:
- Google Mobile Ads SDK version 11.0.1.
- Chartboost SDK version 9.6.0.

#### [Version 9.6.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.6.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.6.0.
- Replaced the deprecated method `GADMobileAds.sharedInstance.sdkVersion` with `GADMobileAds.sharedInstance.versionNumber`.
- Added `GADMediationInterstitialAd` implementation.

Built and tested with:
- Google Mobile Ads SDK version 10.14.0.
- Chartboost SDK version 9.6.0.

#### [Version 9.5.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.5.1.0.zip)
- Verified compatibility with Chartboost SDK version 9.5.1.

Built and tested with:
- Google Mobile Ads SDK version 10.12.0.
- Chartboost SDK version 9.5.1.

#### [Version 9.4.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.4.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.4.0.

Built and tested with:
- Google Mobile Ads SDK version 10.7.0.
- Chartboost SDK version 9.4.0.

#### [Version 9.3.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.3.1.0.zip)
- Verified compatibility with Chartboost SDK version 9.3.1.

Built and tested with:
- Google Mobile Ads SDK version 10.7.0.
- Chartboost SDK version 9.3.1.

#### [Version 9.3.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.3.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.3.0.
- Now requires minimum iOS version 11.0.
- Now requires Google Mobile Ads SDK version 10.4.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 10.4.0.
- Chartboost SDK version 9.3.0.

#### [Version 9.2.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.2.0.0.zip)
- Removed `GADMChartboostExtras` import in `ChartboostAdapter` header file.
- Verified compatibility with Chartboost SDK version 9.2.0.
- Now requires Google Mobile Ads SDK version 10.0.0 or higher.
- Removed support for the `armv7` architecture.
- Now requires minimum iOS version of 11.0.

Built and tested with:
- Google Mobile Ads SDK version 10.0.0.
- Chartboost SDK version 9.2.0.

#### [Version 9.1.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.1.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.1.0.

Built and tested with:
- Google Mobile Ads SDK version 9.11.0.
- Chartboost SDK version 9.1.0.

#### [Version 9.0.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-9.0.0.0.zip)
- Verified compatibility with Chartboost SDK version 9.0.0.
- Verified compatibility with Google Mobile Ads SDK version 9.10.0.
- Updated the adapter to use the `didRewardUser` API.
- Now requires Google Mobile Ads SDK version 9.8.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 9.10.0.
- Chartboost SDK version 9.0.0.

#### [Version 8.5.0.2](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.5.0.2.zip)
- Verified compatibility with Google Mobile Ads SDK version 9.0.0.
- Now requires Google Mobile Ads SDK version 9.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 9.0.0.
- Chartboost SDK version 8.5.0.

#### [Version 8.5.0.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.5.0.1.0.zip)
- Verified compatibility with Chartboost SDK 8.5.0 that refers to version 8.5.0.1 in CocoaPods.

Built and tested with
- Google Mobile Ads SDK version 8.13.0.
- Chartboost SDK version 8.5.0.

#### [Version 8.5.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.5.0.0.zip)
- Verified compatibility with Chartboost SDK 8.5.0.

Built and tested with
- Google Mobile Ads SDK version 8.12.0.
- Chartboost SDK version 8.5.0.

#### [Version 8.4.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.4.2.0.zip)
- Verified compatibility with Chartboost SDK 8.4.2.

Built and tested with
- Google Mobile Ads SDK version 8.6.0.
- Chartboost SDK version 8.4.2.

#### [Version 8.4.1.1](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.4.1.1.zip)
- Relaxed dependency to Google Mobile Ads SDK version 8.0.0 or higher.

Built and tested with
- Google Mobile Ads SDK version 8.4.0.
- Chartboost SDK version 8.4.1.

#### [Version 8.4.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.4.1.0.zip)
- Verified compatibility with Chartboost SDK 8.4.1.
- Now requires Google Mobile Ads SDK version 8.1.0 or higher.

Built and tested with
- Google Mobile Ads SDK version 8.1.0.
- Chartboost SDK version 8.4.1.

#### [Version 8.4.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.4.0.1.zip)
- Added standardized adapter error codes and messages.
- Updated the adapter to use the `.xcframework` format.
- Now requires Google Mobile Ads SDK version 8.0.0 or higher.

Built and tested with
- Google Mobile Ads SDK version 8.0.0.
- Chartboost SDK version 8.4.0.

#### [Version 8.4.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.4.0.0.zip)
- Verified compatibility with Chartboost SDK 8.4.0.
- Now requires Google Mobile Ads SDK version 7.68.0 or higher.

Built and tested with
- Google Mobile Ads SDK version 7.68.0.
- Chartboost SDK version 8.4.0.

#### [Version 8.3.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.3.1.0.zip)
- Verified compatibility with Chartboost SDK 8.3.1.
- Now requires Google Mobile Ads SDK version 7.66.0 or higher.
- Now requires minimum iOS version of 10.0.
- Updated the adapter to support adaptive banner requests.

Built and tested with
- Google Mobile Ads SDK version 7.66.0.
- Chartboost SDK version 8.3.1.

#### [Version 8.2.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.2.1.0.zip)
- Verified compatibility with Chartboost SDK 8.2.1.
- Now requires Google Mobile Ads SDK version 7.64.0 or higher.
- Now requires minimum iOS version of 9.0.

Built and tested with
- Google Mobile Ads SDK version 7.64.0.
- Chartboost SDK version 8.2.1.

#### [Version 8.2.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.2.0.0.zip)
- Verified compatibility with Chartboost SDK 8.2.0.
- Now requires Google Mobile Ads SDK version 7.61.0 or higher.

Built and tested with
- Google Mobile Ads SDK version 7.61.0.
- Chartboost SDK version 8.2.0.

#### [Version 8.1.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.1.0.1.zip)
- Updated the minimum required Google Mobile Ads SDK version to 7.60.0.
- Updated the adapter to use Chartboost's new API and removed deprecated APIs.
- Adapter now supports loading multiple ads of the same format using the same Chartboost location.
- If the reward is not overridden in the AdMob or Ad Manager UI, the reward value for rewarded ads is now the value specified in the Chartboost UI instead of `0`.

Built and tested with
- Google Mobile Ads SDK version 7.60.0.
- Chartboost SDK version 8.1.0.

#### [Version 8.1.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/chartboost/ChartboostAdapter-8.1.0.0.zip)
- Verified compatibility with Chartboost SDK 8.1.0.
- Updated the minimum required Google Mobile Ads SDK version to 7.59.0.
- Removed support for the i386 architecture.

Built and tested with
- Google Mobile Ads SDK version 7.59.0.
- Chartboost SDK version 8.1.0.

#### Version 8.0.4.0
- Verified compatibility with Chartboost SDK 8.0.4.

Built and tested with
- Google Mobile Ads SDK version 7.52.0.
- Chartboost SDK version 8.0.4.

#### Version 8.0.1.1
- Fixed an issue where requesting banner ads returns no fills.

#### Version 8.0.1.0
- Verified compatibility with Chartboost SDK 8.0.1.
- Added support to request banner ads.

#### Version 7.5.0.1
- Added code to correctly initialize the Chartboost SDK.

#### Version 7.5.0.0
- Verified compatibility with Chartboost SDK 7.5.0.
- Updated the adapter to use the new rewarded API.
- Updated the adapter to handle multiple interstitial requests.
- Now requires Google Mobile Ads SDK version 7.42.2 or higher.

#### Version 7.3.0.0
- Verified compatibility with Chartboost SDK 7.3.0.

#### Version 7.2.0.1
- Added `adapterDidCompletePlayingRewardBasedVideoAd:` callback to the adapter.

#### Version 7.2.0.0
- Verified compatibility with Chartboost SDK 7.2.0.

#### Version 7.1.2.0
- Verified compatibility with Chartboost SDK 7.1.2.

#### Version 7.1.1.0
- Verified compatibility with Chartboost SDK 7.1.1.

#### Version 7.1.0.0
- Verified compatibility with Chartboost SDK 7.1.0.

#### Version 7.0.4.0
- Verified compatibility with Chartboost SDK 7.0.4.

#### Version 7.0.3.0
- Verified compatibility with Chartboost SDK 7.0.3.

#### Version 7.0.2.0
- Verified compatibility with Chartboost SDK 7.0.2.
- Added support for two new Chartboost error codes.

#### Version 7.0.1.0
- Verified compatibility with Chartboost SDK 7.0.1.

#### Version 7.0.0.0
- Verified compatibility with Chartboost SDK 7.0.0.

#### Version 6.6.3.0
- Verified compatibility with Chartboost SDK 6.6.3.
- Removed the support for 'armv7s' architecture.
- Fixed a bug where publishers faced a compilation issue in Swift when importing
  `ChartboostAdapter.framework` as a module which was importing non-modular
  Chartboost SDK.

#### Version 6.6.2.0
- Verified compatibility with Chartboost SDK 6.6.2.

#### Version 6.6.1.0
- Verified compatibility with Chartboost SDK 6.6.1.

#### Version 6.6.0.0
- Verified compatibility with Chartboost SDK 6.6.0.

#### Version 6.5.2.1
- Enabled bitcode support.
- Now distributing Chartboost adapter as a framework.
- To import `ChartboostAdapter.framework` in your project, make sure to set
  `Allow Non-modular Includes in Framework Modules` to `YES` under Build
  Settings of your target.

#### Version 6.5.2.0
- Changed the version naming system to
  [Chartboost SDK version].[adapter patch version].
- Updated the minimum required Chartboost SDK to v6.5.1.
- Updated the minimum required Google Mobile Ads SDK to v7.10.1.
- Fixed a bug to support multiple Chartboost ad locations.
- Apps now get the `interstitialWillDismissScreen:` callback when the
  interstitial ad is about to dismiss.
- Apps now get the `rewardBasedVideoAdDidOpen:` callback when a reward-based
  video ad is opened.

#### Version 1.1.0
- Removed Chartboost Ad Location from Chartboost extras. Ad Location is now
specified in the AdMob console when configuring Chartboost for mediation.

#### Version 1.0.0
- Initial release. Supports reward-based video ads and interstitial ads.
