// Copyright 2023 Google LLC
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

#import "GADMediationAdapterLine.h"

#import <AdapterUnitTestKit/AUTKAdConfiguration.h>
#import <AdapterUnitTestKit/AUTKMediationInterstitialAdLoadAssertions.h>
#import <FiveAd/FiveAd.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <OCMock/OCMock.h>
#import <XCTest/XCTest.h>

#import "GADMediationAdapterLineConstants.h"
#import "GADMediationAdapterLineExtras.h"
#import "GADMediationAdapterLineUtils.h"

static NSString *const kTestSlotID = @"12345";
static NSString *const kTestApplicationID = @"123";

@interface AUTLineWaterfallInterstitialAdTest : XCTestCase
@end

@implementation AUTLineWaterfallInterstitialAdTest {
  /// An adapter instance that is used to test loading an interstitial ad.
  GADMediationAdapterLine *_adapter;

  /// A mock instance of FADInterstitial.
  id _interstitialMock;

  /// Partial mock of GADMobileAds.sharedInstance if used.
  id _adsMock;
}

- (void)setUp {
  [super setUp];
  GADMediationAdapterLineUnregisterFiveAd();

  _adapter = [[GADMediationAdapterLine alloc] init];

  _interstitialMock = OCMClassMock([FADInterstitial class]);
}

- (void)tearDown {
  GADMediationAdapterLineUnregisterFiveAd();
  [_interstitialMock stopMocking];
  _interstitialMock = nil;
  [_adsMock stopMocking];
  _adsMock = nil;
  GADMobileAds.sharedInstance.applicationMuted = NO;
  [super tearDown];
}

- (nonnull id<GADMediationInterstitialAdEventDelegate>)
    loadInterstitialAdWithExtra:(nullable GADMediationAdapterLineExtras *)extras
             expectSoundEnabled:(BOOL)soundEnabled {
  // Mock FiveAd SDK.
  id slotConfigMock = OCMClassMock([FADAdSlotConfig class]);
  OCMExpect(ClassMethod([slotConfigMock configWithSlotId:kTestSlotID])).andReturn(slotConfigMock);
  OCMExpect([slotConfigMock setMediationName:GADMediationAdapterLineMediationName
                                     version:GADMediationAdapterLineVersion]);

  OCMExpect([_interstitialMock setEventListener:[OCMArg checkWithBlock:^BOOL(id obj) {
                                 return [obj
                                     conformsToProtocol:@protocol(FADInterstitialEventListener)];
                               }]]);
  OCMExpect([_interstitialMock enableSound:soundEnabled]);

  id adLoaderClassMock = OCMClassMock([FADAdLoader class]);
  OCMExpect(ClassMethod([adLoaderClassMock adLoaderForConfig:[OCMArg checkWithBlock:^BOOL(id obj) {
                                             FADConfig *config = (FADConfig *)obj;
                                             XCTAssertTrue(
                                                 [config.appId isEqualToString:kTestApplicationID]);
                                             return YES;
                                           }]
                                                    outError:[OCMArg anyObjectRef]]))
      .andReturn(adLoaderClassMock);
  OCMExpect([adLoaderClassMock loadInterstitialAdWithConfig:slotConfigMock
                                           withLoadCallback:OCMOCK_ANY])
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained void (^completionHandler)(FADInterstitial *_Nullable interstitialAd,
                                                      NSError *_Nullable adLoadError);
        [invocation getArgument:&completionHandler atIndex:3];
        completionHandler(self->_interstitialMock, nil);
      });

  // Test loading an interstitial ad.
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{
    GADMediationAdapterLineCredentialKeyApplicationID : kTestApplicationID,
    GADMediationAdapterLineCredentialKeyAdUnit : kTestSlotID
  };
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.extras = extras;
  id<GADMediationInterstitialAdEventDelegate> delegate =
      AUTKWaitAndAssertLoadInterstitialAd(_adapter, configuration);
  XCTAssertNotNil(delegate);
  OCMVerifyAll(_interstitialMock);
  OCMVerifyAll(slotConfigMock);
  OCMVerifyAll(adLoaderClassMock);
  [slotConfigMock stopMocking];
  [adLoaderClassMock stopMocking];

  return delegate;
}

