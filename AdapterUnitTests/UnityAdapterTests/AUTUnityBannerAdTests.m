#import "GADMediationAdapterUnity.h"

#import <AdapterUnitTestKit/AUTKAdConfiguration.h>
#import <AdapterUnitTestKit/AUTKConstants.h>
#import <AdapterUnitTestKit/AUTKMediationBannerAdLoadAssertions.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <OCMock/OCMock.h>
#import <UnityAds/UnityAds.h>

#import "AUTUnityTestCase.h"
#import "GADMAdapterUnityConstants.h"
#import "GADMAdapterUnityUtils.h"
#import "GADUnityRouter.h"

@interface AUTUnityBannerAdTests : AUTUnityTestCase
@end

@implementation AUTUnityBannerAdTests

- (void)setUp {
  [super setUp];
  OCMStub(ClassMethod([self.unityAdsClassMock isInitialized])).andReturn(YES);
}


- (void)loadWaterfallBannerAd {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeBanner.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  OCMStub([bannerView loadWithOptions:OCMOCK_ANY]).andDo(^(NSInvocation *invocation) {
    [bannerView.delegate bannerViewDidLoad:bannerView];
  });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;

  AUTKWaitAndAssertLoadBannerAd(self.adapter, configuration);

  id<GADMediationBannerAd> bannerAd = (id<GADMediationBannerAd>)self.adapter;
  XCTAssertEqualObjects(bannerAd.view, bannerView);
}

- (void)testLoadWaterfallBannerAdUpdatesPrivacyPreferences {
  id adapterClassMock = OCMClassMock([GADMediationAdapterUnity class]);
  OCMExpect(OCMClassMethod([adapterClassMock updatePrivacyPreferences]));

  [self loadWaterfallBannerAd];

  OCMVerifyAll(adapterClassMock);
  [adapterClassMock stopMocking];
}

