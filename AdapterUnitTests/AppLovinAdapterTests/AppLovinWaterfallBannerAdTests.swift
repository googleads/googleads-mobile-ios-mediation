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
  struct AppLovinWaterfallBannerAdTests {
    // AppLovin expects an SDK Key of 86 characters.
    private static let testSDKKey =
      "12345678901234567890123456789012345678901234567890123456789012345678901234567890123456"
    // AppLovin expects a zone ID of 16 characters.
    private static let testZoneID = "1234567890123456"

    private let fakeSDK: FakeAppLovinSDK

    init() {
      AppLovinAdapterTestSuites.resetRequestConfiguration()
      AppLovinEnvironment.current = .live
      AppLovinEnvironment.current.userInterfaceIdiom = { .phone }
      let sdk = FakeAppLovinSDK()
      self.fakeSDK = sdk
      AppLovinEnvironment.current.sharedSDK = { sdk }
    }

    // MARK: - Ad Load Events

    @Test func `Load banner ad without zone ID succeeds`() async {
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: nil)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
      #expect(fakeSDK.adService.loadedAdSize == ALAdSize.banner)
      #expect(fakeSDK.adService.loadedZoneIdentifier == nil)
      #expect(fakeSDK.bannerAdView.renderedAd === fakeSDK.adService.loadedAd)
    }

    @Test func `Load banner ad with zone ID succeeds`() async {
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
      #expect(fakeSDK.adService.loadedZoneIdentifier == Self.testZoneID)
      #expect(fakeSDK.adService.loadedAdSize == nil)
      #expect(fakeSDK.bannerAdView.renderedAd === fakeSDK.adService.loadedAd)
    }

    @Test func `Load MREC banner ad without zone ID succeeds`() async {
      let config = makeBannerConfiguration(adSize: AdSizeMediumRectangle, zoneID: nil)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
      #expect(fakeSDK.adService.loadedAdSize == ALAdSize.mrec)
      #expect(fakeSDK.adService.loadedZoneIdentifier == nil)
      #expect(fakeSDK.bannerAdView.renderedAd === fakeSDK.adService.loadedAd)
    }

    @Test func `Load MREC banner ad with zone ID succeeds`() async {
      let config = makeBannerConfiguration(adSize: AdSizeMediumRectangle, zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
      #expect(fakeSDK.adService.loadedZoneIdentifier == Self.testZoneID)
      #expect(fakeSDK.adService.loadedAdSize == nil)
      #expect(fakeSDK.bannerAdView.renderedAd === fakeSDK.adService.loadedAd)
    }

    @Test func `Load leaderboard banner ad without zone ID succeeds on iPad`() async {
      AppLovinEnvironment.current.userInterfaceIdiom = { .pad }
      let config = makeBannerConfiguration(adSize: AdSizeLeaderboard, zoneID: nil)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
      #expect(fakeSDK.adService.loadedAdSize == ALAdSize.leader)
      #expect(fakeSDK.adService.loadedZoneIdentifier == nil)
      #expect(fakeSDK.bannerAdView.renderedAd === fakeSDK.adService.loadedAd)
    }

    @Test func `Load leaderboard banner ad with zone ID succeeds on iPad`() async {
      AppLovinEnvironment.current.userInterfaceIdiom = { .pad }
      let config = makeBannerConfiguration(adSize: AdSizeLeaderboard, zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
      #expect(fakeSDK.adService.loadedZoneIdentifier == Self.testZoneID)
      #expect(fakeSDK.adService.loadedAdSize == nil)
      #expect(fakeSDK.bannerAdView.renderedAd === fakeSDK.adService.loadedAd)
    }

    @Test func `Load banner ad sets frame to closest size`() async {
      let requestedSize = adSizeFor(cgSize: CGSize(width: 350, height: 55))
      // AdSizeBanner (320x50) is the closest valid AppLovin ad size for 350x55.
      let expectedCGSize = cgSize(for: AdSizeBanner)
      let config = makeBannerConfiguration(adSize: requestedSize, zoneID: nil)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
      #expect(fakeSDK.adService.loadedAdSize == ALAdSize.banner)
      #expect(
        fakeSDK.bannerAdView.frame
          == CGRect(x: 0, y: 0, width: expectedCGSize.width, height: expectedCGSize.height))
    }

    @Test func `Repeated didLoad preserves event delegate`() async throws {
      let eventDelegate = try await loadAdAndAssertLoadSuccess()
      let loadDelegate = try #require(fakeSDK.adService.capturedLoadDelegate)
      let displayDelegate = try #require(fakeSDK.bannerAdView.adDisplayDelegate)
      let ad = fakeSDK.adService.loadedAd

      loadDelegate.adService(fakeSDK.adService.adServiceToken, didLoad: ad)
      displayDelegate.ad(ad, wasDisplayedIn: fakeSDK.bannerAdView)
      displayDelegate.ad(ad, wasClickedIn: fakeSDK.bannerAdView)

      #expect(eventDelegate.reportImpressionInvokeCount == 1)
      #expect(eventDelegate.reportClickInvokeCount == 1)
    }

    @Test func `Load fails if AppLovin fails to load`() async throws {
      fakeSDK.adService.shouldSucceedLoad = false
      fakeSDK.adService.loadErrorCode = 1001
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.sdkErrorDomain)
      #expect(nsError.code == 1001)
    }

    @Test func `Load fails if size is not supported by AppLovin`() async throws {
      let config = makeBannerConfiguration(adSize: AdSizeSkyscraper, zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.bannerSizeMismatch.rawValue)
    }

    @Test func `Load fails for invalid AppLovin zone ID`() async throws {
      // AppLovin expects a zone ID of 16 characters.
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: "12")

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.invalidServerParameters.rawValue)
    }

    @Test func `Load fails if AppLovin SDK key is absent`() async throws {
      let config = makeBannerConfiguration(
        sdkKey: nil, adSize: AdSizeBanner, zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.missingSDKKey.rawValue)
    }

    @Test func `Load fails if ALSdk shared returns nil`() async throws {
      AppLovinEnvironment.current.sharedSDK = { nil }
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: Self.testZoneID)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.appLovinSDKNotInitialized.rawValue)
    }

    // MARK: - Child Tag and Under-Age Tag Effects

    @Test func `Load succeeds if child tag is nil and under age tag is nil`() async {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = nil
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = nil
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: nil)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
    }

    @Test func `Load succeeds if child tag is nil and under age tag is false`() async {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = nil
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = false
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: nil)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
    }

    @Test func `Load fails if child tag is nil and under age tag is true`() async throws {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = nil
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = true
      let config = AUTKMediationBannerAdConfiguration()

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load succeeds if child tag is false and under age tag is nil`() async {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = false
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = nil
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: nil)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
    }

    @Test func `Load succeeds if child tag is false and under age tag is false`() async {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = false
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = false
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: nil)

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(error == nil)
      #expect(eventDelegate.bannerAd != nil)
    }

    @Test func `Load fails if child tag is false and under age tag is true`() async throws {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = false
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = true
      let config = AUTKMediationBannerAdConfiguration()

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if child tag is true and under age tag is nil`() async throws {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = true
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = nil
      let config = AUTKMediationBannerAdConfiguration()

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if child tag is true and under age tag is false`() async throws {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = true
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = false
      let config = AUTKMediationBannerAdConfiguration()

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if child tag is true and under age tag is true`() async throws {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = true
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = true
      let config = AUTKMediationBannerAdConfiguration()

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Load fails if user is tagged as child with age restricted treatment`() async throws
    {
      MobileAds.shared.requestConfiguration.ageRestrictedTreatment = .child
      let config = AUTKMediationBannerAdConfiguration()

      let (eventDelegate, error) = await loadBannerAd(config: config)

      #expect(eventDelegate.bannerAd == nil)
      let nsError = try #require(error)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    // MARK: - Ad View

    @Test func `Get view returns AppLovin banner ad view`() async throws {
      let eventDelegate = try await loadAdAndAssertLoadSuccess()

      let bannerView = eventDelegate.bannerAd?.view

      #expect(bannerView === fakeSDK.bannerAdView)
    }

    // MARK: - Ad Lifecycle Events

    @Test func `Ad displayed reports impression`() async throws {
      let eventDelegate = try await loadAdAndAssertLoadSuccess()
      let displayDelegate = try #require(fakeSDK.bannerAdView.adDisplayDelegate)

      displayDelegate.ad(fakeSDK.adService.loadedAd, wasDisplayedIn: fakeSDK.bannerAdView)

      #expect(eventDelegate.reportImpressionInvokeCount == 1)
    }

    @Test func `Ad failed to display reports present error`() async throws {
      let eventDelegate = try await loadAdAndAssertLoadSuccess()
      let eventViewDelegate = try #require(fakeSDK.bannerAdView.adEventDelegate)

      eventViewDelegate.ad?(
        fakeSDK.adService.loadedAd,
        didFailToDisplayIn: fakeSDK.bannerAdView.asALAdView,
        withError: .unspecified
      )

      let error = try #require(eventDelegate.didFailToPresentError as NSError?)
      #expect(error.code == ALAdViewDisplayErrorCode.unspecified.rawValue)
      #expect(error.domain == GADMAdapterAppLovinConstant.sdkErrorDomain)
    }

    @Test func `Ad click reports click`() async throws {
      let eventDelegate = try await loadAdAndAssertLoadSuccess()
      let displayDelegate = try #require(fakeSDK.bannerAdView.adDisplayDelegate)

      displayDelegate.ad(fakeSDK.adService.loadedAd, wasClickedIn: fakeSDK.bannerAdView)

      #expect(eventDelegate.reportClickInvokeCount == 1)
    }

    @Test func `Did present fullscreen reports will present fullscreen`() async throws {
      let eventDelegate = try await loadAdAndAssertLoadSuccess()
      let eventViewDelegate = try #require(fakeSDK.bannerAdView.adEventDelegate)

      eventViewDelegate.ad?(
        fakeSDK.adService.loadedAd,
        didPresentFullscreenFor: fakeSDK.bannerAdView.asALAdView
      )

      #expect(eventDelegate.willPresentFullScreenViewInvokeCount == 1)
    }

    @Test func `Did dismiss fullscreen reports did dismiss fullscreen`() async throws {
      let eventDelegate = try await loadAdAndAssertLoadSuccess()
      let eventViewDelegate = try #require(fakeSDK.bannerAdView.adEventDelegate)

      eventViewDelegate.ad?(
        fakeSDK.adService.loadedAd,
        didDismissFullscreenFor: fakeSDK.bannerAdView.asALAdView
      )

      #expect(eventDelegate.didDismissFullScreenViewInvokeCount == 1)
    }

    @Test func `Unhandled events result in no crash`() async throws {
      let eventDelegate = try await loadAdAndAssertLoadSuccess()
      let displayDelegate = try #require(fakeSDK.bannerAdView.adDisplayDelegate)
      let eventViewDelegate = try #require(fakeSDK.bannerAdView.adEventDelegate)
      let ad = fakeSDK.adService.loadedAd
      let adView = fakeSDK.bannerAdView.asALAdView

      displayDelegate.ad(ad, wasHiddenIn: fakeSDK.bannerAdView)
      eventViewDelegate.ad?(ad, willDismissFullscreenFor: adView)
      eventViewDelegate.ad?(ad, willLeaveApplicationFor: adView)

      #expect(eventDelegate.reportImpressionInvokeCount == 0)
      #expect(eventDelegate.reportClickInvokeCount == 0)
    }

    private func makeBannerConfiguration(
      sdkKey: String? = AppLovinWaterfallBannerAdTests.testSDKKey,
      adSize: AdSize,
      zoneID: String?
    ) -> AUTKMediationBannerAdConfiguration {
      let credentials = AUTKMediationCredentials()
      var settings: [String: String] = [:]
      if let sdkKey {
        settings[GADMAdapterAppLovinConstant.sdkKey] = sdkKey
      }
      if let zoneID {
        settings[GADMAdapterAppLovinConstant.zoneIdentifierKey] = zoneID
      }
      credentials.settings = settings
      let config = AUTKMediationBannerAdConfiguration()
      config.credentials = credentials
      config.adSize = adSize
      return config
    }

    private func loadBannerAd(
      adapter: GADMediationAdapterAppLovin = GADMediationAdapterAppLovin(),
      config: AUTKMediationBannerAdConfiguration
    ) async -> (eventDelegate: AUTKMediationBannerAdEventDelegate, error: NSError?) {
      let eventDelegate = AUTKMediationBannerAdEventDelegate()
      let error: NSError? = await withCheckedContinuation { continuation in
        adapter.loadBanner(for: config) { ad, error in
          if error == nil {
            eventDelegate.bannerAd = ad
          }
          continuation.resume(returning: error as NSError?)
          return eventDelegate
        }
      }
      withExtendedLifetime(adapter) {}
      return (eventDelegate, error)
    }

    private func loadAdAndAssertLoadSuccess(
      sourceLocation: SourceLocation = #_sourceLocation
    ) async throws -> AUTKMediationBannerAdEventDelegate {
      let config = makeBannerConfiguration(adSize: AdSizeBanner, zoneID: nil)
      let (eventDelegate, error) = await loadBannerAd(config: config)
      #expect(error == nil, sourceLocation: sourceLocation)
      _ = try #require(eventDelegate.bannerAd, sourceLocation: sourceLocation)
      return eventDelegate
    }
  }
}