- (void)testLoadInterstitialAd {
  [self loadInterstitialAdWithExtra:nil
                 expectSoundEnabled:!GADMobileAds.sharedInstance.applicationMuted];
}

- (void)testLoadInterstitialAdAudioDefaultMuted {
  _adsMock = OCMPartialMock(GADMobileAds.sharedInstance);
  OCMStub([_adsMock isApplicationMuted]).andReturn(YES);
  [self loadInterstitialAdWithExtra:nil expectSoundEnabled:NO];
  [_adsMock stopMocking];
  _adsMock = nil;
}

- (void)testLoadInterstitialAdAudioDefaultUnmuted {
  _adsMock = OCMPartialMock(GADMobileAds.sharedInstance);
  OCMStub([_adsMock isApplicationMuted]).andReturn(NO);
  [self loadInterstitialAdWithExtra:nil expectSoundEnabled:YES];
  [_adsMock stopMocking];
  _adsMock = nil;
}

- (void)testLoadInterstitialAdAudioUnset {
  GADMediationAdapterLineExtras *extras = [[GADMediationAdapterLineExtras alloc] init];
  extras.adAudio = GADMediationAdapterLineAdAudioUnset;
  [self loadInterstitialAdWithExtra:extras
                 expectSoundEnabled:!GADMobileAds.sharedInstance.applicationMuted];
}

- (void)testLoadInterstitialAdAudioUnmuted {
  GADMediationAdapterLineExtras *extras = [[GADMediationAdapterLineExtras alloc] init];
  extras.adAudio = GADMediationAdapterLineAdAudioUnmuted;
  [self loadInterstitialAdWithExtra:extras expectSoundEnabled:YES];
}

- (void)testLoadInterstitialAdAudioMuted {
  GADMediationAdapterLineExtras *extras = [[GADMediationAdapterLineExtras alloc] init];
  extras.adAudio = GADMediationAdapterLineAdAudioMuted;
  [self loadInterstitialAdWithExtra:extras expectSoundEnabled:NO];
}

- (void)testLoadInterstitialAdFailureForMissingSlotID {
  id adLoaderClassMock = OCMClassMock([FADAdLoader class]);
  OCMStub(ClassMethod([adLoaderClassMock adLoaderForConfig:OCMOCK_ANY
                                                  outError:[OCMArg anyObjectRef]]))
      .andReturn(adLoaderClassMock);
  OCMReject([adLoaderClassMock loadInterstitialAdWithConfig:OCMOCK_ANY
                                           withLoadCallback:OCMOCK_ANY]);

  // Test missing slot ID by omitting slot id from credential settings.
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{
    GADMediationAdapterLineCredentialKeyApplicationID : kTestApplicationID,
  };
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  NSError *expectedError =
      [[NSError alloc] initWithDomain:GADMediationAdapterLineErrorDomain
                                 code:GADMediationAdapterLineErrorInvalidServerParameters
                             userInfo:nil];
  AUTKWaitAndAssertLoadInterstitialAdFailure(_adapter, configuration, expectedError);
  OCMVerifyAll(adLoaderClassMock);
  [adLoaderClassMock stopMocking];
}

- (void)testLoadInterstitialAdFailureForFiveAdSDKFailedToReceiveAd {
  FADErrorCode code = kFADErrorCodeNoAd;
  NSError *fiveAdError = [NSError errorWithDomain:@"com.five_corp.ad.error" code:code userInfo:nil];

  id adLoaderClassMock = OCMClassMock([FADAdLoader class]);
  OCMStub(ClassMethod([adLoaderClassMock adLoaderForConfig:OCMOCK_ANY
                                                  outError:[OCMArg anyObjectRef]]))
      .andReturn(adLoaderClassMock);
  OCMExpect([adLoaderClassMock loadInterstitialAdWithConfig:OCMOCK_ANY withLoadCallback:OCMOCK_ANY])
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained void (^completionHandler)(FADInterstitial *_Nullable interstitialAd,
                                                      NSError *_Nullable adLoadError);
        [invocation getArgument:&completionHandler atIndex:3];
        completionHandler(nil, fiveAdError);
      });

  // Test fail to receive ad from FiveAd SDK.
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{
    GADMediationAdapterLineCredentialKeyApplicationID : kTestApplicationID,
    GADMediationAdapterLineCredentialKeyAdUnit : kTestSlotID
  };
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  NSError *expectedError = [[NSError alloc] initWithDomain:GADMediationAdapterFiveAdErrorDomain
                                                      code:code
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadInterstitialAdFailure(_adapter, configuration, expectedError);
  OCMVerifyAll(adLoaderClassMock);
  [adLoaderClassMock stopMocking];
}

