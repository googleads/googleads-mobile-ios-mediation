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
  struct AppLovinWaterfallInterstitialAdTests {
    // AppLovin expects an SDK Key of 86 characters.
    private static let testSDKKey =
      "12345678901234567890123456789012345678901234567890123456789012345678901234567890123456"
    // AppLovin expects a zone ID of 16 characters.
    private static let testZoneID = "1234567890123456"

    private let fakeSDK: FakeAppLovinSDK

    init() {
      AppLovinAdapterTestSuites.resetRequestConfiguration()
      AppLovinEnvironment.current = .live
      for zoneID in [
        Self.testZoneID, "", "1234567890123457", "1234567890123458", "1234567890123459",
      ] {
        GADMAdapterAppLovinMediationManager.sharedInstance.removeInterstitialZoneIdentifier(zoneID)
      }
      let sdk = FakeAppLovinSDK()
      self.fakeSDK = sdk
      AppLovinEnvironment.current.sharedSDK = { sdk }
    }

    // MARK: - Ad Load Events

    @Test func `Load interstitial ad without zone ID succeeds`() async {
      let config = makeInterstitialConfiguration(zoneID: nil)

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.interstitialAd != nil)
      #expect(fakeSDK.adService.loadedAdSize == ALAdSize.interstitial)
      #expect(fakeSDK.adService.loadedZoneIdentifier == nil)
    }

    @Test func `Load interstitial ad with zone ID succeeds`() async {
      let config = makeInterstitialConfiguration(zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.interstitialAd != nil)
      #expect(fakeSDK.adService.loadedZoneIdentifier == Self.testZoneID)
      #expect(fakeSDK.adService.loadedAdSize == nil)
    }

    @Test func `Repeated didLoad preserves event delegate`() async throws {
      let eventDelegate = try await loadAd()
      let loadDelegate = try #require(fakeSDK.adService.capturedLoadDelegate)
      let displayDelegate = try #require(fakeSDK.interstitialAd.adDisplayDelegate)
      let ad = fakeSDK.adService.loadedAd
      let view = UIView()

      loadDelegate.adService(fakeSDK.adService.adServiceToken, didLoad: ad)
      displayDelegate.ad(ad, wasDisplayedIn: view)
      displayDelegate.ad(ad, wasClickedIn: view)
      displayDelegate.ad(ad, wasHiddenIn: view)

      #expect(eventDelegate.willPresentFullScreenViewInvokeCount == 1)
      #expect(eventDelegate.reportImpressionInvokeCount == 1)
      #expect(eventDelegate.reportClickInvokeCount == 1)
      #expect(eventDelegate.didDismissFullScreenViewInvokeCount == 1)
    }

    @Test func `Load fails if AppLovin fails to load`() async throws {
      fakeSDK.adService.shouldSucceedLoad = false
      fakeSDK.adService.loadErrorCode = 1001
      let config = makeInterstitialConfiguration(zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.sdkErrorDomain)
      #expect(nsError.code == 1001)
    }

    @Test func `Load fails for invalid AppLovin zone ID`() async throws {
      // AppLovin expects a zone ID of 16 characters.
      let config = makeInterstitialConfiguration(zoneID: "12")

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.invalidServerParameters.rawValue)
    }

    @Test func `Load fails if AppLovin SDK key is absent`() async throws {
      let config = makeInterstitialConfiguration(sdkKey: nil, zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.missingSDKKey.rawValue)
    }

    @Test func `Load fails if ALSdk shared returns nil`() async throws {
      AppLovinEnvironment.current.sharedSDK = { nil }
      let config = makeInterstitialConfiguration(zoneID: nil)

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.appLovinSDKNotInitialized.rawValue)
    }

    // MARK: - Child Tag and Under-Age Tag Effects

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

    @Test func `Load fails if user is tagged as child with age restricted treatment`() async throws
    {
      MobileAds.shared.requestConfiguration.ageRestrictedTreatment = .child
      let config = AUTKMediationInterstitialAdConfiguration()

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load succeeds if child tag is nil and under age tag is nil`() async {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = nil
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = nil
      let config = makeInterstitialConfiguration(zoneID: nil)

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.interstitialAd != nil)
    }

    @Test func `Load succeeds if child tag is false and under age tag is false`() async {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = false
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = false
      let config = makeInterstitialConfiguration(zoneID: nil)

      let (eventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.interstitialAd != nil)
    }

    // MARK: - Duplicate Ad Load

    @Test func `Second ad load succeeds after previous ad is loaded for single zone ID`()
      async throws
    {
      let adapter = GADMediationAdapterAppLovin()
      let config = makeInterstitialConfiguration(zoneID: Self.testZoneID)
      let (firstEventDelegate, firstError) = await loadInterstitialAd(
        adapter: adapter, config: config)
      #expect(firstError == nil)
      _ = try #require(firstEventDelegate.interstitialAd)

      let (secondEventDelegate, error) = await loadInterstitialAd(adapter: adapter, config: config)

      #expect(error == nil)
      #expect(secondEventDelegate.interstitialAd != nil)
    }

    @Test func `Second ad load fails if previous ad is still loading for single zone ID`()
      async throws
    {
      fakeSDK.adService.shouldCompleteLoad = false
      let firstAdapter = GADMediationAdapterAppLovin()
      let secondAdapter = GADMediationAdapterAppLovin()
      let zoneID = "1234567890123457"
      let config = makeInterstitialConfiguration(zoneID: zoneID)
      await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
        fakeSDK.adService.onLoadAd = { _ in
          continuation.resume()
        }
        firstAdapter.loadInterstitial(for: config) { _, _ in
          AUTKMediationInterstitialAdEventDelegate()
        }
      }
      fakeSDK.adService.onLoadAd = nil

      let (eventDelegate, error) = await loadInterstitialAd(adapter: secondAdapter, config: config)

      withExtendedLifetime(firstAdapter) {}
      #expect(eventDelegate.interstitialAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.adAlreadyLoaded.rawValue)
    }

    @Test func `Second ad load succeeds after previous ad is shown and dismissed`() async throws {
      let zoneID = "1234567890123458"
      _ = try await loadAd(zoneID: zoneID)
      let displayDelegate = try #require(fakeSDK.interstitialAd.adDisplayDelegate)
      let ad = fakeSDK.adService.loadedAd
      displayDelegate.ad(ad, wasDisplayedIn: UIView())
      displayDelegate.ad(ad, wasHiddenIn: UIView())
      let config = makeInterstitialConfiguration(zoneID: zoneID)

      let (secondEventDelegate, error) = await loadInterstitialAd(config: config)

      #expect(error == nil)
      #expect(secondEventDelegate.interstitialAd != nil)
    }

    @Test func `Second ad load succeeds after previous ad failed to load`() async throws {
      let zoneID = "1234567890123459"
      let config = makeInterstitialConfiguration(zoneID: zoneID)
      fakeSDK.adService.shouldSucceedLoad = false
      fakeSDK.adService.loadErrorCode = 1001
      let (_, firstError) = await loadInterstitialAd(config: config)
      _ = try #require(firstError)
      fakeSDK.adService.shouldSucceedLoad = true

      let (secondEventDelegate, secondError) = await loadInterstitialAd(config: config)

      #expect(secondError == nil)
      #expect(secondEventDelegate.interstitialAd != nil)
    }

    // MARK: - Ad Show

    @Test func `Present calls show ad on AppLovin SDK`() async throws {
      let eventDelegate = try await loadAd()
      let rootViewController = UIViewController()

      eventDelegate.interstitialAd?.present(from: rootViewController)

      #expect(fakeSDK.interstitialAd.shownAds.count == 1)
      #expect(fakeSDK.interstitialAd.shownAds.first === fakeSDK.adService.loadedAd)
    }

    @Test func `Present when ad is not loaded does not call show ad`() {
      let config = AUTKMediationInterstitialAdConfiguration()
      let renderer = GADMWaterfallAppLovinInterstitialRenderer(adConfiguration: config)
      let rootViewController = UIViewController()

      renderer.present(from: rootViewController)

      #expect(fakeSDK.interstitialAd.shownAds.isEmpty)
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

    @Test func `Unhandled events result in no crash`() async throws {
      let eventDelegate = try await loadAd()
      let videoDelegate = try #require(fakeSDK.interstitialAd.adVideoPlaybackDelegate)
      let ad = fakeSDK.adService.loadedAd

      videoDelegate.videoPlaybackBegan(in: ad)
      videoDelegate.videoPlaybackEnded(in: ad, atPlaybackPercent: 98.0, fullyWatched: false)

      #expect(eventDelegate.didDismissFullScreenViewInvokeCount == 0)
    }

    private func makeInterstitialConfiguration(
      sdkKey: String? = AppLovinWaterfallInterstitialAdTests.testSDKKey,
      zoneID: String?
    ) -> AUTKMediationInterstitialAdConfiguration {
      let credentials = AUTKMediationCredentials()
      var settings: [String: String] = [:]
      if let sdkKey {
        settings[GADMAdapterAppLovinConstant.sdkKey] = sdkKey
      }
      if let zoneID {
        settings[GADMAdapterAppLovinConstant.zoneIdentifierKey] = zoneID
      }
      credentials.settings = settings
      let config = AUTKMediationInterstitialAdConfiguration()
      config.credentials = credentials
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
      zoneID: String? = nil,
      sourceLocation: SourceLocation = #_sourceLocation
    ) async throws -> AUTKMediationInterstitialAdEventDelegate {
      let config = makeInterstitialConfiguration(zoneID: zoneID)
      let (eventDelegate, error) = await loadInterstitialAd(config: config)
      #expect(error == nil, sourceLocation: sourceLocation)
      _ = try #require(eventDelegate.interstitialAd, sourceLocation: sourceLocation)
      return eventDelegate
    }
  }
}
