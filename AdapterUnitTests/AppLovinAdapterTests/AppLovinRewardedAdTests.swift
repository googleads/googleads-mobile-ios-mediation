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

import AdapterUnitTestKit
import AppLovinSDK
import Foundation
import GoogleMobileAds
import Testing
import UIKit

@testable import AppLovinAdapter

extension AppLovinAdapterTestSuites {

  @MainActor
  struct AppLovinRewardedAdTests {
    // AppLovin expects an SDK Key of 86 characters.
    private static let testSDKKey =
      "12345678901234567890123456789012345678901234567890123456789012345678901234567890123456"
    // AppLovin expects a zone ID of 16 characters.
    private static let testZoneID = "1234567890123456"
    private static let testBidResponse = "bidresponse"
    private static let testWatermark = Data("abc".utf8)

    private let fakeSDK: FakeAppLovinSDK

    init() {
      AppLovinAdapterTestSuites.resetRequestConfiguration()
      AppLovinEnvironment.current = .live
      GADMAdapterAppLovinMediationManager.sharedInstance.removeRewardedZoneIdentifier(
        Self.testZoneID)
      GADMAdapterAppLovinMediationManager.sharedInstance.removeRewardedZoneIdentifier("")
      let sdk = FakeAppLovinSDK()
      self.fakeSDK = sdk
      AppLovinEnvironment.current.sharedSDK = { sdk }
    }

    // MARK: - Ad Load Events

