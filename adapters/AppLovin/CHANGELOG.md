## AppLovin iOS Mediation Adapter Changelog

#### Next Version
- Removed calls to the deprecated `willDismissFullScreenView` mediation ad event delegate callback.
- Added an initialization check during signal collection to return an error if the AppLovin SDK is not initialized.
- Fixed an issue where repeated ad load callbacks from the AppLovin SDK could overwrite the ad event delegate with `nil`.
- Updated waterfall banner ad view sizing to use the closest matched ad size instead of the requested ad size.

#### [Version 13.7.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.7.1.0.zip)
- Verified compatibility with AppLovin SDK 13.7.1.

Built and tested with:
- Google Mobile Ads SDK version 13.13.0.
- AppLovin SDK version 13.7.1.

#### [Version 13.7.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.7.0.0.zip)
- Verified compatibility with AppLovin SDK 13.7.0.

Built and tested with:
- Google Mobile Ads SDK version 13.12.0.
- AppLovin SDK version 13.7.0.

#### [Version 13.6.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.6.4.0.zip)
- Verified compatibility with AppLovin SDK 13.6.4.
- Migrated the adapter to Swift.
- Updated the adapter to use the new mediation API for waterfall banner and
  interstitial ad formats.

Built and tested with:
- Google Mobile Ads SDK version 13.8.0.
- AppLovin SDK version 13.6.4.

#### [Version 13.6.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.6.3.0.zip)
- Verified compatibility with AppLovin SDK 13.6.3.
- Update the minimum iOS version to relax Google Mobile Ads SDK dependency to allow minor versions.
- Added new adapter API implementation for waterfall banner and interstitial ad formats.
- Filter age-restricted requests for AppLovin SDK when new `ageRestrictedTreatment` is set to `GADAgeRestrictedTreatmentChild`.

Built and tested with:
- Google Mobile Ads SDK version 13.4.0.
- AppLovin SDK version 13.6.3.

#### [Version 13.6.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.6.2.0.zip)
- Verified compatibility with AppLovin SDK 13.6.2.

Built and tested with:
- Google Mobile Ads SDK version 13.2.0.
- AppLovin SDK version 13.6.2.

#### [Version 13.6.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.6.1.0.zip)
- Verified compatibility with AppLovin SDK 13.6.1.

Built and tested with:
- Google Mobile Ads SDK version 13.1.0.
- AppLovin SDK version 13.6.1.

#### [Version 13.6.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.6.0.0.zip)
- Verified compatibility with AppLovin SDK 13.6.0.

Built and tested with:
- Google Mobile Ads SDK version 13.0.0.
- AppLovin SDK version 13.6.0.

#### [Version 13.5.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.5.1.0.zip)
- Verified compatibility with AppLovin SDK 13.5.1.
- Added waterfall support for app open ad format.
- Updated the minimum iOS version to `13.0`.

Built and tested with:
- Google Mobile Ads SDK version 13.0.0.
- AppLovin SDK version 13.5.1.

#### [Version 13.5.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.5.0.0.zip)
- Verified compatibility with AppLovin SDK 13.5.0.

Built and tested with:
- Google Mobile Ads SDK version 12.12.0.
- AppLovin SDK version 13.5.0.

#### [Version 13.4.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.4.0.0.zip)
- Verified compatibility with AppLovin SDK 13.4.0.
- Removed support for the Medium Rectangle (300x250) ad size for banner ad formats.

Built and tested with:
- Google Mobile Ads SDK version 12.11.0.
- AppLovin SDK version 13.4.0.

#### [Version 13.3.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.3.1.0.zip)
- Verified compatibility with AppLovin SDK 13.3.1.

Built and tested with:
- Google Mobile Ads SDK version 12.6.0.
- AppLovin SDK version 13.3.1.

#### [Version 13.3.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.3.0.0.zip)
- Verified compatibility with AppLovin SDK 13.3.0.

Built and tested with:
- Google Mobile Ads SDK version 12.5.0.
- AppLovin SDK version 13.3.0.

