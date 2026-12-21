// Copyright 2026 Google LLC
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

import AppLovinSDK
import Foundation
import GoogleMobileAds
import Testing
import UIKit

@testable import AppLovinAdapter

/// Serialized parent namespace for all AppLovin adapter test suites that mutate process-global
/// state (`AppLovinEnvironment`, `MobileAds.shared.requestConfiguration`, or
/// `GADMAdapterAppLovinMediationManager.sharedInstance`).
@Suite(.serialized)
enum AppLovinAdapterTestSuites {

  /// Resets `MobileAds.shared.requestConfiguration` age-restricted fields to defaults.
  static func resetRequestConfiguration() {
    let config = MobileAds.shared.requestConfiguration
    config.tagForChildDirectedTreatment = nil
    config.tagForUnderAgeOfConsent = nil
    config.ageRestrictedTreatment = .unspecified
  }
}

/// Dummy `NSObject` holder converted to `AppLovinSDK` token types whose initializers are
/// unavailable.
private final class DummyAppLovinObject: NSObject {}

/// Creates an opaque `ALAd` token for delegate callbacks and equality checks in unit tests.
func makeFakeALAd() -> ALAd {
  unsafeBitCast(DummyAppLovinObject(), to: ALAd.self)
}

/// Creates an opaque `ALAdService` token for `ALAdLoadDelegate` callbacks in unit tests.
func makeFakeALAdService() -> ALAdService {
  unsafeBitCast(DummyAppLovinObject(), to: ALAdService.self)
}

/// Fake `AppLovinSDKInitConfigBuilder` recording builder properties set during initialization.
final class FakeAppLovinInitConfigBuilder: AppLovinSDKInitConfigBuilder, @unchecked Sendable {
  var mediationProvider: String?
  var pluginVersion: String?
}

/// Fake `AppLovinAdService` recording signal collection and ad-load requests.
final class FakeAppLovinAdService: AppLovinAdService, @unchecked Sendable {
  let adServiceToken = makeFakeALAdService()
  var loadedAd = makeFakeALAd()

  var bidTokenResult: (String?, String?) = ("token", nil)
  private(set) var collectBidTokenCallCount = 0

  var shouldCompleteLoad = true
  var shouldSucceedLoad = true
  var loadErrorCode: Int32 = 1001
  var onLoadAd: ((any ALAdLoadDelegate) -> Void)?

  private(set) var loadedAdToken: String?
  private(set) var loadedZoneIdentifier: String?
  private(set) var loadedAdSize: ALAdSize?
  private(set) var capturedLoadDelegate: (any ALAdLoadDelegate)?

  func collectBidToken(completion: @escaping @Sendable (String?, String?) -> Void) {
    collectBidTokenCallCount += 1
    completion(bidTokenResult.0, bidTokenResult.1)
  }

  func loadNextAd(forAdToken adToken: String, andNotify notify: any ALAdLoadDelegate) {
    loadedAdToken = adToken
    handleLoad(notify: notify)
  }

  func loadNextAd(forZoneIdentifier zoneIdentifier: String, andNotify notify: any ALAdLoadDelegate)
  {
    loadedZoneIdentifier = zoneIdentifier
    handleLoad(notify: notify)
  }

  func loadNextAd(_ adSize: ALAdSize, andNotify notify: any ALAdLoadDelegate) {
    loadedAdSize = adSize
    handleLoad(notify: notify)
  }

  private func handleLoad(notify: any ALAdLoadDelegate) {
    capturedLoadDelegate = notify
    if let onLoadAd {
      onLoadAd(notify)
      return
    }
    guard shouldCompleteLoad else { return }
    if shouldSucceedLoad {
      notify.adService(adServiceToken, didLoad: loadedAd)
    } else {
      notify.adService(adServiceToken, didFailToLoadAdWithError: loadErrorCode)
    }
  }
}

