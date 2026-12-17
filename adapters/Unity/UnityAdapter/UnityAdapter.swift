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

import GoogleMobileAds
import UnityAds

@objc(GADMediationAdapterUnity)
final class UnityAdapter: NSObject, RTBAdapter {

  static let adapterVersionString = GADMAdapterUnityConstants.adapterVersion
  static let mediationName = "AdMob"
  
  static let watermarkKey = "watermark"

  nonisolated(unsafe) private static var isTestMode = false
  
  var bannerAdLoader: BannerAdLoader?

  var interstitialAdLoader: InterstitialAdLoader?

  var rewardedAdLoader: RewardedAdLoader?

  @objc static func setUp(with configuration: MediationServerConfiguration,
                          completionHandler: @escaping GADMediationAdapterSetUpCompletionBlock) {
    do {
      let gameId = try Util.gameId(from: configuration)
      initializeSDK(gameId: gameId, completionHandler: completionHandler)
    } catch {
      Util.log("setUp: aborted before SDK init — \(error.localizedDescription)")
      completionHandler(error)
    }
  }

  /// Initializes the Unity Ads SDK. Called from `setUp` and from every load path, because a
  /// waterfall load can reach the adapter without `setUp` having run. The SDK completes
  /// immediately when it is already initialized and joins an initialization that is in progress.
  ///
  /// Privacy preferences are refreshed first so the SDK never initializes with stale consent.
  static func initializeSDK(gameId: String,
                            completionHandler: @escaping (Error?) -> Void) {
    let client = UnityAdsClientFactory.createClient()
    updatePrivacyPreferences(client: client)

    let initConfig = UADSInitializationConfigurationBuilder(gameId: gameId)
      .with(testMode: isTestMode)
      .with(mediationInfo: Self.mediationInfo)
      .with(logLevel: isTestMode ? .debug : .info)
      .build()

    Util.log("initializing UnityAds (gameId=\(gameId), testMode=\(isTestMode))")
    client.initialize(configuration: initConfig) { error in
      if let error {
        Util.log("UnityAds init failed — \(error.localizedDescription)")
        // Report the Unity Ads SDK's own error code in the SDK error domain.
        completionHandler(error)
      } else {
        Util.log("UnityAds init succeeded")
        completionHandler(nil)
      }
    }
  }

  @objc static func networkExtrasClass() -> (any AdNetworkExtras.Type)? {
    return nil
  }

  @objc static func adapterVersion() -> VersionNumber {
    let adapterVersion = Self.adapterVersionString.components(separatedBy: ".").compactMap {
      Int($0)
    }
    guard adapterVersion.count >= 3 else {
      return VersionNumber(majorVersion: 0, minorVersion: 0, patchVersion: 0)
    }
    let patch =
      adapterVersion.count == 4
      ? adapterVersion[2] * 100 + adapterVersion[3] : adapterVersion[2]
    return VersionNumber(
      majorVersion: adapterVersion[0],
      minorVersion: adapterVersion[1],
      patchVersion: patch
    )
  }

  @objc static func adSDKVersion() -> VersionNumber {
    let adSDKVersion = UnityAdsClientFactory.createClient().version().components(
      separatedBy: "."
    )
    .compactMap { Int($0) }
    guard adSDKVersion.count >= 3 else {
      return VersionNumber(majorVersion: 0, minorVersion: 0, patchVersion: 0)
    }
    return VersionNumber(
      majorVersion: adSDKVersion[0],
      minorVersion: adSDKVersion[1],
      patchVersion: adSDKVersion[2]
    )
  }
  
  static var mediationInfo: UADSMediationInfo {
    UADSMediationInfo(
      name: Self.mediationName,
      version: "\(MobileAds.shared.versionNumber.majorVersion).\(MobileAds.shared.versionNumber.minorVersion).\(MobileAds.shared.versionNumber.patchVersion)",
      adapterVersion: Self.adapterVersionString
    )
  }

  @objc static func setTestMode(_ testMode: Bool) {
    Util.log("Updating test mode flag to `\(testMode ? "YES" : "NO")`")
    isTestMode = testMode
  }

  @objc static func testMode() -> Bool {
    return isTestMode
  }