#### [Version 13.2.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.2.0.0.zip)
- Rewards are now granted upon completion of rewarded video ads.
- Enabled `-fobjc-arc` and `-fstack-protector-all` flags.
- Verified compatibility with AppLovin SDK 13.2.0.

Built and tested with:
- Google Mobile Ads SDK version 12.2.0.
- AppLovin SDK version 13.2.0.

#### [Version 13.1.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.1.0.1.zip)
- Now requires Google Mobile Ads SDK version 12.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 12.0.0.
- AppLovin SDK version 13.1.0.

#### [Version 13.1.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.1.0.0.zip)
- Verified compatibility with AppLovin SDK 13.1.0.

Built and tested with:
- Google Mobile Ads SDK version 11.13.0.
- AppLovin SDK version 13.1.0.

#### [Version 13.0.1.1](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.0.1.1.zip)
- Replaced the deprecated AppLovin SDK's initialization and bid token collection APIs with its new APIs.
- Prevented multiple initializations of AppLovin SDK when multiple AppLovin SDK keys are provided.
- Deprecated the `muteAudio` property, use `GADMobileAds.sharedInstance.applicationMuted` instead.
- Enabled loading of a second ad for an ad unit after the first ad for that ad unit has loaded even if the first ad hasn't been shown yet.

Built and tested with:
- Google Mobile Ads SDK version 11.13.0.
- AppLovin SDK version 13.0.1.

#### [Version 13.0.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.0.1.0.zip)
- Verified compatibility with AppLovin SDK 13.0.1.

Built and tested with:
- Google Mobile Ads SDK version 11.11.0.
- AppLovin SDK version 13.0.1.

#### [Version 13.0.0.2](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.0.0.2.zip)
- Updated `CFBundleShortVersionString` to have three components instead of four.

Built and tested with:
- Google Mobile Ads SDK version 11.10.0.
- AppLovin SDK version 13.0.0.

