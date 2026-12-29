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

#import "GADMediationAdapterFyber.h"

#import <AdapterUnitTestKit/AUTKAdConfiguration.h>
#import <AdapterUnitTestKit/AUTKMediationAppOpenAdLoadAssertions.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <IASDKCore/IASDKCore.h>
#import <IASDKCore/IASDKCore-Swift.h>
#import <OCMock/OCMock.h>
#import <XCTest/XCTest.h>

#import "GADMAdapterFyberConstants.h"
#import "GADMAdapterFyberExtras.h"

/// The completion handler of the IAAppOpenAd load methods.
typedef void (^AUTDTExchangeAppOpenAdLoadCompletion)(IAAppOpenAd *_Nullable appOpenAd,
                                                     NSError *_Nullable error);

static NSString *const kDTExchangeAppID = @"12345";
static NSString *const kDTExchangeSpotID = @"67890";
static NSString *const kDTExchangeBidResponse = @"test_response";

@interface AUTDTExchangeAppOpenAdTests : XCTestCase
@end

@implementation AUTDTExchangeAppOpenAdTests {
  /// An adapter instance that is used to test loading an app open ad.
  GADMediationAdapterFyber *_adapter;

  /// IASDKCore mock.
  id _IASDKCoreMock;

  /// IAAdRequest mock.
  id _IAAdRequestMock;

  /// IAAdRequestBuilder mock.
  id _IAAdRequestBuilderMock;

  /// IAAppOpenAd mock. It stubs the class load methods and stands in for the loaded ad.
  id _IAAppOpenAdMock;
}

- (void)setUp {
  [super setUp];

  _adapter = [[GADMediationAdapterFyber alloc] init];

  _IASDKCoreMock = OCMClassMock([IASDKCore class]);
  OCMStub(ClassMethod([_IASDKCoreMock sharedInstance])).andReturn(_IASDKCoreMock);
  OCMStub([_IASDKCoreMock setMediationType:[OCMArg isKindOfClass:[IAMediationAdMob class]]]);

  _IAAdRequestBuilderMock = OCMProtocolMock(@protocol(IAAdRequestBuilder));
  _IAAdRequestMock = OCMClassMock([IAAdRequest class]);
  OCMStub(ClassMethod([_IAAdRequestMock build:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained void (^builderBlock)(id<IAAdRequestBuilder>);
        [invocation getArgument:&builderBlock atIndex:2];
        builderBlock(self->_IAAdRequestBuilderMock);
      })
      .andReturn(_IAAdRequestMock);

  _IAAppOpenAdMock = OCMClassMock([IAAppOpenAd class]);
}

- (void)tearDown {
  OCMVerifyAll(_IASDKCoreMock);
  OCMVerifyAll(_IAAdRequestMock);
  OCMVerifyAll(_IAAdRequestBuilderMock);
  OCMVerifyAll(_IAAppOpenAdMock);
  // Class method stubs outlive the test otherwise.
  [_IASDKCoreMock stopMocking];
  [_IAAdRequestMock stopMocking];
  [_IAAppOpenAdMock stopMocking];
  [super tearDown];
}

#pragma mark - Helpers

- (void)stubInitWithSuccess:(BOOL)success error:(nullable NSError *)error {
  OCMStub([_IASDKCoreMock initWithAppID:kDTExchangeAppID
                        completionBlock:OCMOCK_ANY
                        completionQueue:OCMOCK_ANY])
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained void (^completionHandler)(BOOL success, NSError *_Nullable error);
        [invocation getArgument:&completionHandler atIndex:3];
        completionHandler(success, error);
      });
}