- (void)testInterstitialAdPresent {
  AUTKMediationInterstitialAdEventDelegate *delegate =
      [self loadInterstitialAdWithExtra:nil
                     expectSoundEnabled:!GADMobileAds.sharedInstance.applicationMuted];

  FADInterstitial *interstitialAd = (FADInterstitial *)_interstitialMock;
  UIViewController *viewController = [[UIViewController alloc] init];
  OCMExpect([interstitialAd showWithViewController:viewController]);

  // Test ad present.
  id<GADMediationInterstitialAd> mediationInterstitialAd = delegate.interstitialAd;
  [mediationInterstitialAd presentFromViewController:viewController];
  XCTAssertEqual(delegate.willPresentFullScreenViewInvokeCount, 1);
  OCMVerifyAll(_interstitialMock);
}

- (void)testAdClick {
  AUTKMediationInterstitialAdEventDelegate *delegate =
      [self loadInterstitialAdWithExtra:nil
                     expectSoundEnabled:!GADMobileAds.sharedInstance.applicationMuted];
  id<FADInterstitialEventListener> listener =
      (id<FADInterstitialEventListener>)delegate.interstitialAd;
  [listener fiveInterstitialAdDidClick:_interstitialMock];
  XCTAssertEqual(delegate.reportClickInvokeCount, 1);
}

- (void)testImpression {
  AUTKMediationInterstitialAdEventDelegate *delegate =
      [self loadInterstitialAdWithExtra:nil
                     expectSoundEnabled:!GADMobileAds.sharedInstance.applicationMuted];
  id<FADInterstitialEventListener> listener =
      (id<FADInterstitialEventListener>)delegate.interstitialAd;
  [listener fiveInterstitialAdDidImpression:_interstitialMock];
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 1);
}

- (void)testAdClose {
  AUTKMediationInterstitialAdEventDelegate *delegate =
      [self loadInterstitialAdWithExtra:nil
                     expectSoundEnabled:!GADMobileAds.sharedInstance.applicationMuted];
  id<FADInterstitialEventListener> listener =
      (id<FADInterstitialEventListener>)delegate.interstitialAd;
  [listener fiveInterstitialAdFullScreenDidClose:_interstitialMock];
  XCTAssertEqual(delegate.didDismissFullScreenViewInvokeCount, 1);
}

- (void)testFailToShowAd {
  AUTKMediationInterstitialAdEventDelegate *delegate =
      [self loadInterstitialAdWithExtra:nil
                     expectSoundEnabled:!GADMobileAds.sharedInstance.applicationMuted];
  id<FADInterstitialEventListener> listener =
      (id<FADInterstitialEventListener>)delegate.interstitialAd;
  FADErrorCode expectedErrorCode = kFADErrorCodePlayerError;
  [listener fiveInterstitialAd:_interstitialMock didFailedToShowAdWithError:expectedErrorCode];
  NSError *presentError = delegate.didFailToPresentError;
  NSError *expectedError = [[NSError alloc] initWithDomain:GADMediationAdapterFiveAdErrorDomain
                                                      code:expectedErrorCode
                                                  userInfo:nil];
  XCTAssertEqual(presentError.code, expectedError.code);
  XCTAssertEqualObjects(presentError.domain, expectedError.domain);
}

