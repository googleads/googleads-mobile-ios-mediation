#import "GADMediationAdapterUnity.h"

#import <AdapterUnitTestKit/AUTKAdConfiguration.h>
#import <AdapterUnitTestKit/AUTKConstants.h>
#import <AdapterUnitTestKit/AUTKMediationInterstitialAdLoadAssertions.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <OCMock/OCMock.h>
#import <UnityAds/UnityAds.h>

#import "AUTUnityTestCase.h"
#import "GADMAdapterUnityConstants.h"
#import "GADMAdapterUnityUtils.h"
#import "GADUnityRouter.h"

@interface AUTUnityInterstitialAdTests : AUTUnityTestCase
@end

@implementation AUTUnityInterstitialAdTests

- (void)setUp {
  [super setUp];
  OCMStub(ClassMethod([self.unityAdsClassMock isInitialized])).andReturn(YES);
}


- (void)loadWaterfallInterstitialAd {
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained id<UnityAdsLoadDelegate> loadDelegate = nil;
        [invocation getArgument:&loadDelegate atIndex:4];
        [loadDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  AUTKWaitAndAssertLoadInterstitialAd(self.adapter, configuration);
}

- (void)testLoadWaterfallInterstitialAdUpdatesPrivacyPreferences {
  id adapterClassMock = OCMClassMock([GADMediationAdapterUnity class]);
  OCMExpect(OCMClassMethod([adapterClassMock updatePrivacyPreferences]));

  [self loadWaterfallInterstitialAd];

  OCMVerifyAll(adapterClassMock);
  [adapterClassMock stopMocking];
}

- (void)loadBiddingInterstitialAd {
  OCMStub(OCMClassMethod([self.unityAdsClassMock
                      load:AUTUnityPlacementID
                   options:[OCMArg checkWithBlock:^BOOL(id value) {
                     XCTAssertTrue([value isKindOfClass:[UADSLoadOptions class]]);
                     UADSLoadOptions *options = (UADSLoadOptions *)value;
                     return [options.adMarkup isEqualToString:AUTUnityBidResponse];
                   }]
              loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained id<UnityAdsLoadDelegate> loadDelegate = nil;
        [invocation getArgument:&loadDelegate atIndex:4];
        [loadDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.bidResponse = AUTUnityBidResponse;
  configuration.credentials = credentials;
  AUTKWaitAndAssertLoadInterstitialAd(self.adapter, configuration);
}

- (void)testLoadBiddingInterstitialAdUpdatesPrivacyPreferences {
  id adapterClassMock = OCMClassMock([GADMediationAdapterUnity class]);
  OCMExpect(OCMClassMethod([adapterClassMock updatePrivacyPreferences]));

  [self loadBiddingInterstitialAd];

  OCMVerifyAll(adapterClassMock);
  [adapterClassMock stopMocking];
}

- (void)testLoadBiddingInterstitialAdWithEmptySignal {
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:[OCMArg checkWithBlock:^BOOL(id value) {
                                                XCTAssertTrue(
                                                    [value isKindOfClass:[UADSLoadOptions class]]);
                                                UADSLoadOptions *options = (UADSLoadOptions *)value;
                                                return [options.adMarkup isEqualToString:@""];
                                              }]
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained id<UnityAdsLoadDelegate> loadDelegate = nil;
        [invocation getArgument:&loadDelegate atIndex:4];
        [loadDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.bidResponse = @"";
  configuration.credentials = credentials;
  AUTKWaitAndAssertLoadInterstitialAd(self.adapter, configuration);
}

- (void)testLoadInterstitialAdFailure {
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained id<UnityAdsLoadDelegate> loadDelegate = nil;
        [invocation getArgument:&loadDelegate atIndex:4];
        [loadDelegate unityAdsAdFailedToLoad:AUTUnityPlacementID
                                   withError:kUnityAdsLoadErrorNoFill
                                 withMessage:@"abcdefg"];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;

  NSError *error = [NSError errorWithDomain:GADMAdapterUnitySDKErrorDomain
                                       code:kUnityAdsLoadErrorNoFill
                                   userInfo:nil];
  AUTKWaitAndAssertLoadInterstitialAdFailure(self.adapter, configuration, error);
}

- (void)testLoadInterstitialAdInitializationFailure {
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
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;

  AUTKWaitAndAssertLoadInterstitialAdFailure(self.adapter, configuration, expectedError);
  [routerMock stopMocking];
}

- (void)testInterstitialAdPresentLifecycle {
  // First load an intesrstitial ad.
  __block __unsafe_unretained UADSLoadOptions *loadOptions = nil;
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> adapterDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&loadOptions atIndex:3];
        [invocation getArgument:&adapterDelegate atIndex:4];
        [adapterDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.watermark = [[NSData alloc] initWithBase64EncodedString:AUTUnityWatermarkBase64
                                                                options:0];
  AUTKMediationInterstitialAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadInterstitialAd(self.adapter, configuration);

  // After loading an interstitial ad, verify that present ad invokes UnityAd
  // SDK's show method with appropriate parameters.
  UIViewController *presentViewController = [[UIViewController alloc] init];
  OCMExpect(OCMClassMethod([self.unityAdsClassMock show:presentViewController
                                            placementId:AUTUnityPlacementID
                                                options:OCMOCK_ANY
                                           showDelegate:adapterDelegate]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained UADSShowOptions *showOptions = nil;
        [invocation getArgument:&showOptions atIndex:4];
        XCTAssertEqualObjects(loadOptions.objectId, showOptions.objectId);
        XCTAssertEqualObjects(showOptions.dictionary[@"watermark"], AUTUnityWatermarkBase64);
      });

  id<GADMediationInterstitialAd> mediationInterstitialAd = delegate.interstitialAd;

  // Simulate ad presentating.
  XCTAssertEqual(delegate.willPresentFullScreenViewInvokeCount, 0);
  [mediationInterstitialAd presentFromViewController:presentViewController];
  XCTAssertEqual(delegate.willPresentFullScreenViewInvokeCount, 1);
  OCMVerifyAll(self.unityAdsClassMock);

  // Simulate presented.
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 0);
  [adapterDelegate unityAdsShowStart:AUTUnityPlacementID];
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 1);

  // Simulate dismissing the presented ad.
  XCTAssertEqual(delegate.didDismissFullScreenViewInvokeCount, 0);
  [adapterDelegate unityAdsShowComplete:AUTUnityPlacementID
                        withFinishState:kUnityShowCompletionStateCompleted];
  XCTAssertEqual(delegate.didDismissFullScreenViewInvokeCount, 1);
}

- (void)testInterstitialAdPresentFailureLifecycle {
  // First load an intesrstitial ad.
  __block __unsafe_unretained UADSLoadOptions *loadOptions = nil;
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> adapterDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&loadOptions atIndex:3];
        [invocation getArgument:&adapterDelegate atIndex:4];
        [adapterDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  AUTKMediationInterstitialAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadInterstitialAd(self.adapter, configuration);

  // Simulate ad present failure.
  NSString *presentationErrorMessage = @"abcdefg";
  [adapterDelegate unityAdsShowFailed:AUTUnityPlacementID
                            withError:kUnityShowErrorInternalError
                          withMessage:presentationErrorMessage];
  NSError *presentationError = delegate.didFailToPresentError;
  XCTAssertEqual(presentationError.domain, GADMAdapterUnitySDKErrorDomain);
  XCTAssertEqual(presentationError.code, kUnityShowErrorInternalError);
  XCTAssertEqualObjects(presentationError.userInfo[NSLocalizedDescriptionKey],
                        presentationErrorMessage);
}

- (void)testAdClick {
  // First load an interstitial ad.
  __block __unsafe_unretained UADSLoadOptions *loadOptions = nil;
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> adapterDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&loadOptions atIndex:3];
        [invocation getArgument:&adapterDelegate atIndex:4];
        [adapterDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  AUTKMediationInterstitialAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadInterstitialAd(self.adapter, configuration);

  // Simulate ad clicking.
  XCTAssertEqual(delegate.reportClickInvokeCount, 0);
  [adapterDelegate unityAdsShowClick:AUTUnityPlacementID];
  XCTAssertEqual(delegate.reportClickInvokeCount, 1);
}

- (void)testInterstitialRepeatedAdLoadedPreservesEventDelegate {
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> adapterDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&adapterDelegate atIndex:4];
        [adapterDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  XCTestExpectation *expectation =
      [[XCTestExpectation alloc] initWithDescription:@"Load an interstitial ad."];
  AUTKMediationInterstitialAdEventDelegate *eventDelegate =
      [[AUTKMediationInterstitialAdEventDelegate alloc] init];
  __block NSInteger completionHandlerInvokeCount = 0;
  [self.adapter
      loadInterstitialForAdConfiguration:configuration
                       completionHandler:^id<GADMediationInterstitialAdEventDelegate> _Nullable(
                           id<GADMediationInterstitialAd> _Nullable ad, NSError *_Nullable error) {
                         completionHandlerInvokeCount++;
                         XCTAssertNotNil(ad);
                         XCTAssertNil(error);
                         if (completionHandlerInvokeCount == 1) {
                           eventDelegate.interstitialAd = ad;
                           [expectation fulfill];
                           return eventDelegate;
                         }
                         return nil;
                       }];
  XCTWaiterResult result = [XCTWaiter waitForExpectations:@[ expectation ]
                                                  timeout:AUTKExpectationTimeout];
  XCTAssertEqual(result, XCTWaiterResultCompleted);
  UIViewController *presentViewController = [[UIViewController alloc] init];

  // Simulate a duplicate load-success callback from the Unity Ads SDK.
  [adapterDelegate unityAdsAdLoaded:AUTUnityPlacementID];
  [eventDelegate.interstitialAd presentFromViewController:presentViewController];
  [adapterDelegate unityAdsShowStart:AUTUnityPlacementID];
  [adapterDelegate unityAdsShowClick:AUTUnityPlacementID];
  [adapterDelegate unityAdsShowComplete:AUTUnityPlacementID
                        withFinishState:kUnityShowCompletionStateCompleted];

  XCTAssertEqual(completionHandlerInvokeCount, 1);
  XCTAssertEqual(eventDelegate.willPresentFullScreenViewInvokeCount, 1);
  XCTAssertEqual(eventDelegate.reportImpressionInvokeCount, 1);
  XCTAssertEqual(eventDelegate.reportClickInvokeCount, 1);
  XCTAssertEqual(eventDelegate.didDismissFullScreenViewInvokeCount, 1);
}

@end