- (void)stubWaterfallLoadWithAd:(nullable id)ad error:(nullable NSError *)error {
  OCMStub(ClassMethod([_IAAppOpenAdMock loadWithRequest:_IAAdRequestMock completion:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained AUTDTExchangeAppOpenAdLoadCompletion completion;
        [invocation getArgument:&completion atIndex:3];
        completion(ad, error);
      });
}

- (AUTKMediationAppOpenAdConfiguration *)configurationWithSettings:
    (NSDictionary<NSString *, id> *)settings {
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = settings;
  AUTKMediationAppOpenAdConfiguration *configuration =
      [[AUTKMediationAppOpenAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.extras = [[GADMAdapterFyberExtras alloc] init];
  return configuration;
}

- (AUTKMediationAppOpenAdConfiguration *)waterfallConfiguration {
  return [self configurationWithSettings:@{
    GADMAdapterFyberApplicationID : kDTExchangeAppID,
    GADMAdapterFyberSpotID : kDTExchangeSpotID
  }];
}

- (AUTKMediationAppOpenAdEventDelegate *)loadAd {
  [self stubInitWithSuccess:YES error:nil];
  OCMExpect([_IAAdRequestBuilderMock setSpotID:kDTExchangeSpotID]);
  [self stubWaterfallLoadWithAd:_IAAppOpenAdMock error:nil];

  AUTKMediationAppOpenAdEventDelegate *eventDelegate =
      AUTKWaitAndAssertLoadAppOpenAd(_adapter, [self waterfallConfiguration]);
  XCTAssertNotNil(eventDelegate);
  return eventDelegate;
}

#pragma mark - Load

- (void)testLoadWaterfallAppOpenAd {
  AUTKMediationAppOpenAdEventDelegate *eventDelegate = [self loadAd];

  // The adapter's ad receives the DT Exchange ad events.
  OCMVerify([_IAAppOpenAdMock setDelegate:(id<IAAppOpenAdDelegate>)eventDelegate.appOpenAd]);
}

- (void)testLoadBiddingAppOpenAd {
  [self stubInitWithSuccess:YES error:nil];
  OCMReject([_IAAdRequestBuilderMock setSpotID:OCMOCK_ANY]);
  NSData *watermark = [@"watermark" dataUsingEncoding:NSUTF8StringEncoding];
  OCMStub(ClassMethod([_IAAppOpenAdMock loadWithRequest:_IAAdRequestMock
                                                 markup:kDTExchangeBidResponse
                                          watermarkData:watermark
                                             completion:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained AUTDTExchangeAppOpenAdLoadCompletion completion;
        [invocation getArgument:&completion atIndex:5];
        completion(self->_IAAppOpenAdMock, nil);
      });

  AUTKMediationAppOpenAdConfiguration *configuration =
      [self configurationWithSettings:@{GADMAdapterFyberApplicationID : kDTExchangeAppID}];
  configuration.bidResponse = kDTExchangeBidResponse;
  configuration.watermark = watermark;
  AUTKMediationAppOpenAdEventDelegate *eventDelegate =
      AUTKWaitAndAssertLoadAppOpenAd(_adapter, configuration);
  XCTAssertNotNil(eventDelegate);
}

- (void)testLoadFailureForInitFailure {
  NSError *expectedError = [[NSError alloc] initWithDomain:@"com.Fyber.domain"
                                                      code:123456
                                                  userInfo:nil];
  [self stubInitWithSuccess:NO error:expectedError];

  AUTKWaitAndAssertLoadAppOpenAdFailure(_adapter, [self waterfallConfiguration], expectedError);
}

- (void)testLoadFailureForMissingAppID {
  NSError *expectedError =
      [[NSError alloc] initWithDomain:GADMAdapterFyberErrorDomain
                                 code:GADMAdapterFyberErrorInvalidServerParameters
                             userInfo:nil];

  AUTKMediationAppOpenAdConfiguration *configuration =
      [self configurationWithSettings:@{GADMAdapterFyberSpotID : kDTExchangeSpotID}];
  AUTKWaitAndAssertLoadAppOpenAdFailure(_adapter, configuration, expectedError);
}

- (void)testLoadFailureForMissingSpotID {
  [self stubInitWithSuccess:YES error:nil];
  NSError *expectedError =
      [[NSError alloc] initWithDomain:GADMAdapterFyberErrorDomain
                                 code:GADMAdapterFyberErrorInvalidServerParameters
                             userInfo:nil];

  AUTKMediationAppOpenAdConfiguration *configuration =
      [self configurationWithSettings:@{GADMAdapterFyberApplicationID : kDTExchangeAppID}];
  AUTKWaitAndAssertLoadAppOpenAdFailure(_adapter, configuration, expectedError);
}

- (void)testLoadFailureForDTExchangeFailedToLoadAd {
  [self stubInitWithSuccess:YES error:nil];
  OCMExpect([_IAAdRequestBuilderMock setSpotID:kDTExchangeSpotID]);
  NSError *expectedError = [[NSError alloc] initWithDomain:@"IASDKCore.IAAppOpenAdError"
                                                      code:2
                                                  userInfo:nil];
  [self stubWaterfallLoadWithAd:nil error:expectedError];

  AUTKWaitAndAssertLoadAppOpenAdFailure(_adapter, [self waterfallConfiguration], expectedError);
}

- (void)testRepeatedLoadCallbackPreservesEventDelegate {
  [self stubInitWithSuccess:YES error:nil];
  OCMExpect([_IAAdRequestBuilderMock setSpotID:kDTExchangeSpotID]);
  __block AUTDTExchangeAppOpenAdLoadCompletion capturedCompletion = nil;
  OCMStub(ClassMethod([_IAAppOpenAdMock loadWithRequest:_IAAdRequestMock completion:OCMOCK_ANY]))
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained AUTDTExchangeAppOpenAdLoadCompletion completion;
        [invocation getArgument:&completion atIndex:3];
        capturedCompletion = [completion copy];
        completion(self->_IAAppOpenAdMock, nil);
      });

  AUTKMediationAppOpenAdEventDelegate *eventDelegate =
      AUTKWaitAndAssertLoadAppOpenAd(_adapter, [self waterfallConfiguration]);
  XCTAssertNotNil(capturedCompletion);

  // Simulate a duplicate load-success callback from the DT Exchange SDK.
  capturedCompletion(_IAAppOpenAdMock, nil);

  id<IAAppOpenAdDelegate> appOpenAd = (id<IAAppOpenAdDelegate>)eventDelegate.appOpenAd;
  [appOpenAd appOpenAdWillPresent:_IAAppOpenAdMock];
  [appOpenAd appOpenAdDidDismiss:_IAAppOpenAdMock];
  XCTAssertEqual(eventDelegate.willPresentFullScreenViewInvokeCount, 1);
  XCTAssertEqual(eventDelegate.didDismissFullScreenViewInvokeCount, 1);
}

#pragma mark - Present

- (void)testPresentFromViewController {
  AUTKMediationAppOpenAdEventDelegate *eventDelegate = [self loadAd];
  UIViewController *viewController = [[UIViewController alloc] init];
  OCMExpect([_IAAppOpenAdMock showFromViewController:viewController animated:YES]);

  [eventDelegate.appOpenAd presentFromViewController:viewController];
}

#pragma mark - Ad events

- (void)testImpression {
  AUTKMediationAppOpenAdEventDelegate *eventDelegate = [self loadAd];

  id<IAAppOpenAdDelegate> appOpenAd = (id<IAAppOpenAdDelegate>)eventDelegate.appOpenAd;
  [appOpenAd appOpenAdDidRecordImpression:_IAAppOpenAdMock];

  XCTAssertEqual(eventDelegate.reportImpressionInvokeCount, 1);
}

- (void)testClick {
  AUTKMediationAppOpenAdEventDelegate *eventDelegate = [self loadAd];

  id<IAAppOpenAdDelegate> appOpenAd = (id<IAAppOpenAdDelegate>)eventDelegate.appOpenAd;
  [appOpenAd appOpenAdDidClick:_IAAppOpenAdMock];

  XCTAssertEqual(eventDelegate.reportClickInvokeCount, 1);
}

- (void)testWillPresent {
  AUTKMediationAppOpenAdEventDelegate *eventDelegate = [self loadAd];

  id<IAAppOpenAdDelegate> appOpenAd = (id<IAAppOpenAdDelegate>)eventDelegate.appOpenAd;
  [appOpenAd appOpenAdWillPresent:_IAAppOpenAdMock];

  XCTAssertEqual(eventDelegate.willPresentFullScreenViewInvokeCount, 1);
}

- (void)testDidDismiss {
  AUTKMediationAppOpenAdEventDelegate *eventDelegate = [self loadAd];

  id<IAAppOpenAdDelegate> appOpenAd = (id<IAAppOpenAdDelegate>)eventDelegate.appOpenAd;
  [appOpenAd appOpenAdDidDismiss:_IAAppOpenAdMock];

  XCTAssertEqual(eventDelegate.didDismissFullScreenViewInvokeCount, 1);
}

- (void)testDidFailToPresent {
  AUTKMediationAppOpenAdEventDelegate *eventDelegate = [self loadAd];
  NSError *error = [[NSError alloc] initWithDomain:@"IASDKCore.IAAppOpenAdError"
                                              code:4
                                          userInfo:nil];

  id<IAAppOpenAdDelegate> appOpenAd = (id<IAAppOpenAdDelegate>)eventDelegate.appOpenAd;
  [appOpenAd appOpenAd:_IAAppOpenAdMock didFailToPresentWithError:error];

  XCTAssertEqualObjects(eventDelegate.didFailToPresentError, error);
}

- (void)testUnforwardedCallbacks {
  AUTKMediationAppOpenAdEventDelegate *eventDelegate = [self loadAd];

  id<IAAppOpenAdDelegate> appOpenAd = (id<IAAppOpenAdDelegate>)eventDelegate.appOpenAd;
  [appOpenAd appOpenAdDidPresent:_IAAppOpenAdMock];
  [appOpenAd appOpenAdWillDismiss:_IAAppOpenAdMock];
  // Expiry is only logged: a later present fails through the DT Exchange SDK.
  [appOpenAd appOpenAdDidExpire:_IAAppOpenAdMock];

  XCTAssertEqual(eventDelegate.willDismissFullScreenViewInvokeCount, 0);
  XCTAssertEqual(eventDelegate.didDismissFullScreenViewInvokeCount, 0);
  XCTAssertNil(eventDelegate.didFailToPresentError);
}

@end