/// Fake `AppLovinBannerAdView` recording delegates and rendered ads.
@MainActor
final class FakeAppLovinBannerAdView: UIView, AppLovinBannerAdView {
  var adLoadDelegate: (any ALAdLoadDelegate)?
  var adDisplayDelegate: (any ALAdDisplayDelegate)?
  var adEventDelegate: (any ALAdViewEventDelegate)?
  private(set) var renderedAd: ALAd?

  /// Views `self` as `ALAdView` for invoking `ALAdViewEventDelegate` callbacks with identical
  /// pointer identity.
  var asALAdView: ALAdView {
    unsafeBitCast(self, to: ALAdView.self)
  }

  func render(_ ad: ALAd) {
    renderedAd = ad
  }
}

/// Fake `AppLovinInterstitialAd` recording delegates, extras, and presentations.
final class FakeAppLovinInterstitialAd: AppLovinInterstitialAd, @unchecked Sendable {
  var adDisplayDelegate: (any ALAdDisplayDelegate)?
  var adVideoPlaybackDelegate: (any ALAdVideoPlaybackDelegate)?
  private(set) var extraInfo: [String: Any?] = [:]
  private(set) var shownAds: [ALAd] = []

  func setExtraInfoForKey(_ key: String, value: Any?) {
    extraInfo[key] = value
  }

  func show(_ ad: ALAd) {
    shownAds.append(ad)
  }
}

/// Fake `AppLovinIncentivizedInterstitialAd` recording delegates, extras, preloads, and shows.
final class FakeAppLovinIncentivizedInterstitialAd:
  AppLovinIncentivizedInterstitialAd, @unchecked Sendable
{
  var adDisplayDelegate: (any ALAdDisplayDelegate)?
  var adVideoPlaybackDelegate: (any ALAdVideoPlaybackDelegate)?
  private(set) var extraInfo: [String: Any?] = [:]
  private(set) var preloadedDelegate: (any ALAdLoadDelegate)?
  private(set) var shownAds: [ALAd] = []

  func setExtraInfoForKey(_ key: String, value: Any?) {
    extraInfo[key] = value
  }

  func preloadAndNotify(_ adLoadDelegate: (any ALAdLoadDelegate)?) {
    preloadedDelegate = adLoadDelegate
  }

  func show(_ ad: ALAd, andNotify adRewardDelegate: (any ALAdRewardDelegate)?) {
    shownAds.append(ad)
  }
}

/// Fake `AppLovinSDK` recording initialization and ad creation calls.
final class FakeAppLovinSDK: AppLovinSDK, @unchecked Sendable {
  var isInitialized = false
  var isMuted = false
  let adService = FakeAppLovinAdService()

  private(set) var initializeCallCount = 0
  private(set) var initializedSDKKeys: [String] = []
  private(set) var initConfigBuilders: [FakeAppLovinInitConfigBuilder] = []

  @MainActor var bannerAdView: FakeAppLovinBannerAdView
  var interstitialAd = FakeAppLovinInterstitialAd()
  var incentivizedInterstitialAd = FakeAppLovinIncentivizedInterstitialAd()

  @MainActor init() {
    bannerAdView = FakeAppLovinBannerAdView()
  }

  var sdkAdService: any AppLovinAdService { adService }

  func initialize(
    sdkKey: String,
    builderBlock: @escaping (any AppLovinSDKInitConfigBuilder) -> Void,
    completionHandler: @escaping @Sendable () -> Void
  ) {
    initializeCallCount += 1
    initializedSDKKeys.append(sdkKey)
    let builder = FakeAppLovinInitConfigBuilder()
    builderBlock(builder)
    initConfigBuilders.append(builder)
    completionHandler()
  }

  @MainActor func createAdView(size: ALAdSize) -> any AppLovinBannerAdView {
    bannerAdView
  }

  @MainActor func createInterstitialAd() -> any AppLovinInterstitialAd {
    interstitialAd
  }

  @MainActor func createIncentivizedInterstitialAd() -> any AppLovinIncentivizedInterstitialAd {
    incentivizedInterstitialAd
  }
}
