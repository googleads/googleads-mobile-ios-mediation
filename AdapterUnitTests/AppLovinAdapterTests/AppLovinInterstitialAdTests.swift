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
  struct AppLovinInterstitialAdTests {
    // AppLovin expects an SDK Key of 86 characters.
    private static let testSDKKey =
      "12345678901234567890123456789012345678901234567890123456789012345678901234567890123456"
    private static let testBidResponse = "bidresponse"
    private static let testWatermark = Data("abc".utf8)

    private let fakeSDK: FakeAppLovinSDK

    init() {
      AppLovinAdapterTestSuites.resetRequestConfiguration()
      AppLovinEnvironment.current = .live
      let sdk = FakeAppLovinSDK()
      self.fakeSDK = sdk
      AppLovinEnvironment.current.sharedSDK = { sdk }
    }

    // MARK: - Ad Load Events

    @Test func `Load RTB interstitial ad succeeds`() async {
      let config = makeRTBInterstitialConfiguration()

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.interstitialAd != nil)
      #expect(fakeSDK.adService.loadedAdToken == Self.testBidResponse)
      #expect(fakeSDK.adService.capturedLoadDelegate is GADMAppLovinRTBInterstitialDelegate)
      #expect(fakeSDK.interstitialAd.extraInfo["google_watermark"] as? Data == Self.testWatermark)
    }

    @Test func `Repeated didLoad preserves event delegate`() async throws {
      let eventDelegate = try await loadAd()
      let loadDelegate = try #require(fakeSDK.adService.capturedLoadDelegate)
      let displayDelegate = try #require(fakeSDK.interstitialAd.adDisplayDelegate)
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
      let config = AUTKMediationInterstitialAdConfiguration()

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if user is tagged as under age`() async throws {
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = true
      let config = AUTKMediationInterstitialAdConfiguration()

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if user is tagged as under age with age restricted treatment`()
      async throws
    {
      MobileAds.shared.requestConfiguration.ageRestrictedTreatment = .child
      let config = AUTKMediationInterstitialAdConfiguration()

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if ALSdk shared returns nil`() async throws {
      AppLovinEnvironment.current.sharedSDK = { nil }
      let config = makeRTBInterstitialConfiguration()

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.appLovinSDKNotInitialized.rawValue)
    }

    // MARK: - Ad Lifecycle Events

    @Test func `Ad shown reports present fullscreen and impression`() async throws {
      let eventDelegate = try await loadAd()
      let displayDelegate = try #require(fakeSDK.interstitialAd.adDisplayDelegate)

      displayDelegate.ad(fakeSDK.adService.loadedAd, wasDisplayedIn: UIView())

      #expect(eventDelegate.willPresentFullScreenViewInvokeCount == 1)
      #expect(eventDelegate.reportImpressionInvokeCount == 1)
    }

    @Test func `Ad click reports click`() async throws {
      let eventDelegate = try await loadAd()
      let displayDelegate = try #require(fakeSDK.interstitialAd.adDisplayDelegate)

      displayDelegate.ad(fakeSDK.adService.loadedAd, wasClickedIn: UIView())

      #expect(eventDelegate.reportClickInvokeCount == 1)
    }

    @Test func `Ad closed reports did dismiss fullscreen`() async throws {
      let eventDelegate = try await loadAd()
      let displayDelegate = try #require(fakeSDK.interstitialAd.adDisplayDelegate)

      displayDelegate.ad(fakeSDK.adService.loadedAd, wasHiddenIn: UIView())

      #expect(eventDelegate.didDismissFullScreenViewInvokeCount == 1)
    }

    @Test func `Unhandled ad events result in no crash`() async throws {
      let eventDelegate = try await loadAd()
      let videoDelegate = try #require(fakeSDK.interstitialAd.adVideoPlaybackDelegate)
      let ad = fakeSDK.adService.loadedAd

      videoDelegate.videoPlaybackBegan(in: ad)
      videoDelegate.videoPlaybackEnded(in: ad, atPlaybackPercent: 98.0, fullyWatched: false)

      #expect(eventDelegate.didDismissFullScreenViewInvokeCount == 0)
    }

    private func makeRTBInterstitialConfiguration() -> AUTKMediationInterstitialAdConfiguration {
      let credentials = AUTKMediationCredentials()
      credentials.settings = [GADMAdapterAppLovinConstant.sdkKey: Self.testSDKKey]
      let config = AUTKMediationInterstitialAdConfiguration()
      config.credentials = credentials
      config.watermark = Self.testWatermark
      config.bidResponse = Self.testBidResponse
      return config
    }

    private func loadInterstitialAd(
      adapter: GADMediationAdapterAppLovin = GADMediationAdapterAppLovin(),
      config: AUTKMediationInterstitialAdConfiguration
    ) async -> (eventDelegate: AUTKMediationInterstitialAdEventDelegate, error: NSError?) {
      let eventDelegate = AUTKMediationInterstitialAdEventDelegate()
      let error: NSError? = await withCheckedContinuation { continuation in
        adapter.loadInterstitial(for: config) { ad, error in
          if error == nil {
            eventDelegate.interstitialAd = ad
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
    ) async throws -> AUTKMediationInterstitialAdEventDelegate {
      let config = makeRTBInterstitialConfiguration()
      let (eventDelegate, error) = await loadInterstitialAd(config: config)
      #expect(error == nil, sourceLocation: sourceLocation)
      _ = try #require(eventDelegate.interstitialAd, sourceLocation: sourceLocation)
      return eventDelegate
    }
  }
}
