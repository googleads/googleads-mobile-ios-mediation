#import "GADMediationAdapterUnity.h"

#import <AdapterUnitTestKit/AUTKAdConfiguration.h>
#import <AdapterUnitTestKit/AUTKConstants.h>
#import <AdapterUnitTestKit/AUTKMediationRewardedAdLoadAssertions.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <OCMock/OCMock.h>
#import <UnityAds/UnityAds.h>

#import "AUTUnityTestCase.h"
#import "GADMAdapterUnityConstants.h"
#import "GADMAdapterUnityUtils.h"
#import "GADUnityRouter.h"

@interface AUTUnityRewardedAdTests : AUTUnityTestCase
@end

@implementation AUTUnityRewardedAdTests

- (void)setUp {
  [super setUp];
  OCMStub(ClassMethod([self.unityAdsClassMock isInitialized])).andReturn(YES);
}


- (void)loadWaterfallRewardedAd {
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
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.credentials = credentials;

  AUTKWaitAndAssertLoadRewardedAd(self.adapter, configuration);
}

- (void)testLoadWaterfallRewardedAdUpdatesPrivacyPreferences {
  id adapterClassMock = OCMClassMock([GADMediationAdapterUnity class]);
  OCMExpect(OCMClassMethod([adapterClassMock updatePrivacyPreferences]));

  [self loadWaterfallRewardedAd];

  OCMVerifyAll(adapterClassMock);
  [adapterClassMock stopMocking];
}

- (void)loadBiddingRewardedAd {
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
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.bidResponse = AUTUnityBidResponse;
  configuration.credentials = credentials;

  AUTKWaitAndAssertLoadRewardedAd(self.adapter, configuration);
}

- (void)testLoadBiddingRewardedAdUpdatesPrivacyPreferences {
  id adapterClassMock = OCMClassMock([GADMediationAdapterUnity class]);
  OCMExpect(OCMClassMethod([adapterClassMock updatePrivacyPreferences]));

  [self loadBiddingRewardedAd];

  OCMVerifyAll(adapterClassMock);
  [adapterClassMock stopMocking];
}

- (void)testLoadBiddingRewardedAdWithEmptySignal {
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
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.bidResponse = @"";
  configuration.credentials = credentials;

  AUTKWaitAndAssertLoadRewardedAd(self.adapter, configuration);
}

- (void)testLoadRewardedAdFailure {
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
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.credentials = credentials;

  NSError *error = [NSError errorWithDomain:GADMAdapterUnitySDKErrorDomain
                                       code:kUnityAdsLoadErrorNoFill
                                   userInfo:nil];

  AUTKWaitAndAssertLoadRewardedAdFailure(self.adapter, configuration, error);
}

- (void)testLoadRewardedAdInitializationFailure {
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
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.credentials = credentials;

  AUTKWaitAndAssertLoadRewardedAdFailure(self.adapter, configuration, expectedError);
  [routerMock stopMocking];
}

- (void)testRewardedAdPresentLifecycle {
  // First load a rewarded ad.
  __block __unsafe_unretained UADSLoadOptions *loadOptions = nil;
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> unityDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&loadOptions atIndex:3];
        [invocation getArgument:&unityDelegate atIndex:4];
        [unityDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.watermark = [[NSData alloc] initWithBase64EncodedString:AUTUnityWatermarkBase64
                                                                options:0];

  AUTKMediationRewardedAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadRewardedAd(self.adapter, configuration);

  // After loading an Rewarded ad, verify that present ad invokes UnityAd
  // SDK's show method with appropriate parameters.
  UIViewController *presentViewController = [[UIViewController alloc] init];
  OCMExpect(OCMClassMethod([self.unityAdsClassMock show:presentViewController
                                            placementId:AUTUnityPlacementID
                                                options:OCMOCK_ANY
                                           showDelegate:unityDelegate]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained UADSShowOptions *showOptions = nil;
        [invocation getArgument:&showOptions atIndex:4];
        XCTAssertEqualObjects(loadOptions.objectId, showOptions.objectId);
        XCTAssertEqualObjects(showOptions.dictionary[@"watermark"], AUTUnityWatermarkBase64);
      });

  id<GADMediationRewardedAd> mediationRewardedAd = delegate.rewardedAd;

  // Simulate ad presentating.
  XCTAssertEqual(delegate.willPresentFullScreenViewInvokeCount, 0);
  [mediationRewardedAd presentFromViewController:presentViewController];
  XCTAssertEqual(delegate.willPresentFullScreenViewInvokeCount, 1);
  OCMVerifyAll(self.unityAdsClassMock);

  // Simulate presented.
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 0);
  [unityDelegate unityAdsShowStart:AUTUnityPlacementID];
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 1);

  // Simulate dismissing the presented ad.
  XCTAssertEqual(delegate.didDismissFullScreenViewInvokeCount, 0);
  XCTAssertEqual(delegate.didRewardUserInvokeCount, 0);
  [unityDelegate unityAdsShowComplete:AUTUnityPlacementID
                      withFinishState:kUnityShowCompletionStateCompleted];
  XCTAssertEqual(delegate.didDismissFullScreenViewInvokeCount, 1);

  // Reward must be granted when video is dismissed with completed state.
  XCTAssertEqual(delegate.didRewardUserInvokeCount, 1);
}