#### [Version 13.0.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.0.0.1.zip)
- Disabled AppLovin mediation automatically for apps that declare either of the
following settings with the Google Mobile Ads SDK:
  * [Child-directed setting](https://developers.google.com/admob/ios/targeting#child-directed_setting)
  * [Users under the age of consent](https://developers.google.com/admob/ios/targeting#users_under_the_age_of_consent)

Built and tested with:
- Google Mobile Ads SDK version 11.10.0.
- AppLovin SDK version 13.0.0.

#### [Version 13.0.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-13.0.0.0.zip)
- Verified compatibility with AppLovin SDK 13.0.0.

Built and tested with:
- Google Mobile Ads SDK version 11.10.0.
- AppLovin SDK version 13.0.0.

#### [Version 12.6.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.6.1.0.zip)
- Verified compatibility with AppLovin SDK 12.6.1.

Built and tested with:
- Google Mobile Ads SDK version 11.8.0.
- AppLovin SDK version 12.6.1.

#### [Version 12.6.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.6.0.0.zip)
- Verified compatibility with AppLovin SDK 12.6.0.

Built and tested with:
- Google Mobile Ads SDK version 11.7.0.
- AppLovin SDK version 12.6.0.

#### [Version 12.5.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.5.0.0.zip)
- Verified compatibility with AppLovin SDK 12.5.0.

Built and tested with:
- Google Mobile Ads SDK version 11.5.0.
- AppLovin SDK version 12.5.0.

#### [Version 12.4.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.4.2.0.zip)
- Verified compatibility with AppLovin SDK 12.4.2.

Built and tested with:
- Google Mobile Ads SDK version 11.4.0.
- AppLovin SDK version 12.4.2.

#### [Version 12.4.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.4.1.0.zip)
- Verified compatibility with AppLovin SDK 12.4.1.

Built and tested with:
- Google Mobile Ads SDK version 11.3.0.
- AppLovin SDK version 12.4.1.

#### [Version 12.4.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.4.0.0.zip)
- Verified compatibility with AppLovin SDK 12.4.0.

Built and tested with:
- Google Mobile Ads SDK version 11.2.0.
- AppLovin SDK version 12.4.0.

#### [Version 12.3.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.3.0.0.zip)
- Verified compatibility with AppLovin SDK 12.3.0.

Built and tested with:
- Google Mobile Ads SDK version 11.2.0.
- AppLovin SDK version 12.3.0.

#### [Version 12.2.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.2.1.0.zip)
- Verified compatibility with AppLovin SDK 12.2.1.
- Now requires minimum iOS version 12.0.
- Now requires Google Mobile Ads SDK version 11.0 or higher.
- Included `Info.plist` in the frameworks within `AppLovinAdapter.xcframework`.

Built and tested with:
- Google Mobile Ads SDK version 11.0.1.
- AppLovin SDK version 12.2.1.

#### [Version 12.1.0.1](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.1.0.1.zip)
- Added the possibility to load an interstitial or rewarded ad right after
requesting to show them if the server parameters are enabled.

Built and tested with:
- Google Mobile Ads SDK version 10.14.0.
- AppLovin SDK version 12.1.0.

#### [Version 12.1.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-12.1.0.0.zip)
- Verified compatibility with AppLovin SDK 12.1.0.
- Removed the deprecated `willBackgroundApplication` delegate method from the interstitial ad implementation.

Built and tested with:
- Google Mobile Ads SDK version 10.14.0.
- AppLovin SDK version 12.1.0.

#### [Version 11.11.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.11.4.0.zip)
- Verified compatibility with AppLovin SDK 11.11.4.
- Adapter no longer checks for the AppLovin SDK key from the `Info.plist` file.

Built and tested with:
- Google Mobile Ads SDK version 10.12.0.
- AppLovin SDK version 11.11.4.

#### [Version 11.11.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.11.3.0.zip)
- Verified compatibility with AppLovin SDK 11.11.3.

Built and tested with:
- Google Mobile Ads SDK version 10.9.0.
- AppLovin SDK version 11.11.3.

#### [Version 11.11.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.11.2.0.zip)
- Verified compatibility with AppLovin SDK 11.11.2.

Built and tested with:
- Google Mobile Ads SDK version 10.9.0.
- AppLovin SDK version 11.11.2.

#### [Version 11.10.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.10.1.0.zip)
- Verified compatibility with AppLovin SDK 11.10.1.
- Removed support of the `armv7` architecture.
- Now requires minimum iOS version 11.0.
- Now requires Google Mobile Ads SDK version 10.4.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 10.5.0.
- AppLovin SDK version 11.10.1.

#### [Version 11.9.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.9.0.0.zip)
- Verified compatibility with AppLovin SDK 11.9.0.

Built and tested with:
- Google Mobile Ads SDK version 10.3.0.
- AppLovin SDK version 11.9.0.

#### [Version 11.8.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.8.2.0.zip)
- Verified compatibility with AppLovin SDK 11.8.2.
- Added watermark support for bidding ads.
- Added support for MREC size banner ads.

Built and tested with:
- Google Mobile Ads SDK version 10.2.0.
- AppLovin SDK version 11.8.2.

#### [Version 11.8.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.8.0.0.zip)
- Verified compatibility with AppLovin SDK 11.8.0.

Built and tested with:
- Google Mobile Ads SDK version 10.1.0.
- AppLovin SDK version 11.8.0.

#### [Version 11.7.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.7.1.0.zip)
- Verified compatibility with AppLovin SDK 11.7.1.
- Fixed an issue that bidding rewarded ads fail to load if Zone ID is missing.

Built and tested with:
- Google Mobile Ads SDK version 10.0.0.
- AppLovin SDK version 11.7.1.

#### [Version 11.7.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.7.0.0.zip)
- Verified compatibility with AppLovin SDK 11.7.0.
- Now requires Google Mobile Ads SDK version 10.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 10.0.0.
- AppLovin SDK version 11.7.0.

#### [Version 11.6.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.6.1.0.zip)
- Verified compatibility with AppLovin SDK 11.6.1.

Built and tested with:
- Google Mobile Ads SDK version 9.14.0.
- AppLovin SDK version 11.6.1.

#### [Version 11.6.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.6.0.0.zip)
- Verified compatibility with AppLovin SDK 11.6.0.

Built and tested with:
- Google Mobile Ads SDK version 9.13.0.
- AppLovin SDK version 11.6.0.

#### [Version 11.5.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.5.5.0.zip)
- Verified compatibility with AppLovin SDK 11.5.5.

Built and tested with:
- Google Mobile Ads SDK version 9.13.0.
- AppLovin SDK version 11.5.5.

#### [Version 11.5.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.5.4.0.zip)
- Verified compatibility with AppLovin SDK 11.5.4.

Built and tested with:
- Google Mobile Ads SDK version 9.12.0.
- AppLovin SDK version 11.5.4.

#### [Version 11.5.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.5.3.0.zip)
- Verified compatibility with AppLovin SDK 11.5.3.

Built and tested with:
- Google Mobile Ads SDK version 9.11.0.
- AppLovin SDK version 11.5.3.

#### [Version 11.5.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.5.2.0.zip)
- Verified compatibility with AppLovin SDK 11.5.2.

Built and tested with:
- Google Mobile Ads SDK version 9.11.0.
- AppLovin SDK version 11.5.2.

#### [Version 11.5.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.5.1.0.zip)
- Verified compatibility with AppLovin SDK 11.5.1.

Built and tested with:
- Google Mobile Ads SDK version 9.11.0.
- AppLovin SDK version 11.5.1.

#### [Version 11.4.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.4.4.0.zip)
- Verified compatibility with AppLovin SDK 11.4.4.
- Updated the adapter to use the `didRewardUser` API.
- Now requires Google Mobile Ads SDK version 9.8.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 9.11.0.
- AppLovin SDK version 11.4.4.

#### [Version 11.4.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.4.3.0.zip)
- Verified compatibility with AppLovin SDK 11.4.3.

Built and tested with:
- Google Mobile Ads SDK version 9.6.0.
- AppLovin SDK version 11.4.3.

#### [Version 11.4.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.4.2.0.zip)
- Verified compatibility with AppLovin SDK 11.4.2.

Built and tested with:
- Google Mobile Ads SDK version 9.5.0.
- AppLovin SDK version 11.4.2.

#### [Version 11.4.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.4.1.0.zip)
- Verified compatibility with AppLovin SDK 11.4.1.

Built and tested with:
- Google Mobile Ads SDK version 9.5.0.
- AppLovin SDK version 11.4.1.

#### [Version 11.4.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.4.0.0.zip)
- Verified compatibility with AppLovin SDK 11.4.0.

Built and tested with:
- Google Mobile Ads SDK version 9.5.0.
- AppLovin SDK version 11.4.0.

#### [Version 11.3.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.3.3.0.zip)
- Verified compatibility with AppLovin SDK 11.3.3.

Built and tested with:
- Google Mobile Ads SDK version 9.3.0.
- AppLovin SDK version 11.3.3.

#### [Version 11.3.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.3.2.0.zip)
- Verified compatibility with AppLovin SDK 11.3.2.

Built and tested with:
- Google Mobile Ads SDK version 9.2.0.
- AppLovin SDK version 11.3.2.

#### [Version 11.3.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.3.1.0.zip)
- Verified compatibility with AppLovin SDK 11.3.1.

Built and tested with:
- Google Mobile Ads SDK version 9.1.0.
- AppLovin SDK version 11.3.1.

#### [Version 11.3.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.3.0.0.zip)
- Verified compatibility with AppLovin SDK 11.3.0.

Built and tested with:
- Google Mobile Ads SDK version 9.1.0.
- AppLovin SDK version 11.3.0.

#### [Version 11.2.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.2.1.0.zip)
- Verified compatibility with AppLovin SDK 11.2.1.

Built and tested with:
- Google Mobile Ads SDK version 9.1.0.
- AppLovin SDK version 11.2.1.

#### [Version 11.2.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.2.0.0.zip)
- Verified compatibility with AppLovin SDK 11.2.0.

Built and tested with:
- Google Mobile Ads SDK version 9.1.0.
- AppLovin SDK version 11.2.0.

#### [Version 11.1.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.1.2.0.zip)
- Verified compatibility with AppLovin SDK 11.1.2.

Built and tested with:
- Google Mobile Ads SDK version 9.0.0.
- AppLovin SDK version 11.1.2.

#### [Version 11.1.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.1.1.0.zip)
- Verified compatibility with AppLovin SDK 11.1.1.

Built and tested with:
- Google Mobile Ads SDK version 9.0.0.
- AppLovin SDK version 11.1.1.

#### [Version 11.1.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.1.0.0.zip)
- Verified compatibility with AppLovin SDK 11.1.0.
- Verified compatibility with Google Mobile Ads SDK version 9.0.0.
- Now requires Google Mobile Ads SDK version 9.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 9.0.0.
- AppLovin SDK version 11.1.0.

#### [Version 11.0.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-11.0.0.0.zip)
- Verified compatibility with AppLovin SDK 11.0.0.

Built and tested with:
- Google Mobile Ads SDK version 8.13.0.
- AppLovin SDK version 11.0.0.

#### [Version 10.3.7.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.3.7.0.zip)
- Verified compatibility with AppLovin SDK 10.3.7.

Built and tested with:
- Google Mobile Ads SDK version 8.12.0.
- AppLovin SDK version 10.3.7.

#### [Version 10.3.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.3.6.0.zip)
- Verified compatibility with AppLovin SDK 10.3.6.
- Now requires minimum iOS version 10.0.

Built and tested with:
- Google Mobile Ads SDK version 8.11.0.
- AppLovin SDK version 10.3.6.

#### [Version 10.3.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.3.5.0.zip)
- Verified compatibility with AppLovin SDK 10.3.5.

Built and tested with:
- Google Mobile Ads SDK version 8.9.0.
- AppLovin SDK version 10.3.5.

#### [Version 10.3.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.3.4.0.zip)
- Verified compatibility with AppLovin SDK 10.3.4.

Built and tested with:
- Google Mobile Ads SDK version 8.8.0.
- AppLovin SDK version 10.3.4.

#### [Version 10.3.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.3.3.0.zip)
- Verified compatibility with AppLovin SDK 10.3.3.
- The adapter will now attempt to initialize the AppLovin SDK before requesting ads.

Built and tested with:
- Google Mobile Ads SDK version 8.7.0.
- AppLovin SDK version 10.3.3.

#### [Version 10.3.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.3.2.0.zip)
- Verified compatibility with AppLovin SDK 10.3.2.

Built and tested with:
- Google Mobile Ads SDK version 8.6.0.
- AppLovin SDK version 10.3.2.

#### [Version 10.3.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.3.0.0.zip)
- Verified compatibility with AppLovin SDK 10.3.0.

Built and tested with:
- Google Mobile Ads SDK version 8.5.0.
- AppLovin SDK version 10.3.0.

#### [Version 10.2.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.2.1.0.zip)
- Verified compatibility with AppLovin SDK 10.2.1.
- Relaxed dependency to Google Mobile Ads SDK version 8.0.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 8.4.0.
- AppLovin SDK version 10.2.1.

#### [Version 10.2.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.2.0.0.zip)
- Verified compatibility with AppLovin SDK 10.2.0.
- Now requires Google Mobile Ads SDK version 8.4.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 8.4.0.
- AppLovin SDK version 10.2.0.

#### [Version 10.1.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.1.1.0.zip)
- Verified compatibility with AppLovin SDK 10.1.1.

Built and tested with:
- Google Mobile Ads SDK version 8.3.0.
- AppLovin SDK version 10.1.1.

#### [Version 10.1.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.1.0.0.zip)
- Verified compatibility with AppLovin SDK 10.1.0.
- Now requires Google Mobile Ads SDK version 8.3.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 8.3.0.
- AppLovin SDK version 10.1.0.

#### [Version 10.0.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.0.1.0.zip)
- Verified compatibility with AppLovin SDK 10.0.1.
- Now requires Google Mobile Ads SDK version 8.2.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 8.2.0.
- AppLovin SDK version 10.0.1.

#### [Version 10.0.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-10.0.0.0.zip)
- Verified compatibility with AppLovin SDK 10.0.0.
- Now requires Google Mobile Ads SDK version 8.1.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 8.1.0.
- AppLovin SDK version 10.0.0.

#### [Version 6.15.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.15.2.0.zip)
- Verified compatibility with AppLovin SDK 6.15.2.
- Now requires Google Mobile Ads SDK version 8.0.0 or higher.
- Updated the adapter to use the `.xcframework` format.

Built and tested with:
- Google Mobile Ads SDK version 8.0.0.
- AppLovin SDK version 6.15.2.

#### [Version 6.15.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.15.1.0.zip)
- Verified compatibility with AppLovin SDK 6.15.1.

Built and tested with:
- Google Mobile Ads SDK version 7.69.0.
- AppLovin SDK version 6.15.1.

#### [Version 6.15.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.15.0.0.zip)
- Verified compatibility with AppLovin SDK 6.15.0.

Built and tested with:
- Google Mobile Ads SDK version 7.69.0.
- AppLovin SDK version 6.15.0.

#### [Version 6.14.11.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.11.0.zip)
- Verified compatibility with AppLovin SDK 6.14.11.

Built and tested with:
- Google Mobile Ads SDK version 7.69.0.
- AppLovin SDK version 6.14.11.

#### [Version 6.14.10.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.10.0.zip)
- Verified compatibility with AppLovin SDK 6.14.10.
- Now requires Google Mobile Ads SDK version 7.69.0 or higher.
- Added the `GADMediationAdapterAppLovin.SDKSettings` property. Publishers may now configure AppLovin SDK settings through this API.

Built and tested with:
- Google Mobile Ads SDK version 7.69.0.
- AppLovin SDK version 6.14.10.

#### [Version 6.14.9.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.9.0.zip)
- Verified compatibility with AppLovin SDK 6.14.9.

Built and tested with:
- Google Mobile Ads SDK version 7.68.0.
- AppLovin SDK version 6.14.9.

#### [Version 6.14.8.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.8.0.zip)
- Verified compatibility with AppLovin SDK 6.14.8.

Built and tested with:
- Google Mobile Ads SDK version 7.68.0.
- AppLovin SDK version 6.14.8.

#### [Version 6.14.7.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.7.0.zip)
- Verified compatibility with AppLovin SDK 6.14.7.
- Now requires Google Mobile Ads SDK version 7.68.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 7.68.0.
- AppLovin SDK version 6.14.7.

#### [Version 6.14.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.6.0.zip)
- Verified compatibility with AppLovin SDK 6.14.6.
- Now requires Google Mobile Ads SDK version 7.67.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 7.67.0.
- AppLovin SDK version 6.14.6.

#### [Version 6.14.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.5.0.zip)
- Verified compatibility with AppLovin SDK 6.14.5.

Built and tested with:
- Google Mobile Ads SDK version 7.66.0.
- AppLovin SDK version 6.14.5.

#### [Version 6.14.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.4.0.zip)
- Verified compatibility with AppLovin SDK 6.14.4.
- Now requires Google Mobile Ads SDK version 7.66.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 7.66.0.
- AppLovin SDK version 6.14.4.

#### [Version 6.14.3.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.2.0.zip)
- Verified compatibility with AppLovin SDK 6.14.3.

Built and tested with:
- Google Mobile Ads SDK version 7.65.0.
- AppLovin SDK version 6.14.3.

#### [Version 6.14.2.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.14.2.0.zip)
- Verified compatibility with AppLovin SDK 6.14.2.

Built and tested with:
- Google Mobile Ads SDK version 7.65.0.
- AppLovin SDK version 6.14.2.

#### [Version 6.13.4.1](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.13.4.1.zip)
- Now requires Google Mobile Ads SDK version 7.65.0 or higher.
- Removed support for 300x250 medium rectangle ads and native ads.

Built and tested with:
- Google Mobile Ads SDK version 7.65.0.
- AppLovin SDK version 6.13.4.

#### [Version 6.13.4.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.13.4.0.zip)
- Verified compatibility with AppLovin SDK 6.13.4.

Built and tested with:
- Google Mobile Ads SDK version 7.64.0.
- AppLovin SDK version 6.13.4.

#### [Version 6.13.1.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.13.1.0.zip)
- Verified compatibility with AppLovin SDK 6.13.1.
- Now requires Google Mobile Ads SDK version 7.64.0 or higher.
- Removed 728x90 as a supported format for iPhone devices.

Built and tested with:
- Google Mobile Ads SDK version 7.64.0.
- AppLovin SDK version 6.13.1.

#### [Version 6.13.0.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.13.0.0.zip)
- Verified compatibility with AppLovin SDK 6.13.0.
- Now requires Google Mobile Ads SDK version 7.61.0 or higher.
- Removed 728x90 as a supported format for iPhone devices.

Built and tested with:
- Google Mobile Ads SDK version 7.61.0.
- AppLovin SDK version 6.13.0.

#### [Version 6.12.8.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.12.8.0.zip)
- Verified compatibility with AppLovin SDK 6.12.8.

Built and tested with:
- Google Mobile Ads SDK version 7.60.0.
- AppLovin SDK version 6.12.8.

#### [Version 6.12.7.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.12.7.0.zip)
- Verified compatibility with AppLovin SDK 6.12.7.
- Now requires Google Mobile Ads SDK version 7.60.0 or higher.

Built and tested with:
- Google Mobile Ads SDK version 7.60.0.
- AppLovin SDK version 6.12.7.

#### [Version 6.12.6.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.12.6.0.zip)
- Verified compatibility with AppLovin SDK 6.12.6.

Built and tested with:
- Google Mobile Ads SDK version 7.59.0.
- AppLovin SDK version 6.12.6.

#### [Version 6.12.5.0](https://dl.google.com/googleadmobadssdk/mediation/ios/applovin/AppLovinAdapter-6.12.5.0.zip)
- Verified compatibility with AppLovin SDK 6.12.5.
- Updated the minimum required Google Mobile Ads SDK version to 7.59.0.

Built and tested with:
- Google Mobile Ads SDK version 7.59.0.
- AppLovin SDK version 6.12.5.

#### Version 6.12.4.0
- Verified compatibility with AppLovin SDK 6.12.4.

Built and tested with:
- Google Mobile Ads SDK version 7.58.0.
- AppLovin SDK version 6.12.4.

#### Version 6.12.3.0
- Verified compatibility with AppLovin SDK 6.12.3.

Built and tested with:
- Google Mobile Ads SDK version 7.58.0.
- AppLovin SDK version 6.12.3.

#### Version 6.12.2.0
- Verified compatibility with AppLovin SDK 6.12.2.

Built and tested with:
- Google Mobile Ads SDK version 7.58.0.
- AppLovin SDK version 6.12.2.

#### Version 6.12.1.0
- Verified compatibility with AppLovin SDK 6.12.1.

Built and tested with:
- Google Mobile Ads SDK version 7.58.0.
- AppLovin SDK version 6.12.1.

#### Version 6.12.0.0
- Verified compatibility with AppLovin SDK 6.12.0.
- Added standardized adapter error codes and messages.

Built and tested with:
- Google Mobile Ads SDK version 7.58.0.
- AppLovin SDK version 6.12.0.

#### Version 6.11.5.0
- Verified compatibility with AppLovin SDK 6.11.5.
- Removed support for the i386 architecture.

Built and tested with:
- Google Mobile Ads SDK version 7.56.0.
- AppLovin SDK version 6.11.5.

#### Version 6.11.4.0
- Verified compatibility with AppLovin SDK 6.11.4.

Built and tested with:
- Google Mobile Ads SDK version 7.55.1.
- AppLovin SDK version 6.11.4.

#### Version 6.11.3.0
- Verified compatibility with AppLovin SDK 6.11.3.

Built and tested with:
- Google Mobile Ads SDK version 7.55.0.
- AppLovin SDK version 6.11.3.

#### Version 6.11.1.0
- Verified compatibility with AppLovin SDK 6.11.1.
- Fixed an issue that caused native ads to fail to load.

Built and tested with:
- Google Mobile Ads SDK version 7.53.1.
- AppLovin SDK version 6.11.1.

#### Version 6.10.1.0
- Verified compatibility with AppLovin SDK 6.10.1.

Built and tested with:
- Google Mobile Ads SDK version 7.52.0.
- AppLovin SDK version 6.10.1.

#### Version 6.9.5.0
- Verified compatibility with AppLovin SDK 6.9.5.

Built and tested with:
- Google Mobile Ads SDK version 7.50.0.
- AppLovin SDK version 6.9.5.

#### Version 6.9.4.0
- Verified compatibility with AppLovin SDK 6.9.4.
- Fix RTB rewarded videos not being able to show even if loaded.
- Fix adapter disallowing future ad loads of a previously-loaded zone that has been timed out by AdMob or not shown by the publisher.
- Fix native ads not working when passing SDK key from server.
- Validate SDK key from server, then fallback to Info.plist if server’s SDK key is invalid (e.g. in case of placeholder values being sent down).
- Validate custom zone IDs from server (e.g. in case of placeholder values being sent down).
- Remove placements API.

Built and tested with:
- Google Mobile Ads SDK version 7.50.0.
- AppLovin SDK version 6.9.4.

#### Version 6.8.0.0
- Verified compatibility with AppLovin SDK 6.8.0.
- Removed support for Native App Install ad requests. Apps must use the Unified Native Ads API to request native ads.
- Now requires Google Mobile Ads SDK version 7.46.0 or higher.

#### Version 6.6.1.0
- Verified compatibility with AppLovin SDK 6.6.1.
- Fixed a crash caused by calling a completionHandler on a nil object.
- Updated the adapter to handle multiple interstitial requests.
- Added support for flexible banner ad sizes.

#### Version 6.3.0.0
- Verified compatibility with AppLovin SDK 6.3.0.
- Updated the adapter to use the new rewarded API.
- Now requires Google Mobile Ads SDK version 7.41.0 or higher.

#### Version 6.2.0.0
- Verified compatibility with AppLovin SDK 6.2.0.

#### Version 6.1.4.0
- Verified compatibility with AppLovin SDK 6.1.4.

#### Version 5.1.2.0
- Verified compatibility with AppLovin SDK 5.1.2.

#### Version 5.1.1.0
- Verified compatibility with AppLovin SDK 5.1.1.

#### Version 5.1.0.0
- Verified compatibility with AppLovin SDK 5.1.0.

#### Version 5.0.2.0
- Verified compatibility with AppLovin SDK 5.0.2.

#### Version 5.0.1.1
- Add support for native ads.
- Set AdMob as mediation provider on the AppLovin SDK.

#### Version 5.0.1.0
- Verified compatibility with Applovin SDK 5.0.1.

#### Version 4.8.4.0
- Verified compatibility with Applovin SDK 4.8.4.

#### Version 4.8.3.0
- Add support for zones and smart banners.

#### Version 4.7.0.0
- Verified compatibility with AppLovin SDK 4.7.0.

#### Version 4.6.1.0
- Verified compatibility with AppLovin SDK 4.6.1.

#### Version 4.6.0.0
- Verified compatibility with AppLovin SDK 4.6.0.

#### Version 4.5.1.0
- Verified compatibility with AppLovin SDK 4.5.1.

#### Version 4.4.1.1
- Added support for banner ads.

#### Version 4.4.1.0
- Verified compatibility with AppLovin SDK 4.4.1.

#### Version 4.3.1.0
- Added support for interstitial ads.

#### Earlier versions
- Added support for rewarded video ads.
