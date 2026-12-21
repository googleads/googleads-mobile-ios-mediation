// Copyright 2020 Google LLC.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

#import <Foundation/Foundation.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

typedef NS_ENUM(NSInteger, GADMAdapterUnityErrorCode) {
  /// Invalid server parameters.
  GADMAdapterUnityErrorInvalidServerParameters = 101,
  /// Device not supported by UnityAds.
  GADMAdapterUnityErrorDeviceNotSupported = 102,
  /// UnityAds finished presenting with error state kUnityAdsFinishStateError.
  GADMAdapterUnityErrorFinish = 103,
  /// The Unity ad object is nil after calling its initializer.
  GADMAdapterUnityErrorAdObjectNil = 104,
  /// Failed to show Unity Ads due to ad not ready.
  GADMAdapterUnityErrorShowAdNotReady = 105,

  /// UnityAds called a placement changed callback with placement state
  /// kUnityAdsPlacementStateNoFill.
  ///
  /// Not logged anymore since we directly log Unity SDK's error code. But, still left as a comment
  /// for reference.
  // GADMAdapterUnityErrorPlacementStateNoFill = 106,

  /// UnityAds called a placement changed callback with placement state
  /// kUnityAdsPlacementStateDisabled.
  GADMAdapterUnityErrorPlacementStateDisabled = 107,
  /// An ad was already loaded for this placement. UnityAds SDK does not support loading multiple
  /// ads for the same placement.
  GADMAdapterUnityErrorAdAlreadyLoaded = 108,
  /// Banner size mismatch.
  GADMAdapterUnityErrorSizeMismatch = 109,
  /// UnityAds returned an initialization error
  GADMAdapterUnityErrorAdInitializationFailure __deprecated_msg(
      "This error code is no longer used. Initialization failures now report the Unity Ads "
      "SDK's error code in the \"com.google.mediation.unitySDK\" error domain.") = 110,
  /// Unsupported ad format.
  GADMAdapterUnityErrorAdUnsupportedAdFormat = 111,
  /// UnityAds returned a null or empty bidding token.
  GADMAdapterUnityErrorEmptyBiddingToken = 112,
  /// Invalid ad configuration for loading an ad, for example a missing placement ID.
  GADMAdapterUnityErrorInvalidAdConfiguration = 201
};

/// Represents the result of a consent check for advertising purposes.
typedef NS_ENUM(NSInteger, GADMAdapterUnityConsentResult) {
  /// The consent status could not be determined, or consent does not apply.
  GADMAdapterUnityConsentResultUnknown,
  /// The user has explicitly consented.
  GADMAdapterUnityConsentResultTrue,
  /// The user has explicitly declined consent.
  GADMAdapterUnityConsentResultFalse
};

/// The Unity Ads adapter. The class is implemented in Swift (`@objc(GADMediationAdapterUnity)`);
/// this declaration keeps `testMode` available to Objective-C and Swift apps that import the
/// adapter header.
@interface GADMediationAdapterUnity : NSObject <GADRTBAdapter>

/// Indicates whether UnityAds SDK should be initialized in test mode.
/// Must be set prior to initializing the Google Mobile Ads SDK.
@property(class, nonatomic, assign) BOOL testMode;

@end