- (void)testUnhandledEvents {
  // Following events are not handled by the GoogleMobileAds's interstitial event delegate, but
  // checking invoking them does not crash the running app.
  AUTKMediationInterstitialAdEventDelegate *delegate =
      [self loadInterstitialAdWithExtra:nil
                     expectSoundEnabled:!GADMobileAds.sharedInstance.applicationMuted];
  id<FADInterstitialEventListener> listener =
      (id<FADInterstitialEventListener>)delegate.interstitialAd;
  [listener fiveInterstitialAdFullScreenDidOpen:_interstitialMock];
  [listener fiveInterstitialAdDidPlay:_interstitialMock];
  [listener fiveInterstitialAdDidPause:_interstitialMock];
  [listener fiveInterstitialAdDidViewThrough:_interstitialMock];
}

- (void)testRepeatedLoadCallbackPreservesEventDelegate {
  id slotConfigMock = OCMClassMock([FADAdSlotConfig class]);
  OCMStub(ClassMethod([slotConfigMock configWithSlotId:kTestSlotID])).andReturn(slotConfigMock);
  id adLoaderClassMock = OCMClassMock([FADAdLoader class]);
  OCMStub(ClassMethod([adLoaderClassMock adLoaderForConfig:OCMOCK_ANY
                                                  outError:[OCMArg anyObjectRef]]))
      .andReturn(adLoaderClassMock);
  __block void (^capturedLoadCallback)(FADInterstitial *_Nullable interstitialAd,
                                       NSError *_Nullable adLoadError);
  OCMExpect([adLoaderClassMock loadInterstitialAdWithConfig:slotConfigMock
                                           withLoadCallback:OCMOCK_ANY])
      .andDo(^(NSInvocation *invocation) {
        __unsafe_unretained void (^completionHandler)(FADInterstitial *_Nullable interstitialAd,
                                                      NSError *_Nullable adLoadError);
        [invocation getArgument:&completionHandler atIndex:3];
        capturedLoadCallback = [completionHandler copy];
        completionHandler(self->_interstitialMock, nil);
      });
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{
    GADMediationAdapterLineCredentialKeyApplicationID : kTestApplicationID,
    GADMediationAdapterLineCredentialKeyAdUnit : kTestSlotID
  };
  AUTKMediationInterstitialAdConfiguration *configuration =
      [[AUTKMediationInterstitialAdConfiguration alloc] init];
  configuration.credentials = credentials;
  AUTKMediationInterstitialAdEventDelegate *delegate =
      AUTKWaitAndAssertLoadInterstitialAd(_adapter, configuration);
  UIViewController *viewController = [[UIViewController alloc] init];
  id secondInterstitialMock = OCMClassMock([FADInterstitial class]);
  OCMExpect([(FADInterstitial *)_interstitialMock showWithViewController:viewController]);
  OCMReject([(FADInterstitial *)secondInterstitialMock setEventListener:OCMOCK_ANY]);
  OCMReject([(FADInterstitial *)secondInterstitialMock enableSound:YES]);
  OCMReject([(FADInterstitial *)secondInterstitialMock enableSound:NO]);
  OCMReject([(FADInterstitial *)secondInterstitialMock showWithViewController:OCMOCK_ANY]);
  id<GADMediationInterstitialAd> mediationInterstitialAd = delegate.interstitialAd;
  id<FADInterstitialEventListener> listener =
      (id<FADInterstitialEventListener>)mediationInterstitialAd;

  // Simulate a duplicate load-success callback from the FiveAd SDK with a distinct ad.
  capturedLoadCallback(secondInterstitialMock, nil);
  [mediationInterstitialAd presentFromViewController:viewController];
  [listener fiveInterstitialAdDidImpression:_interstitialMock];
  [listener fiveInterstitialAdDidClick:_interstitialMock];
  [listener fiveInterstitialAdFullScreenDidClose:_interstitialMock];

  XCTAssertEqual(delegate.willPresentFullScreenViewInvokeCount, 1);
  XCTAssertEqual(delegate.reportImpressionInvokeCount, 1);
  XCTAssertEqual(delegate.reportClickInvokeCount, 1);
  XCTAssertEqual(delegate.didDismissFullScreenViewInvokeCount, 1);
  OCMVerifyAll(_interstitialMock);
  OCMVerifyAll(secondInterstitialMock);
  OCMVerifyAll(adLoaderClassMock);
  [secondInterstitialMock stopMocking];
  [slotConfigMock stopMocking];
  [adLoaderClassMock stopMocking];
}

@end
