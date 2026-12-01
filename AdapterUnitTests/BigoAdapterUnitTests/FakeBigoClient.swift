// Copyright 2025 Google LLC.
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

import BigoADS
import GoogleMobileAds
import UIKit

@testable import BigoAdapter

final class FakeBigoClient: NSObject, BigoClient {

  var shouldAdLoadSucceed: Bool = true
  var shouldAdShowSucceed: Bool = true

  var bigoConsentOptionsCOPPA: Bool?

  private(set) var applicationId: String?
  var testMode: Bool?

  /// When true, `initialize` invokes its completion on a background queue.
  var invokeInitializeCompletionOffMainThread: Bool = false

  enum LoadType {
    case waterfall
    case rtb
  }

  /// The type of the last ad load request.
  private(set) var lastLoadType: LoadType?

  /// The slot ID of the last ad load.
  var lastLoadSlotId: String?
  func initialize(
    with applicationId: String,
    testMode: Bool,
    completion: @escaping () -> Void
  ) {
    self.applicationId = applicationId
    self.testMode = testMode
    if invokeInitializeCompletionOffMainThread {
      nonisolated(unsafe) let completion = completion
      DispatchQueue.global().async {
        completion()
      }
    } else {
      completion()
    }
  }

  func isInitialized() -> Bool {
    return applicationId != nil
  }

  func getBidderToken() -> String? {
    return "token"
  }

  func loadRTBInterstitialAd(
    for slotId: String,
    bidPayLoad: String,
    watermark: Data,
    delegate: any BigoInterstitialAdLoaderDelegate
  ) {
    lastLoadType = .rtb
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onInterstitialAdLoaded(BigoInterstitialAd())
    } else {
      delegate.onInterstitialAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func loadInterstitialAd(for slotId: String, delegate: any BigoInterstitialAdLoaderDelegate) {
    lastLoadType = .waterfall
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onInterstitialAdLoaded(BigoInterstitialAd())
    } else {
      delegate.onInterstitialAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func presentInterstitialAd(
    _ ad: BigoInterstitialAd, viewController: UIViewController,
    interactionDelegate: BigoAdInteractionDelegate
  ) {
    if shouldAdShowSucceed {
      interactionDelegate.onAdOpened?(ad)
      interactionDelegate.onAdImpression?(ad)
      interactionDelegate.onAdClicked?(ad)
      interactionDelegate.onAdClosed?(ad)
    } else {
      interactionDelegate.onAd?(
        ad,
        error: BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to show."))
    }
  }

  func loadRTBRewardVideoAd(
    for slotId: String,
    bidPayLoad: String,
    watermark: Data,
    delegate: any BigoRewardVideoAdLoaderDelegate
  ) {
    lastLoadType = .rtb
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onRewardVideoAdLoaded(BigoRewardVideoAd())
    } else {
      delegate.onRewardVideoAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func loadRewardVideoAd(for slotId: String, delegate: any BigoRewardVideoAdLoaderDelegate) {
    lastLoadType = .waterfall
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onRewardVideoAdLoaded(BigoRewardVideoAd())
    } else {
      delegate.onRewardVideoAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func presentRewardVideoAd(
    _ ad: BigoRewardVideoAd,
    viewController: UIViewController,
    interactionDelegate: any BigoRewardVideoAdInteractionDelegate
  ) {
    if shouldAdShowSucceed {
      interactionDelegate.onAdOpened?(ad)
      interactionDelegate.onAdImpression?(ad)
      interactionDelegate.onAdClicked?(ad)
      interactionDelegate.onAdClosed?(ad)
      interactionDelegate.onAdRewarded?(ad)
    } else {
      interactionDelegate.onAd?(
        ad,
        error: BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to show."))
    }
  }

  func loadRTBSplashAd(
    for slotId: String,
    bidPayLoad: String,
    watermark: Data,
    delegate: any BigoSplashAdLoaderDelegate
  ) {
    lastLoadType = .rtb
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onSplashAdLoaded(BigoSplashAd())
    } else {
      delegate.onSplashAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func loadSplashAd(for slotId: String, delegate: any BigoSplashAdLoaderDelegate) {
    lastLoadType = .waterfall
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onSplashAdLoaded(BigoSplashAd())
    } else {
      delegate.onSplashAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func presentSplashAd(
    _ ad: BigoSplashAd,
    viewController: UIViewController,
    interactionDelegate: any BigoSplashAdInteractionDelegate
  ) {
    if shouldAdShowSucceed {
      interactionDelegate.onAdOpened?(ad)
      interactionDelegate.onAdImpression?(ad)
      interactionDelegate.onAdClicked?(ad)
      interactionDelegate.onAdClosed?(ad)
    } else {
      interactionDelegate.onAd?(
        ad,
        error: BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to show."))
    }
  }

  func loadRTBBannerAd(
    for slotId: String,
    bidPayLoad: String,
    adSize: BigoAdSize,
    watermark: Data,
    delegate: any BigoBannerAdLoaderDelegate
  ) {
    lastLoadType = .rtb
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onBannerAdLoaded(BigoBannerAd())
    } else {
      delegate.onBannerAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func loadBannerAd(
    for slotId: String,
    adSize: BigoAdSize,
    delegate: any BigoBannerAdLoaderDelegate
  ) {
    lastLoadType = .waterfall
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onBannerAdLoaded(BigoBannerAd())
    } else {
      delegate.onBannerAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load.")
      )
    }
  }

  func loadRTBNativeAd(
    for slotId: String,
    bidPayLoad: String,
    watermark: Data,
    delegate: any BigoNativeAdLoaderDelegate
  ) {
    lastLoadType = .rtb
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onNativeAdLoaded(BigoNativeAd())
    } else {
      delegate.onNativeAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func loadNativeAd(for slotId: String, delegate: any BigoNativeAdLoaderDelegate) {
    lastLoadType = .waterfall
    lastLoadSlotId = slotId
    if shouldAdLoadSucceed {
      delegate.onNativeAdLoaded(BigoNativeAd())
    } else {
      delegate.onNativeAdLoadError?(
        BigoAdError(errorCode: 12345, subErrorCode: 67890, errorMsg: "Ad failed to load."))
    }
  }

  func setUserConsent(
    with tagForChildDirectedTreatment: NSNumber?, tagForUnderAgeOfConsent: NSNumber?,
    ageRestrictedTreatment: AgeRestrictedTreatment
  ) {
    let isChild = tagForChildDirectedTreatment?.boolValue
    let isUnderAge = tagForUnderAgeOfConsent?.boolValue

    // https://www.bigossp.com/guide/sdk/ios/document#pass-mediation-sdk-info
    // A value of "YES" indicates that the user is not a child under 13 years
    // old, and a value of "NO" indicates that the user is a child under 13
    // years old.
    if ageRestrictedTreatment == .child || isChild == true || isUnderAge == true {
      bigoConsentOptionsCOPPA = false
    } else if isChild == false || isUnderAge == false {
      bigoConsentOptionsCOPPA = true
    }
  }
}
