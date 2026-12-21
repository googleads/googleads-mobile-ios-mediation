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
import UIKit

/// Protocol mirror of `ALSdkInitializationConfigurationBuilder`.
protocol AppLovinSDKInitConfigBuilder: AnyObject {
  var mediationProvider: String? { get set }
  var pluginVersion: String? { get set }
}

extension ALSdkInitializationConfigurationBuilder: AppLovinSDKInitConfigBuilder {}

/// Protocol mirror of the `ALAdService` methods used by the adapter.
protocol AppLovinAdService: AnyObject {
  func collectBidToken(completion: @escaping @Sendable (String?, String?) -> Void)
  func loadNextAd(forAdToken adToken: String, andNotify notify: any ALAdLoadDelegate)
  func loadNextAd(forZoneIdentifier zoneIdentifier: String, andNotify notify: any ALAdLoadDelegate)
  func loadNextAd(_ adSize: ALAdSize, andNotify notify: any ALAdLoadDelegate)
}

extension ALAdService: AppLovinAdService {}

/// Protocol mirror of `ALAdView` constrained to `UIView`.
@MainActor
protocol AppLovinBannerAdView: UIView {
  var adLoadDelegate: (any ALAdLoadDelegate)? { get set }
  var adDisplayDelegate: (any ALAdDisplayDelegate)? { get set }
  var adEventDelegate: (any ALAdViewEventDelegate)? { get set }
  func render(_ ad: ALAd)
}

extension ALAdView: AppLovinBannerAdView {}

/// Protocol mirror of `ALInterstitialAd`.
protocol AppLovinInterstitialAd: AnyObject {
  var adDisplayDelegate: (any ALAdDisplayDelegate)? { get set }
  var adVideoPlaybackDelegate: (any ALAdVideoPlaybackDelegate)? { get set }
  func setExtraInfoForKey(_ key: String, value: Any?)
  func show(_ ad: ALAd)
}

extension ALInterstitialAd: AppLovinInterstitialAd {}

/// Protocol mirror of `ALIncentivizedInterstitialAd`.
protocol AppLovinIncentivizedInterstitialAd: AnyObject {
  var adDisplayDelegate: (any ALAdDisplayDelegate)? { get set }
  var adVideoPlaybackDelegate: (any ALAdVideoPlaybackDelegate)? { get set }
  func setExtraInfoForKey(_ key: String, value: Any?)
  func preloadAndNotify(_ adLoadDelegate: (any ALAdLoadDelegate)?)
  func show(_ ad: ALAd, andNotify adRewardDelegate: (any ALAdRewardDelegate)?)
}

extension ALIncentivizedInterstitialAd: AppLovinIncentivizedInterstitialAd {}

/// Protocol mirror of `ALSdk`.
protocol AppLovinSDK: AnyObject {
  var isInitialized: Bool { get }
  var isMuted: Bool { get set }
  var sdkAdService: any AppLovinAdService { get }

  func initialize(
    sdkKey: String,
    builderBlock: @escaping (any AppLovinSDKInitConfigBuilder) -> Void,
    completionHandler: @escaping @Sendable () -> Void
  )

  @MainActor func createAdView(size: ALAdSize) -> any AppLovinBannerAdView
  @MainActor func createInterstitialAd() -> any AppLovinInterstitialAd
  @MainActor func createIncentivizedInterstitialAd() -> any AppLovinIncentivizedInterstitialAd
}

extension ALSdk: AppLovinSDK {
  var isMuted: Bool {
    get { settings.isMuted }
    set { settings.isMuted = newValue }
  }

  var sdkAdService: any AppLovinAdService { adService }

  func initialize(
    sdkKey: String,
    builderBlock: @escaping (any AppLovinSDKInitConfigBuilder) -> Void,
    completionHandler: @escaping @Sendable () -> Void
  ) {
    let config = ALSdkInitializationConfiguration(sdkKey: sdkKey) { builder in
      builderBlock(builder)
    }
    initialize(with: config) { _ in
      completionHandler()
    }
  }

  @MainActor func createAdView(size: ALAdSize) -> any AppLovinBannerAdView {
    GADMediationAdapterAppLovin.createAdView(with: self, size: size)
  }

  @MainActor func createInterstitialAd() -> any AppLovinInterstitialAd {
    GADMediationAdapterAppLovin.createInterstitialAd(with: self)
  }

  @MainActor func createIncentivizedInterstitialAd() -> any AppLovinIncentivizedInterstitialAd {
    GADMediationAdapterAppLovin.createIncentivizedInterstitialAd(with: self)
  }
}

/// Entry points for static `ALSdk` and `UIDevice` calls.
struct AppLovinEnvironment: Sendable {
  var sharedSDK: @Sendable () -> (any AppLovinSDK)?
  var sdkVersion: @Sendable () -> String
  var userInterfaceIdiom: @MainActor @Sendable () -> UIUserInterfaceIdiom

  static let live = AppLovinEnvironment(
    sharedSDK: { ALSdk.shared() as ALSdk? },
    sdkVersion: { ALSdk.version() },
    userInterfaceIdiom: { UIDevice.current.userInterfaceIdiom }
  )

  #if DEBUG
    nonisolated(unsafe) static var current = live
  #else
    static let current = live
  #endif
}
