import AdapterUnitTestKit
import GoogleMobileAds
import MolocoSDK
import XCTest

@testable import MolocoAdapter

final class MolocoRewardedAdTest: XCTestCase {

  /// An ad unit ID used in testing.
  static let testAdUnitID = "12345"
  /// A bid response received by the adapter to load the ad.
  static let testBidResponse = "bid_response"

  func testRewardedLoadSuccess() {
    let molocoRewardedFactory = FakeMolocoRewardedFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoRewardedFactory: molocoRewardedFactory)
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse

    AUTKWaitAndAssertLoadRewardedAd(adapter, mediationAdConfig)
    XCTAssertEqual(molocoRewardedFactory.adUnitIDUsedToCreateMolocoAd, Self.testAdUnitID)
    XCTAssertEqual(
      molocoRewardedFactory.fakeMolocoRewarded?.bidResponseUsedToLoadMolocoAd, Self.testBidResponse
    )
  }

  func testRewardedLoadFailure_ifBidResponseIsMissing() {
    let molocoRewardedFactory = FakeMolocoRewardedFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoRewardedFactory: molocoRewardedFactory)
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials

    let expectedError = NSError(
      domain: MolocoConstants.adapterErrorDomain,
      code: MolocoAdapterErrorCode.nilBidResponse.rawValue)
    AUTKWaitAndAssertLoadRewardedAdFailure(adapter, mediationAdConfig, expectedError)
  }

  func testRewardedLoad_loadsWithTestAdUnitForTestRequest() {
    let molocoRewardedFactory = FakeMolocoRewardedFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoRewardedFactory: molocoRewardedFactory)
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.isTestRequest = true

    let expectedError = NSError(
      domain: MolocoConstants.adapterErrorDomain,
      code: MolocoAdapterErrorCode.nilBidResponse.rawValue)
    AUTKWaitAndAssertLoadRewardedAdFailure(adapter, mediationAdConfig, expectedError)
  }

  func testRewardedLoadFailure_ifAdUnitIdIsMissing() {
    let molocoRewardedFactory = FakeMolocoRewardedFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoRewardedFactory: molocoRewardedFactory)
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse

    let expectedError = NSError(
      domain: MolocoConstants.adapterErrorDomain,
      code: MolocoAdapterErrorCode.invalidAdUnitId.rawValue)
    AUTKWaitAndAssertLoadRewardedAdFailure(adapter, mediationAdConfig, expectedError)
  }

  func testRewardedLoadFailure_ifMolocoFailsToLoad() {
    let loadError = NSError(domain: "moloco_sdk_domain", code: 1002)
    let adapter = MolocoMediationAdapter(
      molocoRewardedFactory: FakeMolocoRewardedFactory(loadError: loadError))
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse

    AUTKWaitAndAssertLoadRewardedAdFailure(adapter, mediationAdConfig, loadError)
  }

  func testRewardedShowTriggersImpressionAndSubsequentLifecycleEvents() {
    let molocoRewardedFactory = FakeMolocoRewardedFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoRewardedFactory: molocoRewardedFactory)
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse
    let adEventDelegate = AUTKWaitAndAssertLoadRewardedAd(adapter, mediationAdConfig)

    adEventDelegate.rewardedAd?.present(from: UIViewController())
    MolocoTestUtils.flushMainThread(self)

    XCTAssertNil(adEventDelegate.didFailToPresentError)
    XCTAssertEqual(adEventDelegate.willPresentFullScreenViewInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.didDismissFullScreenViewInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.didStartVideoInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.didRewardUserInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.didEndVideoInvokeCount, 1)
  }

  func testRewardedRepeatedLoadSuccess_invokesCompletionOnceAndPreservesEventDelegate() throws {
    let molocoRewardedFactory = FakeMolocoRewardedFactory(loadError: nil)
    let adapter = MolocoMediationAdapter(molocoRewardedFactory: molocoRewardedFactory)
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse
    let adEventDelegate = AUTKMediationRewardedAdEventDelegate()
    var loadedAd: MediationRewardedAd?
    var completionInvokeCount = 0
    let loadExpectation = expectation(description: "Rewarded ad loaded.")
    adapter.loadRewardedAd(for: mediationAdConfig) { ad, error in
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
    let fakeRewarded = try XCTUnwrap(molocoRewardedFactory.fakeMolocoRewarded)
    let rewardedAd = try XCTUnwrap(loadedAd)
    let viewController = UIViewController()

    fakeRewarded.rewardedDelegate?.didLoad(ad: fakeRewarded)
    rewardedAd.present(from: viewController)
    MolocoTestUtils.flushMainThread(self)

    XCTAssertEqual(completionInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.willPresentFullScreenViewInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.didDismissFullScreenViewInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.didStartVideoInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.didRewardUserInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.didEndVideoInvokeCount, 1)
  }

  func testRewardedShowFailurePopulatesPresentError() {
    let showError = NSError(domain: "moloco_sdk_domain", code: 1003)
    let molocoRewardedFactory = FakeMolocoRewardedFactory(loadError: nil, showError: showError)
    let adapter = MolocoMediationAdapter(molocoRewardedFactory: molocoRewardedFactory)
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse
    let adEventDelegate = AUTKWaitAndAssertLoadRewardedAd(adapter, mediationAdConfig)

    adEventDelegate.rewardedAd?.present(from: UIViewController())
    MolocoTestUtils.flushMainThread(self)

    XCTAssertNotNil(adEventDelegate.didFailToPresentError)
    let didFailToPresentError = (adEventDelegate.didFailToPresentError as? NSError)
    XCTAssertEqual(didFailToPresentError?.domain, "moloco_sdk_domain")
    XCTAssertEqual(didFailToPresentError?.code, 1003)
    XCTAssertEqual(adEventDelegate.willPresentFullScreenViewInvokeCount, 1)
    XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.didDismissFullScreenViewInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.didStartVideoInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.didRewardUserInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.didEndVideoInvokeCount, 0)
  }

  func testRewardedShowFailureWhenNotReady() {
    let molocoRewardedFactory = FakeMolocoRewardedFactory(loadError: nil, isReadyToBeShown: false)
    let adapter = MolocoMediationAdapter(molocoRewardedFactory: molocoRewardedFactory)
    let mediationAdConfig = AUTKMediationRewardedAdConfiguration()
    let credentials = AUTKMediationCredentials()
    credentials.settings = [MolocoConstants.adUnitIdKey: Self.testAdUnitID]
    mediationAdConfig.credentials = credentials
    mediationAdConfig.bidResponse = Self.testBidResponse
    let adEventDelegate = AUTKWaitAndAssertLoadRewardedAd(adapter, mediationAdConfig)

    adEventDelegate.rewardedAd?.present(from: UIViewController())
    MolocoTestUtils.flushMainThread(self)

    XCTAssertNotNil(adEventDelegate.didFailToPresentError)
    let didFailToPresentError = (adEventDelegate.didFailToPresentError as? NSError)
    XCTAssertEqual(didFailToPresentError?.domain, MolocoConstants.adapterErrorDomain)
    XCTAssertEqual(didFailToPresentError?.code, MolocoAdapterErrorCode.adNotReadyForShow.rawValue)
    XCTAssertEqual(adEventDelegate.willPresentFullScreenViewInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.didDismissFullScreenViewInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.didStartVideoInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.didRewardUserInvokeCount, 0)
    XCTAssertEqual(adEventDelegate.didEndVideoInvokeCount, 0)
  }

}