- (void)testRewardedAdPresentSkippedLifecycle {
  // First load a rewarded ad.
  __block __unsafe_unretained UADSLoadOptions *loadOptions = nil;
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> unityDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&loadOptions atIndex:3];
        [invocation getArgument:&unityDelegate atIndex:4];
        [unityDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.credentials = credentials;

  AUTKMediationRewardedAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadRewardedAd(self.adapter, configuration);

  UIViewController *presentViewController = [[UIViewController alloc] init];
  id<GADMediationRewardedAd> mediationRewardedAd = delegate.rewardedAd;

  // Simulate ad presentation.
  XCTAssertEqual(delegate.willPresentFullScreenViewInvokeCount, 0);
  [mediationRewardedAd presentFromViewController:presentViewController];
  XCTAssertEqual(delegate.willPresentFullScreenViewInvokeCount, 1);

  // Simulate start.
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 0);
  [unityDelegate unityAdsShowStart:AUTUnityPlacementID];
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 1);

  // Simulate skipped video dismissal.
  XCTAssertEqual(delegate.didDismissFullScreenViewInvokeCount, 0);
  XCTAssertEqual(delegate.didRewardUserInvokeCount, 0);
  [unityDelegate unityAdsShowComplete:AUTUnityPlacementID
                      withFinishState:kUnityShowCompletionStateSkipped];
  XCTAssertEqual(delegate.didDismissFullScreenViewInvokeCount, 1);

  // No reward should be granted for skipped video.
  XCTAssertEqual(delegate.didRewardUserInvokeCount, 0);
}

- (void)testRewardedAdPresentFailureLifecycle {
  // First load a rewarded ad.
  __block __unsafe_unretained UADSLoadOptions *loadOptions = nil;
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> unityDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&loadOptions atIndex:3];
        [invocation getArgument:&unityDelegate atIndex:4];
        [unityDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.credentials = credentials;

  AUTKMediationRewardedAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadRewardedAd(self.adapter, configuration);

  // Simulate ad present failure.
  NSString *presentationErrorMessage = @"abcdefg";
  [unityDelegate unityAdsShowFailed:AUTUnityPlacementID
                          withError:kUnityShowErrorInternalError
                        withMessage:presentationErrorMessage];
  NSError *presentationError = delegate.didFailToPresentError;
  XCTAssertEqual(presentationError.domain, GADMAdapterUnitySDKErrorDomain);
  XCTAssertEqual(presentationError.code, kUnityShowErrorInternalError);
  XCTAssertEqualObjects(presentationError.userInfo[NSLocalizedDescriptionKey],
                        presentationErrorMessage);
}

- (void)testAdClick {
  // First load a rewarded ad.
  __block __unsafe_unretained UADSLoadOptions *loadOptions = nil;
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> unityDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&loadOptions atIndex:3];
        [invocation getArgument:&unityDelegate atIndex:4];
        [unityDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.credentials = credentials;

  AUTKMediationRewardedAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadRewardedAd(self.adapter, configuration);

  // Simulate ad clicking.
  XCTAssertEqual(delegate.reportClickInvokeCount, 0);
  [unityDelegate unityAdsShowClick:AUTUnityPlacementID];
  XCTAssertEqual(delegate.reportClickInvokeCount, 1);
}

- (void)testRewardedRepeatedAdLoadedPreservesEventDelegate {
  __block __unsafe_unretained id<UnityAdsLoadDelegate, UnityAdsShowDelegate> unityDelegate = nil;
  OCMStub(OCMClassMethod([self.unityAdsClassMock load:AUTUnityPlacementID
                                              options:OCMOCK_ANY
                                         loadDelegate:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        [invocation getArgument:&unityDelegate atIndex:4];
        [unityDelegate unityAdsAdLoaded:AUTUnityPlacementID];
      });
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterUnityGameID : AUTUnityGameID, GADMAdapterUnityPlacementID : AUTUnityPlacementID};
  AUTKMediationRewardedAdConfiguration *configuration =
      [[AUTKMediationRewardedAdConfiguration alloc] init];
  configuration.credentials = credentials;
  XCTestExpectation *expectation =
      [[XCTestExpectation alloc] initWithDescription:@"Load a rewarded ad."];
  AUTKMediationRewardedAdEventDelegate *eventDelegate =
      [[AUTKMediationRewardedAdEventDelegate alloc] init];
  __block NSInteger completionHandlerInvokeCount = 0;
  [self.adapter
      loadRewardedAdForAdConfiguration:configuration
                     completionHandler:^id<GADMediationRewardedAdEventDelegate> _Nullable(
                         id<GADMediationRewardedAd> _Nullable ad, NSError *_Nullable error) {
                       completionHandlerInvokeCount++;
                       XCTAssertNotNil(ad);
                       XCTAssertNil(error);
                       if (completionHandlerInvokeCount == 1) {
                         eventDelegate.rewardedAd = ad;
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
  [unityDelegate unityAdsAdLoaded:AUTUnityPlacementID];
  [eventDelegate.rewardedAd presentFromViewController:presentViewController];
  [unityDelegate unityAdsShowStart:AUTUnityPlacementID];
  [unityDelegate unityAdsShowClick:AUTUnityPlacementID];
  [unityDelegate unityAdsShowComplete:AUTUnityPlacementID
                      withFinishState:kUnityShowCompletionStateCompleted];

  XCTAssertEqual(completionHandlerInvokeCount, 1);
  XCTAssertEqual(eventDelegate.willPresentFullScreenViewInvokeCount, 1);
  XCTAssertEqual(eventDelegate.reportImpressionInvokeCount, 1);
  XCTAssertEqual(eventDelegate.didStartVideoInvokeCount, 1);
  XCTAssertEqual(eventDelegate.reportClickInvokeCount, 1);
  XCTAssertEqual(eventDelegate.didEndVideoInvokeCount, 1);
  XCTAssertEqual(eventDelegate.didRewardUserInvokeCount, 1);
  XCTAssertEqual(eventDelegate.didDismissFullScreenViewInvokeCount, 1);
}

@end
