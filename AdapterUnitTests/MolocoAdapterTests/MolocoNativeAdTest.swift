import AdapterUnitTestKit
import GoogleMobileAds
import MolocoSDK
import XCTest

@testable import MolocoAdapter

final class MolocoNativeAdTest: XCTestCase {

  /// An ad unit ID used in testing.
  static let testAdUnitID = "12345"
  /// A bid response received by the adapter to load the ad.
  static let testBidResponse = "bid_response"

  func loadNativeAd(
    nativeAssets: FakeMolocoNativeAdAssests = FakeMolocoNativeAdAssests()
  ) -> AUTKMediationNativeAdEventDelegate {
    let molocoNativeFactory = FakeMolocoNativeFactory(loadError: nil, nativeAssets: nativeAssets)
    let adapter = MolocoMediationAdapter(molocoNativeFactory: molocoNativeFactory)
    let mediationAdConfig = AUTKMediationNativeAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse

    let nativeAdEventDelegate = AUTKWaitAndAssertLoadNativeAd(adapter, mediationAdConfig)
    XCTAssertEqual(molocoNativeFactory.adUnitIDUsedToCreateMolocoAd, Self.testAdUnitID)
    XCTAssertEqual(
      molocoNativeFactory.fakeMolocoNative?.bidResponseUsedToLoadMolocoAd, Self.testBidResponse
    )
    return nativeAdEventDelegate
  }

  func testNativeLoadSuccess() {
    XCTAssertNotNil(loadNativeAd())
  }

  func testNativeLoadFailure_ifBidResponseIsMissing() {
    let molocoNativeFactory = FakeMolocoNativeFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoNativeFactory: molocoNativeFactory)
    let mediationAdConfig = AUTKMediationNativeAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials

