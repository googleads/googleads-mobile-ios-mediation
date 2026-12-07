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

import AdapterUnitTestKit
import BidMachine
import Testing
import XCTest

@testable import GoogleBidMachineAdapter

@MainActor
@Suite("BidMachine adapter RTB banner")
final class BidMachineRTBBannerAdTests {

  let client: FakeBidMachineClient

  init() {
    client = FakeBidMachineClient()
    BidMachineClientFactory.debugClient = client
  }

  @Test("RTB banner ad load succeeds")
  func load_succeeds() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.watermark = "test watermark".data(using: .utf8)
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
  }

  @Test("RTB banner ad load succeeds for MREC size")
  func load_succeeds_forMREC() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.watermark = "test watermark".data(using: .utf8)
    adConfig.adSize = AdSizeMediumRectangle
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
  }

  @Test("RTB banner ad load succeeds for leaderboard size")
  func load_succeeds_forLeaderboard() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.watermark = "test watermark".data(using: .utf8)
    adConfig.adSize = AdSizeLeaderboard
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
  }

  @Test("RTB adaptive banner frames view to the creative size returned by BidMachine")
  func load_forAdaptiveBanner_framesToBannerSize() async {
    let creativeSize = CGSize(width: 320, height: 50)
    client.bannerSize = creativeSize
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.watermark = "test watermark".data(using: .utf8)
    adConfig.adSize = inlineAdaptiveBanner(width: 320, maxHeight: 100)
    let adapter = BidMachineAdapter()

    let eventDelegate = AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
    // The adapter dispatches the load in a main actor task. Yield until the task runs.
    for _ in 0..<100 where eventDelegate.bannerAd == nil {
      await Task.yield()
    }
    #expect(eventDelegate.bannerAd?.view.frame == CGRect(origin: .zero, size: creativeSize))
  }

  @Test("Banner falls back to requested ad size when BidMachine banner size is zero")
  func load_whenBannerSizeIsZero_fallsBackToRequestedSize() async {
    client.bannerSize = .zero
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.watermark = "test watermark".data(using: .utf8)
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    let eventDelegate = AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
    // The adapter dispatches the load in a main actor task. Yield until the task runs.
    for _ in 0..<100 where eventDelegate.bannerAd == nil {
      await Task.yield()
    }
    #expect(eventDelegate.bannerAd?.view.frame == CGRect(origin: .zero, size: AdSizeBanner.size))
  }

  @Test("AdSize maps standard and adaptive sizes to BidMachine BannerSize")
  func toBannerSize_mapsStandardAndAdaptiveSizes() {
    #expect(AdSizeBanner.toBannerSize() == .banner)
    #expect(AdSizeMediumRectangle.toBannerSize() == .mrec)
    #expect(AdSizeLeaderboard.toBannerSize() == .leaderboard)
    #expect(
      inlineAdaptiveBanner(width: 320, maxHeight: 100).toBannerSize()
        == .adaptive(width: 320, maxHeight: 100))
  }

  @Test("RTB banner ad load fails for failing to create a request config")
  func load_fails_whenBidMachineFailsToCreateRequestConfig() async {
    client.shouldBidMachineSucceedCreatingRequestConfig = false

    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAdFailure(
      adapter, adConfig, NSError(domain: "com.test.domain", code: 12345))
  }

  @Test("RTB banner ad load fails for failing to create an ad")
  func load_fails_whenBidMachineFailsToCreateAd() async {
    client.shouldBidMachineSucceedCreatingAd = false

    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAdFailure(
      adapter, adConfig, NSError(domain: "com.test.domain", code: 12345))
  }

  @Test("RTB banner ad load fails for failing to return an ad")
  func load_fails_whenBidMachineFailsToReturnAd() async {
    client.shouldBidMachineSucceedLoadingAd = false

    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAdFailure(
      adapter, adConfig, NSError(domain: "com.test.domain", code: 12345))
  }

  @Test("Impression count")
  func impression_count() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.watermark = "test watermark".data(using: .utf8)
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    let eventDelegate = AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
    XCTAssertNotNil(eventDelegate.bannerAd)
    let adDelegate: BidMachine.BannerViewDelegate? = adapter.bannerAdLoader
    adDelegate?.didTrackImpression(client.bannerAd)
    XCTAssertEqual(eventDelegate.reportImpressionInvokeCount, 1)
  }

  @Test("Click count")
  func click_count() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.bidResponse = "test response"
    adConfig.watermark = "test watermark".data(using: .utf8)
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    let eventDelegate = AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
    XCTAssertNotNil(eventDelegate.bannerAd)
    let adDelegate: BidMachine.BannerViewDelegate? = adapter.bannerAdLoader
    adDelegate?.didClick(client.bannerAd)
    XCTAssertEqual(eventDelegate.reportClickInvokeCount, 1)
  }

}