    @Test func `Load RTB rewarded ad succeeds`() async {
      let config = makeRTBRewardedConfiguration()

      let (eventDelegate, error) = await loadRewardedAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.rewardedAd != nil)
      #expect(fakeSDK.adService.loadedAdToken == Self.testBidResponse)
      #expect(fakeSDK.adService.capturedLoadDelegate is GADMAppLovinRewardedDelegate)
      #expect(
        fakeSDK.incentivizedInterstitialAd.extraInfo["google_watermark"] as? Data
          == Self.testWatermark)
    }

    @Test func `Repeated didLoad preserves event delegate`() async throws {
      let eventDelegate = try await loadAd()
      let loadDelegate = try #require(fakeSDK.adService.capturedLoadDelegate)
      let displayDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adDisplayDelegate)
      let ad = fakeSDK.adService.loadedAd
      let duplicateAd = makeFakeALAd()
      let view = UIView()

      loadDelegate.adService(fakeSDK.adService.adServiceToken, didLoad: duplicateAd)
      displayDelegate.ad(ad, wasDisplayedIn: view)
      displayDelegate.ad(ad, wasClickedIn: view)
      displayDelegate.ad(ad, wasHiddenIn: view)

      #expect(eventDelegate.willPresentFullScreenViewInvokeCount == 1)
      #expect(eventDelegate.reportImpressionInvokeCount == 1)
      #expect(eventDelegate.reportClickInvokeCount == 1)
      #expect(eventDelegate.didDismissFullScreenViewInvokeCount == 1)
    }

    @Test func `Load fails if user is tagged as child`() async throws {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = true
      let config = AUTKMediationRewardedAdConfiguration()

      let (eventDelegate, error) = await loadRewardedAd(config: config)

      #expect(eventDelegate.rewardedAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if user is tagged as under age`() async throws {
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = true
      let config = AUTKMediationRewardedAdConfiguration()

      let (eventDelegate, error) = await loadRewardedAd(config: config)

      #expect(eventDelegate.rewardedAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if user is tagged as under age with age restricted treatment`()
      async throws
    {
      MobileAds.shared.requestConfiguration.ageRestrictedTreatment = .child
      let config = AUTKMediationRewardedAdConfiguration()

      let (eventDelegate, error) = await loadRewardedAd(config: config)

      #expect(eventDelegate.rewardedAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if ALSdk shared returns nil`() async throws {
      AppLovinEnvironment.current.sharedSDK = { nil }
      let credentials = AUTKMediationCredentials()
      credentials.settings = [GADMAdapterAppLovinConstant.sdkKey: Self.testSDKKey]
      let config = AUTKMediationRewardedAdConfiguration()
      config.credentials = credentials

      let (eventDelegate, error) = await loadRewardedAd(config: config)

      #expect(eventDelegate.rewardedAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.appLovinSDKNotInitialized.rawValue)
    }

    @Test func `Multiple ads enabled allows second load for same zone ID`() async throws {
      let adapter = GADMediationAdapterAppLovin()
      let credentials = AUTKMediationCredentials()
      credentials.settings = [
        GADMAdapterAppLovinConstant.sdkKey: Self.testSDKKey,
        GADMAdapterAppLovinConstant.zoneIdentifierKey: Self.testZoneID,
      ]
      let config = AUTKMediationRewardedAdConfiguration()
      config.credentials = credentials
      let (firstEventDelegate, firstError) = await loadRewardedAd(adapter: adapter, config: config)
      #expect(firstError == nil)
      _ = try #require(firstEventDelegate.rewardedAd)

      let (secondEventDelegate, error) = await loadRewardedAd(adapter: adapter, config: config)

      withExtendedLifetime(firstEventDelegate) {}
      #expect(error == nil)
      #expect(secondEventDelegate.rewardedAd != nil)
      #expect(fakeSDK.adService.loadedZoneIdentifier == Self.testZoneID)
      #expect(fakeSDK.adService.capturedLoadDelegate is GADMAppLovinRewardedDelegate)
    }

    // MARK: - Ad Lifecycle Events

    @Test func `Ad shown reports present fullscreen and impression`() async throws {
      let eventDelegate = try await loadAd()
      let displayDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adDisplayDelegate)

      displayDelegate.ad(fakeSDK.adService.loadedAd, wasDisplayedIn: UIView())

      #expect(eventDelegate.willPresentFullScreenViewInvokeCount == 1)
      #expect(eventDelegate.reportImpressionInvokeCount == 1)
    }

    @Test func `Ad click reports click`() async throws {
      let eventDelegate = try await loadAd()
      let displayDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adDisplayDelegate)

      displayDelegate.ad(fakeSDK.adService.loadedAd, wasClickedIn: UIView())

      #expect(eventDelegate.reportClickInvokeCount == 1)
    }

    @Test func `Ad closed reports did dismiss fullscreen`() async throws {
      let eventDelegate = try await loadAd()
      let displayDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adDisplayDelegate)

      displayDelegate.ad(fakeSDK.adService.loadedAd, wasHiddenIn: UIView())

      #expect(eventDelegate.didDismissFullScreenViewInvokeCount == 1)
    }

    @Test func `Ad video start reports did start video`() async throws {
      let eventDelegate = try await loadAd()
      let videoDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adVideoPlaybackDelegate)

      videoDelegate.videoPlaybackBegan(in: fakeSDK.adService.loadedAd)

      #expect(eventDelegate.didStartVideoInvokeCount == 1)
    }

    @Test func `Ad video end reports did end video`() async throws {
      let eventDelegate = try await loadAd()
      let videoDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adVideoPlaybackDelegate)

      videoDelegate.videoPlaybackEnded(
        in: fakeSDK.adService.loadedAd, atPlaybackPercent: 98.0, fullyWatched: true)

      #expect(eventDelegate.didEndVideoInvokeCount == 1)
    }

    @Test func `Ad rewarded reports did reward user`() async throws {
      let eventDelegate = try await loadAd()
      let videoDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adVideoPlaybackDelegate)
      let displayDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adDisplayDelegate)
      let ad = fakeSDK.adService.loadedAd

      videoDelegate.videoPlaybackEnded(in: ad, atPlaybackPercent: 98.0, fullyWatched: true)
      displayDelegate.ad(ad, wasHiddenIn: UIView())

      #expect(eventDelegate.didRewardUserInvokeCount == 1)
    }

    @Test func `Ad not fully watched does not report reward`() async throws {
      let eventDelegate = try await loadAd()
      let videoDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adVideoPlaybackDelegate)
      let displayDelegate = try #require(fakeSDK.incentivizedInterstitialAd.adDisplayDelegate)
      let ad = fakeSDK.adService.loadedAd

      videoDelegate.videoPlaybackEnded(in: ad, atPlaybackPercent: 50.0, fullyWatched: false)
      displayDelegate.ad(ad, wasHiddenIn: UIView())

      #expect(eventDelegate.didRewardUserInvokeCount == 0)
    }

    @Test func `Unhandled ad events result in no crash`() async throws {
      let eventDelegate = try await loadAd()
      let rewardDelegate = try #require(
        fakeSDK.adService.capturedLoadDelegate as? any ALAdRewardDelegate)
      let ad = fakeSDK.adService.loadedAd
      let successResponse = ["currency": "reward", "amount": "20"]
      let quotaResponse = ["response": "unknown"]

      rewardDelegate.rewardValidationRequest(for: ad, didSucceedWithResponse: successResponse)
      rewardDelegate.rewardValidationRequest(for: ad, didFailWithError: 9001)
      rewardDelegate.rewardValidationRequest(for: ad, didExceedQuotaWithResponse: quotaResponse)
      rewardDelegate.rewardValidationRequest(for: ad, wasRejectedWithResponse: quotaResponse)

      #expect(eventDelegate.didRewardUserInvokeCount == 0)
    }

    private func makeRTBRewardedConfiguration() -> AUTKMediationRewardedAdConfiguration {
      let credentials = AUTKMediationCredentials()
      credentials.settings = [GADMAdapterAppLovinConstant.sdkKey: Self.testSDKKey]
      let config = AUTKMediationRewardedAdConfiguration()
      config.credentials = credentials
      config.watermark = Self.testWatermark
      config.bidResponse = Self.testBidResponse
      return config
    }

    private func loadRewardedAd(
      adapter: GADMediationAdapterAppLovin = GADMediationAdapterAppLovin(),
      config: AUTKMediationRewardedAdConfiguration
    ) async -> (eventDelegate: AUTKMediationRewardedAdEventDelegate, error: NSError?) {
      let eventDelegate = AUTKMediationRewardedAdEventDelegate()
      let error: NSError? = await withCheckedContinuation { continuation in
        adapter.loadRewardedAd(for: config) { ad, error in
          if error == nil {
            eventDelegate.rewardedAd = ad
          }
          continuation.resume(returning: error as NSError?)
          return eventDelegate
        }
      }
      withExtendedLifetime(adapter) {}
      return (eventDelegate, error)
    }

    private func loadAd(
      sourceLocation: SourceLocation = #_sourceLocation
    ) async throws -> AUTKMediationRewardedAdEventDelegate {
      let config = makeRTBRewardedConfiguration()
      let (eventDelegate, error) = await loadRewardedAd(config: config)
      #expect(error == nil, sourceLocation: sourceLocation)
      _ = try #require(eventDelegate.rewardedAd, sourceLocation: sourceLocation)
      return eventDelegate
    }
  }
}