    let expectedError = NSError(
      domain: MolocoConstants.adapterErrorDomain,
      code: MolocoAdapterErrorCode.nilBidResponse.rawValue)
    AUTKWaitAndAssertLoadNativeAdFailure(adapter, mediationAdConfig, expectedError)
  }

  func testNativeLoad_loadsWithTestAdUnitForTestRequest() {
    let molocoNativeFactory = FakeMolocoNativeFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoNativeFactory: molocoNativeFactory)
    let mediationAdConfig = AUTKMediationNativeAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.isTestRequest = true

    let expectedError = NSError(
      domain: MolocoConstants.adapterErrorDomain,
      code: MolocoAdapterErrorCode.nilBidResponse.rawValue)
    AUTKWaitAndAssertLoadNativeAdFailure(adapter, mediationAdConfig, expectedError)
  }

  func testNativeLoadFailure_ifAdUnitIdIsMissing() {
    let molocoNativeFactory = FakeMolocoNativeFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoNativeFactory: molocoNativeFactory)
    let mediationAdConfig = AUTKMediationNativeAdConfiguration()
    let credentials = AUTKMediationCredentials()
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse

    let expectedError = NSError(
      domain: MolocoConstants.adapterErrorDomain,
      code: MolocoAdapterErrorCode.invalidAdUnitId.rawValue)
    AUTKWaitAndAssertLoadNativeAdFailure(adapter, mediationAdConfig, expectedError)
  }

  func testNativeLoadFailure_ifMolocoFailsToLoad() {
    let loadError = NSError(domain: "moloco_sdk_domain", code: 1002)
    let adapter = MolocoMediationAdapter(
      molocoNativeFactory: FakeMolocoNativeFactory(loadError: loadError))
    let mediationAdConfig = AUTKMediationNativeAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse

    AUTKWaitAndAssertLoadNativeAdFailure(adapter, mediationAdConfig, loadError)
  }

  func testNativeAdCorrectlyTriggersImpressionAndClick() {
    let molocoNativeFactory = FakeMolocoNativeFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoNativeFactory: molocoNativeFactory)
    let mediationAdConfig = AUTKMediationNativeAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse
    let adEventDelegate = AUTKWaitAndAssertLoadNativeAd(adapter, mediationAdConfig)
    MolocoTestUtils.flushMainThread(self)
    XCTAssertNotNil(adEventDelegate)
    adEventDelegate.nativeAd?.didRecordImpression?()
    adEventDelegate.nativeAd?.didRecordClickOnAsset?(
      with: .bodyAsset, view: UIView(), viewController: UIViewController())

    XCTAssertNil(adEventDelegate.didFailToPresentError)
    XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 1)
  }

  func testNativeRepeatedLoadSuccess_invokesCompletionOnceAndPreservesEventDelegate() throws {
    let molocoNativeFactory = FakeMolocoNativeFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoNativeFactory: molocoNativeFactory)
    let mediationAdConfig = AUTKMediationNativeAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse
    let adEventDelegate = AUTKMediationNativeAdEventDelegate()
    var loadedAd: MediationNativeAd?
    var completionInvokeCount = 0
    let loadExpectation = expectation(description: "Native ad loaded.")
    adapter.loadNativeAd(for: mediationAdConfig) { ad, error in
      completionInvokeCount += 1
      guard completionInvokeCount == 1 else {
        // Mimic GMA SDK returning nil on duplicate completion invocations.
        return nil
      }
      XCTAssertNotNil(ad)
      XCTAssertNil(error)
      loadedAd = ad
      loadExpectation.fulfill()
      return adEventDelegate
    }
    wait(for: [loadExpectation], timeout: AUTKExpectationTimeout)
    let fakeNative = try XCTUnwrap(molocoNativeFactory.fakeMolocoNative)
    let nativeAd = try XCTUnwrap(loadedAd)
    let view = UIView()
    let viewController = UIViewController()

    fakeNative.nativeDelegate?.didLoad(ad: fakeNative)
    nativeAd.didRecordImpression?()
    nativeAd.didRecordClickOnAsset?(with: .bodyAsset, view: view, viewController: viewController)

    XCTAssertEqual(completionInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 1)
  }

  func testIcon() {
    let eventDelegate = loadNativeAd()
    let nativeAd = eventDelegate.nativeAd
    XCTAssertTrue(nativeAd?.icon is NativeAdImage)
  }

  func testImagesIsNil() {
    let eventDelegate = loadNativeAd()
    let nativeAd = eventDelegate.nativeAd
    XCTAssertNil(nativeAd?.images ?? nil)
  }

  func testMediaView() throws {
    let expectedVideoView = UIView()
    let fallbackMediaView = UIView()
    let assets = FakeMolocoNativeAdAssests(
      videoView: expectedVideoView, mediaView: fallbackMediaView)
    let eventDelegate = loadNativeAd(nativeAssets: assets)
    let nativeAd = try XCTUnwrap(eventDelegate.nativeAd)
    let firstMediaView = try XCTUnwrap(nativeAd.mediaView ?? nil)
    let secondMediaView = try XCTUnwrap(nativeAd.mediaView ?? nil)
    XCTAssertTrue(firstMediaView === expectedVideoView)
    XCTAssertTrue(secondMediaView === expectedVideoView)
    XCTAssertTrue(nativeAd.hasVideoContent ?? false)
  }

  func testMediaViewFallsBackToAssetsMediaViewWhenVideoViewIsNil() throws {
    let expectedMediaView = UIView()
    let assets = FakeMolocoNativeAdAssests(videoView: nil, mediaView: expectedMediaView)
    let eventDelegate = loadNativeAd(nativeAssets: assets)
    let nativeAd = try XCTUnwrap(eventDelegate.nativeAd)
    XCTAssertNil(nativeAd.images ?? nil)
    let firstMediaView = try XCTUnwrap(nativeAd.mediaView ?? nil)
    let secondMediaView = try XCTUnwrap(nativeAd.mediaView ?? nil)
    XCTAssertTrue(firstMediaView === expectedMediaView)
    XCTAssertTrue(secondMediaView === expectedMediaView)
    XCTAssertTrue(nativeAd.hasVideoContent ?? false)
  }

  func testHeadline() {
    let eventDelegate = loadNativeAd()
    let nativeAd = eventDelegate.nativeAd
    XCTAssertEqual(nativeAd?.headline, FakeAssetValues.title)
  }

  func testBody() {
    let eventDelegate = loadNativeAd()
    let nativeAd = eventDelegate.nativeAd
    XCTAssertEqual(nativeAd?.body, FakeAssetValues.description)
  }

  func testCallToAction() {
    let eventDelegate = loadNativeAd()
    let nativeAd = eventDelegate.nativeAd
    XCTAssertEqual(nativeAd?.callToAction, FakeAssetValues.ctaTitle)
  }

  func testAdvertiser() {
    let eventDelegate = loadNativeAd()
    let nativeAd = eventDelegate.nativeAd
    XCTAssertEqual(nativeAd?.advertiser, FakeAssetValues.sponsorText)
  }

  func testStarRating() {
    let eventDelegate = loadNativeAd()
    let nativeAd = eventDelegate.nativeAd
    XCTAssertEqual(nativeAd?.starRating?.doubleValue, FakeAssetValues.rating)
  }

  func testHandlesUserImpressions() {
    let eventDelegate = loadNativeAd()

    let nativeAd = eventDelegate.nativeAd
    XCTAssertTrue(nativeAd?.handlesUserImpressions?() ?? false)
  }

  func testUnusedNativeAdMetaData() {
    let eventDelegate = loadNativeAd()
    let nativeAd = eventDelegate.nativeAd

    XCTAssertNil(nativeAd?.adChoicesView)
    XCTAssertNil(nativeAd?.extraAssets)
    XCTAssertNil(nativeAd?.price)
    XCTAssertNil(nativeAd?.store)
  }

}