@MainActor
@Suite("BidMachine adapter waterll banner")
final class BidMachineWaterfallBannerAdTests {

  let client: FakeBidMachineClient

  init() {
    client = FakeBidMachineClient()
    BidMachineClientFactory.debugClient = client
  }

  @Test("Waterfall banner ad load succeeds for banner size")
  func load_succeeds_forBanner() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
  }

  @Test("Waterfall banner ad load succeeds for medium rectangle")
  func load_succeeds_forMREC() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.adSize = AdSizeMediumRectangle
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
  }

  @Test("Waterfall banner ad load succeeds for leaderboard")
  func load_succeeds_forLeaderboard() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.adSize = AdSizeLeaderboard
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
  }

  @Test("Waterfall banner ad load forwards the placement ID from the ad configuration")
  func load_forwardsPlacementId_whenAdConfigurationContainsPlacementId() async {
    BidMachineClientFactory.debugClient = client
    let credentials = AUTKMediationCredentials()
    credentials.settings = ["placement_id": "test_placement_id"]
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.credentials = credentials
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
    // The adapter dispatches the load in a main actor task. Yield until the task runs.
    for _ in 0..<100 where client.placementId == nil {
      await Task.yield()
    }
    #expect(client.placementId == "test_placement_id")
  }

  @Test("Waterfall banner ad load fails for failing to create a request config")
  func load_fails_whenBidMachineFailsToCreateRequestConfig() async {
    client.shouldBidMachineSucceedCreatingRequestConfig = false

    let adConfig = AUTKMediationBannerAdConfiguration()
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAdFailure(
      adapter, adConfig, NSError(domain: "com.test.domain", code: 12345))
  }

  @Test("Waterfall banner ad load fails for failing to create an ad")
  func load_fails_whenBidMachineFailsToCreateAd() async {
    client.shouldBidMachineSucceedCreatingAd = false

    let adConfig = AUTKMediationBannerAdConfiguration()
    let adapter = BidMachineAdapter()

    AUTKWaitAndAssertLoadBannerAdFailure(
      adapter, adConfig, NSError(domain: "com.test.domain", code: 12345))
  }

  @Test("Impression count")
  func impression_count() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    let eventDelegate = AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
    XCTAssertNotNil(eventDelegate.bannerAd)
    let adDelegate: BidMachine.BannerViewDelegate? = adapter.bannerAdLoader
    adDelegate?.didTrackImpression(client.bannerAd)
    XCTAssertEqual(eventDelegate.reportImpressionInvokeCount, 1)
  }

  @Test("Click count")
  func click_count() async {
    let adConfig = AUTKMediationBannerAdConfiguration()
    adConfig.adSize = AdSizeBanner
    let adapter = BidMachineAdapter()

    let eventDelegate = AUTKWaitAndAssertLoadBannerAd(adapter, adConfig)
    XCTAssertNotNil(eventDelegate.bannerAd)
    let adDelegate: BidMachine.BannerViewDelegate? = adapter.bannerAdLoader
    adDelegate?.didClick(client.bannerAd)
    XCTAssertEqual(eventDelegate.reportClickInvokeCount, 1)
  }

}