  @objc func collectSignals(for params: RTBRequestParameters,
                            completionHandler: @escaping GADRTBSignalCompletionHandler) {
    Self.updatePrivacyPreferences(client: UnityAdsClientFactory.createClient())
    do {
      let format = try Util.adFormat(from: params).toUnityAdFormat()
      var configBuilder = UADSTokenConfigurationBuilder(adFormat: format)
      configBuilder = configBuilder.with(mediationInfo: Self.mediationInfo)
      configBuilder = configBuilder.with(bannerSize: params.adSize.size)
      let tokenConfig = configBuilder.build()
      try UnityAdsClientFactory.createClient().collectSignals(configuration: tokenConfig) { signals in
        guard let signals, !signals.isEmpty else {
          completionHandler(
            nil,
            UnityAdapterError(
              errorCode: .emptyBiddingToken,
              description: "Unity Ads returned a null or empty bidding token."))
          return
        }
        completionHandler(signals, nil)
      }
    } catch  {
      completionHandler(nil, error)
    } 
  }

  @objc
  func loadBanner(
    for adConfiguration: MediationBannerAdConfiguration,
    completionHandler: @escaping GADMediationBannerLoadCompletionHandler
  ) {
    bannerAdLoader = BannerAdLoader(
      adConfiguration: adConfiguration, loadCompletionHandler: completionHandler)
    bannerAdLoader?.loadAd()
  }

  @objc
  func loadInterstitial(
    for adConfiguration: MediationInterstitialAdConfiguration,
    completionHandler: @escaping GADMediationInterstitialLoadCompletionHandler
  ) {
    interstitialAdLoader = InterstitialAdLoader(
      adConfiguration: adConfiguration, loadCompletionHandler: completionHandler)
    interstitialAdLoader?.loadAd()
  }

  @objc
  func loadRewardedAd(
    for adConfiguration: MediationRewardedAdConfiguration,
    completionHandler: @escaping GADMediationRewardedLoadCompletionHandler
  ) {
    rewardedAdLoader = RewardedAdLoader(
      adConfiguration: adConfiguration, loadCompletionHandler: completionHandler)
    rewardedAdLoader?.loadAd()
  }

  /// Forwards the user's GDPR consent for Unity Ads, read from Google's Additional Consent string,
  /// when GDPR applies and the consent was explicitly granted or denied.
  private static func forwardAdditionalConsent(client: UnityAdsClient) {
    switch Util.additionalConsent(forVendor: GADMAdapterUnityConstants.adTechnologyProviderID) {
    case .granted: client.setUserConsent(true)
    case .denied: client.setUserConsent(false)
    case .unknown: break
    }
  }

  /// Maps Google Mobile Ads' tagForChildDirectedTreatment, tagForUnderAgeOfConsent and
  /// ageRestrictedTreatment to Unity Ads' non-behavioral setting.
  ///
  /// Any child signal turns non-behavioral on. Otherwise an explicit non-child signal (including a
  /// teen treatment) turns it off. If nothing is specified the setting is left untouched.
  ///
  /// Also re-forwards Additional Consent. This runs in `setUp`, `collectSignals` and every load, so
  /// consent changes made mid-session are picked up before each token fetch and waterfall load.
  private static func updatePrivacyPreferences(client: UnityAdsClient) {
    forwardAdditionalConsent(client: client)

    let requestConfiguration = MobileAds.shared.requestConfiguration
    let tagForChildDirectedTreatment = requestConfiguration.tagForChildDirectedTreatment
    let tagForUnderAgeOfConsent = requestConfiguration.tagForUnderAgeOfConsent
    let ageRestrictedTreatment = requestConfiguration.ageRestrictedTreatment

    let isChild =
      tagForChildDirectedTreatment?.boolValue == true || tagForUnderAgeOfConsent?.boolValue == true
      || ageRestrictedTreatment == .child
    let isNotChild =
      tagForChildDirectedTreatment?.boolValue == false || tagForUnderAgeOfConsent?.boolValue == false
      || ageRestrictedTreatment == .teen

    if isChild {
      client.setNonBehavioral(true)
    } else if isNotChild {
      client.setNonBehavioral(false)
    }
  }

}

// MARK: - AdFormat Extension

extension GoogleMobileAds.AdFormat {
  
  fileprivate func toUnityAdFormat() throws(UnityAdapterError) -> UADSAdFormat {
    switch self {
    case .banner: return .banner
    case .interstitial: return .interstitial
    case .rewarded, .rewardedInterstitial: return .rewarded
    default:
      throw UnityAdapterError(
        errorCode: .unsupportedAdFormat,
        description: "Unsupported ad format. Provided format: \(self).")
    }
  }
  
}