- (void)loadBiddingBannerAd {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeBanner.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  OCMStub([bannerView loadWithOptions:[OCMArg checkWithBlock:^BOOL(id value) {
                        XCTAssertTrue([value isKindOfClass:[UADSLoadOptions class]]);
                        UADSLoadOptions *options = (UADSLoadOptions *)value;
                        return [options.adMarkup isEqualToString:AUTUnityBidResponse] &&
                               [options.dictionary[@"watermark"]
                                   isEqualToString:AUTUnityWatermarkBase64];
                      }]])
      .andDo(^(NSInvocation *invocation) {
        [bannerView.delegate bannerViewDidLoad:bannerView];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.bidResponse = AUTUnityBidResponse;
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;
  configuration.watermark = [[NSData alloc] initWithBase64EncodedString:AUTUnityWatermarkBase64
                                                                options:0];
  AUTKWaitAndAssertLoadBannerAd(self.adapter, configuration);

  id<GADMediationBannerAd> bannerAd = (id<GADMediationBannerAd>)self.adapter;
  XCTAssertEqualObjects(bannerAd.view, bannerView);
}

- (void)testLoadBiddingBannerAdUpdatesPrivacyPreferences {
  id adapterClassMock = OCMClassMock([GADMediationAdapterUnity class]);
  OCMExpect(OCMClassMethod([adapterClassMock updatePrivacyPreferences]));

  [self loadBiddingBannerAd];

  OCMVerifyAll(adapterClassMock);
  [adapterClassMock stopMocking];
}

- (void)testLoadBiddingBannerAdWithEmptySignal {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeBanner.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  OCMStub([bannerView loadWithOptions:[OCMArg checkWithBlock:^BOOL(id value) {
                        XCTAssertTrue([value isKindOfClass:[UADSLoadOptions class]]);
                        UADSLoadOptions *options = (UADSLoadOptions *)value;
                        return [options.adMarkup isEqualToString:@""];
                      }]])
      .andDo(^(NSInvocation *invocation) {
        [bannerView.delegate bannerViewDidLoad:bannerView];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.bidResponse = @"";
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;
  AUTKWaitAndAssertLoadBannerAd(self.adapter, configuration);
  id<GADMediationBannerAd> bannerAd = (id<GADMediationBannerAd>)self.adapter;
  XCTAssertEqualObjects(bannerAd.view, bannerView);
}

- (void)testLoadBannerAdFailure {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeBanner.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  UADSBannerError *bannerLoadError =
      [[UADSBannerError alloc] initWithCode:UADSBannerErrorCodeNoFillError userInfo:nil];
  OCMStub([bannerView loadWithOptions:OCMOCK_ANY]).andDo(^(NSInvocation *invocation) {
    [bannerView.delegate bannerViewDidError:bannerView error:bannerLoadError];
  });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;
  AUTKWaitAndAssertLoadBannerAdFailure(self.adapter, configuration, bannerLoadError);
}

- (void)testLoadBannerAdInitializationFailure {
  id routerMock = OCMPartialMock([GADUnityRouter sharedRouter]);
  NSError *expectedError = GADMAdapterUnitySDKErrorWithUnityAdsInitializationErrorAndMessage(
      kUnityInitializationErrorInternalError, @"Unity Ads failed to initialize.");
  OCMStub([routerMock sdkInitializeWithGameId:AUTUnityGameID withCompletionHandler:OCMOCK_ANY])
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained void (^completionHandler)(NSError *_Nullable);
        [invocation getArgument:&completionHandler atIndex:3];
        completionHandler(expectedError);
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;

  AUTKWaitAndAssertLoadBannerAdFailure(self.adapter, configuration, expectedError);
  [routerMock stopMocking];
}

- (void)testLoadBannerAdSizeMismatch {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeMediumRectangle.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  OCMStub([bannerView loadWithOptions:OCMOCK_ANY]).andDo(^(NSInvocation *invocation) {
    [bannerView.delegate bannerViewDidLoad:bannerView];
  });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;

  NSError *expectedError = [NSError errorWithDomain:GADMAdapterUnityErrorDomain
                                               code:GADMAdapterUnityErrorSizeMismatch
                                           userInfo:nil];
  AUTKWaitAndAssertLoadBannerAdFailure(self.adapter, configuration, expectedError);
}

- (void)testAdClick {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeBanner.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  OCMStub([bannerView loadWithOptions:OCMOCK_ANY]).andDo(^(NSInvocation *invocation) {
    [bannerView.delegate bannerViewDidLoad:bannerView];
  });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;

  AUTKMediationBannerAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadBannerAd(self.adapter, configuration);

  // Simulate ad clicking.
  XCTAssertEqual(delegate.reportClickInvokeCount, 0);
  [bannerView.delegate bannerViewDidClick:bannerView];
  XCTAssertEqual(delegate.reportClickInvokeCount, 1);
}

- (void)testImpression {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeBanner.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  OCMStub([bannerView loadWithOptions:OCMOCK_ANY]).andDo(^(NSInvocation *invocation) {
    [bannerView.delegate bannerViewDidLoad:bannerView];
  });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;

  AUTKMediationBannerAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadBannerAd(self.adapter, configuration);

  // Simulate ad impression.
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 0);
  [bannerView.delegate bannerViewDidShow:bannerView];
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 1);
}

- (void)testBannerAdLeaveApplication {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeBanner.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  OCMStub([bannerView loadWithOptions:OCMOCK_ANY]).andDo(^(NSInvocation *invocation) {
    [bannerView.delegate bannerViewDidLoad:bannerView];
  });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;

  AUTKMediationBannerAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadBannerAd(self.adapter, configuration);
  XCTAssertNotNil(delegate);

  // Verify leave application delegate callback does not crash.
  [bannerView.delegate bannerViewDidLeaveApplication:bannerView];
}

- (void)testBannerRepeatedDidLoadPreservesEventDelegate {
  UADSBannerView *bannerView =
      OCMPartialMock([[UADSBannerView alloc] initWithPlacementId:AUTUnityPlacementID
                                                            size:GADAdSizeBanner.size]);
  OCMStub([OCMClassMock([UADSBannerView class]) alloc]).andReturn(bannerView);
  OCMStub([bannerView initWithPlacementId:AUTUnityPlacementID size:GADAdSizeBanner.size])
      .andReturn(bannerView);
  OCMStub([bannerView loadWithOptions:OCMOCK_ANY]).andDo(^(NSInvocation *invocation) {
    [bannerView.delegate bannerViewDidLoad:bannerView];
  });
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationBannerAdConfiguration *configuration =
      [[AUTKMediationBannerAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.adSize = GADAdSizeBanner;
  XCTestExpectation *expectation =
      [[XCTestExpectation alloc] initWithDescription:@"Load a banner ad."];
  AUTKMediationBannerAdEventDelegate *eventDelegate =
      [[AUTKMediationBannerAdEventDelegate alloc] init];
  __block NSInteger completionHandlerInvokeCount = 0;
  [self.adapter
      loadBannerForAdConfiguration:configuration
                 completionHandler:^id<GADMediationBannerAdEventDelegate> _Nullable(
                     id<GADMediationBannerAd> _Nullable ad, NSError *_Nullable error) {
                   completionHandlerInvokeCount++;
                   XCTAssertNotNil(ad);
                   XCTAssertNil(error);
                   if (completionHandlerInvokeCount == 1) {
                     eventDelegate.bannerAd = ad;
                     [expectation fulfill];
                     return eventDelegate;
                   }
                   return nil;
                 }];
  XCTWaiterResult result = [XCTWaiter waitForExpectations:@[ expectation ]
                                                  timeout:AUTKExpectationTimeout];
  XCTAssertEqual(result, XCTWaiterResultCompleted);

  // Simulate a duplicate load-success callback from the Unity Ads SDK.
  [bannerView.delegate bannerViewDidLoad:bannerView];
  [bannerView.delegate bannerViewDidShow:bannerView];
  [bannerView.delegate bannerViewDidClick:bannerView];

  XCTAssertEqual(completionHandlerInvokeCount, 1);
  XCTAssertEqual(eventDelegate.reportImpressionInvokeCount, 1);
  XCTAssertEqual(eventDelegate.reportClickInvokeCount, 1);
}

@end
