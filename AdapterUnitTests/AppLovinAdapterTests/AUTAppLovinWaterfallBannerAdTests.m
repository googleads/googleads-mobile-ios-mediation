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

#import "AppLovinAdapter-Swift.h"
#import "GADMediationAdapterAppLovin.h"

#import <AdapterUnitTestKit/AUTKAdConfiguration.h>
#import <AdapterUnitTestKit/AUTKMediationBannerAdLoadAssertions.h>
#import <AppLovinSDK/AppLovinSDK.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <OCMock/OCMock.h>
#import <XCTest/XCTest.h>

/// Tests for loading and showing AppLovin banner ads through Waterfall.
///
/// This test class tests loading Waterfall Banner ads through GADMediationAdapterAppLovin and also
/// tests that GADMWaterfallAppLovinBannerRenderer correctly handles all the Banner ad lifecycle
/// callbacks and that it returns the expected Banner ad view.
@interface AUTAppLovinWaterfallBannerAdTests : XCTestCase
@property(nonatomic, assign) UIUserInterfaceIdiom deviceUserInterfaceIdiom;
@end

// AppLovin expects an SDK Key of 86 characters
static NSString *const kSDKKey =
    @"12345678901234567890123456789012345678901234567890123456789012345678901234567890123456";
// AppLovin expects a zone ID of 16 characters
static NSString *const kZoneId = @"1234567890123456";

@implementation AUTAppLovinWaterfallBannerAdTests {
  /// An adapter instance that is used to test loading an ad.
  GADMediationAdapterAppLovin *_adapter;
  /// Mock for ALSdk.
  id _appLovinSdkMock;
  /// Mock for ALAdView.
  id _appLovinAdViewMock;
  /// Mock for ALAdService.
  id _serviceMock;
  /// Mock for GADMediationAdapterAppLovin class.
  id _adapterClassMock;
  /// Mock for UIDevice.
  id _deviceMock;

  /// Delegate for handling AppLovin SDK callbacks.
  id<ALAdLoadDelegate, ALAdDisplayDelegate, ALAdViewEventDelegate> _appLovinDelegate;

  /// Mock loaded ad.
  id _adMock;
}

- (UIUserInterfaceIdiom)currentDeviceUserInterfaceIdiom {
  return _deviceUserInterfaceIdiom;
}

- (void)setUp {
  [super setUp];
  _deviceUserInterfaceIdiom = UIUserInterfaceIdiomPhone;
  _adapter = [[GADMediationAdapterAppLovin alloc] init];

  _appLovinSdkMock = OCMClassMock([ALSdk class]);
  _appLovinAdViewMock = OCMClassMock([ALAdView class]);
  _serviceMock = OCMClassMock([ALAdService class]);
  _adapterClassMock = OCMClassMock([GADMediationAdapterAppLovin class]);
  _deviceMock = OCMClassMock([UIDevice class]);

  OCMStub(ClassMethod([_deviceMock currentDevice])).andReturn(_deviceMock);
  OCMStub([_deviceMock userInterfaceIdiom])
      .andCall(self, @selector(currentDeviceUserInterfaceIdiom));

  OCMStub(ClassMethod([_adapterClassMock createAdViewWith:OCMOCK_ANY size:OCMOCK_ANY]))
      .andReturn(_appLovinAdViewMock);

  OCMStub([_appLovinSdkMock adService]).andReturn(_serviceMock);
  OCMStub(ClassMethod([_appLovinSdkMock shared])).andReturn(_appLovinSdkMock);
  OCMStub(([_appLovinSdkMock
      initializeWithConfiguration:OCMOCK_ANY
                completionHandler:[OCMArg invokeBlockWithArgs:[NSNull null], nil]]));

  _adMock = OCMClassMock([ALAd class]);
}

- (void)tearDown {
  GADRequestConfiguration *requestConfiguration = GADMobileAds.sharedInstance.requestConfiguration;

  // Reset child-directed and under-age tags.
  requestConfiguration.tagForChildDirectedTreatment = nil;
  requestConfiguration.tagForUnderAgeOfConsent = nil;
  requestConfiguration.ageRestrictedTreatment = GADAgeRestrictedTreatmentUnspecified;

  [_appLovinSdkMock stopMocking];
  [_appLovinAdViewMock stopMocking];
  [_serviceMock stopMocking];
  [_adapterClassMock stopMocking];
  [_deviceMock stopMocking];
  [_adMock stopMocking];

  [super tearDown];
}

/// Loads a banner ad on the adapter with the specified size and zone ID, asserts load success,
/// and returns the delegate for ad lifecycle events.
- (nonnull AUTKMediationBannerAdEventDelegate *)loadAdWithSize:(GADAdSize)adSize
                                                appLovinAdSize:(ALAdSize *)appLovinAdSize
                                                        zoneID:(nullable NSString *)zoneID {
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];
  GADMediationAdapterAppLovin *adapter = [[GADMediationAdapterAppLovin alloc] init];
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  if (zoneID) {
    credentials.settings = @{@"sdkKey" : kSDKKey, @"zone_id" : zoneID};
  } else {
    credentials.settings = @{@"sdkKey" : kSDKKey};
  }
  config.credentials = credentials;
  config.adSize = adSize;

  if (zoneID) {
    OCMStub([_serviceMock loadNextAdForZoneIdentifier:zoneID
                                            andNotify:[OCMArg checkWithBlock:^BOOL(id obj) {
                                              self->_appLovinDelegate = obj;
                                              return obj;
                                            }]])
        .andDo(^(NSInvocation *invocation) {
          [self->_appLovinDelegate adService:self->_serviceMock didLoadAd:self->_adMock];
        });
  } else {
    OCMStub([_serviceMock loadNextAd:appLovinAdSize
                           andNotify:[OCMArg checkWithBlock:^BOOL(id obj) {
                             self->_appLovinDelegate = obj;
                             return obj;
                           }]])
        .andDo(^(NSInvocation *invocation) {
          [self->_appLovinDelegate adService:self->_serviceMock didLoadAd:self->_adMock];
        });
  }

  AUTKMediationBannerAdEventDelegate *eventDelegate =
      AUTKWaitAndAssertLoadBannerAd(adapter, config);
  XCTAssertNotNil(eventDelegate);
  return eventDelegate;
}

/// Loads a standard banner ad on the adapter, asserts load success and returns the delegate for
/// ad lifecycle events.
- (nonnull AUTKMediationBannerAdEventDelegate *)loadAdAndAssertLoadSuccess {
  return [self loadAdWithSize:GADAdSizeBanner appLovinAdSize:ALAdSize.banner zoneID:nil];
}

#pragma mark - Ad Load events

- (void)testLoadBannerAdWithoutZoneId {
  [self loadAdWithSize:GADAdSizeBanner appLovinAdSize:ALAdSize.banner zoneID:nil];
}

- (void)testLoadBannerAdWithZoneId {
  [self loadAdWithSize:GADAdSizeBanner appLovinAdSize:ALAdSize.banner zoneID:kZoneId];
}

- (void)testLoadMrecBannerAdWithoutZoneId {
  [self loadAdWithSize:GADAdSizeMediumRectangle appLovinAdSize:ALAdSize.mrec zoneID:nil];
}

- (void)testLoadMrecBannerAdWithZoneId {
  [self loadAdWithSize:GADAdSizeMediumRectangle appLovinAdSize:ALAdSize.mrec zoneID:kZoneId];
}

- (void)testLoadLeaderboardBannerAdWithoutZoneId {
  self.deviceUserInterfaceIdiom = UIUserInterfaceIdiomPad;
  [self loadAdWithSize:GADAdSizeLeaderboard appLovinAdSize:ALAdSize.leader zoneID:nil];
}

- (void)testLoadLeaderboardBannerAdWithZoneId {
  self.deviceUserInterfaceIdiom = UIUserInterfaceIdiomPad;
  [self loadAdWithSize:GADAdSizeLeaderboard appLovinAdSize:ALAdSize.leader zoneID:kZoneId];
}

- (void)testLoadBannerAdSetsFrameToClosestSize {
  GADAdSize requestedSize = GADAdSizeFromCGSize(CGSizeMake(350, 55));
  // GADAdSizeBanner (320x50) is the closest valid AppLovin ad size for 350x55.
  CGSize expectedCGSize = CGSizeFromGADAdSize(GADAdSizeBanner);
  OCMExpect(
      [_appLovinAdViewMock setFrame:CGRectMake(0, 0, expectedCGSize.width, expectedCGSize.height)]);

  [self loadAdWithSize:requestedSize appLovinAdSize:ALAdSize.banner zoneID:nil];

  OCMVerifyAll(_appLovinAdViewMock);
}

- (void)testRepeatedDidLoadPreservesEventDelegate {
  AUTKMediationBannerAdEventDelegate *delegate = [self loadAdAndAssertLoadSuccess];

  [_appLovinDelegate adService:_serviceMock didLoadAd:_adMock];
  [_appLovinDelegate ad:_adMock wasDisplayedIn:_appLovinAdViewMock];
  [_appLovinDelegate ad:_adMock wasClickedIn:_appLovinAdViewMock];

  XCTAssertEqual(delegate.reportImpressionInvokeCount, 1);
  XCTAssertEqual(delegate.reportClickInvokeCount, 1);
}

- (void)testLoadFailureIfAppLovinFailsToLoad {
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{@"sdkKey" : kSDKKey, @"zone_id" : kZoneId};
  config.credentials = credentials;
  config.adSize = GADAdSizeBanner;
  OCMStub([_serviceMock loadNextAdForZoneIdentifier:kZoneId
                                          andNotify:[OCMArg checkWithBlock:^BOOL(id obj) {
                                            self->_appLovinDelegate = obj;
                                            return obj;
                                          }]])
      .andDo(^(NSInvocation *invocation) {
        [self->_appLovinDelegate adService:self->_serviceMock didFailToLoadAdWithError:1001];
      });
  NSError *expectedError =
      [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.sdkErrorDomain
                                 code:1001
                             userInfo:nil];

  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadFailureIfSizeIsNotSupportedByAppLovin {
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{@"sdkKey" : kSDKKey, @"zone_id" : kZoneId};
  config.credentials = credentials;
  config.adSize = GADAdSizeSkyscraper;

  NSError *expectedError =
      [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                 code:GADMAdapterAppLovinErrorBannerSizeMismatch
                             userInfo:nil];
  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadFailureForInvalidAppLovinZoneId {
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  // AppLovin expects a zone ID of 16 characters. This is an invalid zone ID.
  NSString *invalidZoneID = @"12";
  credentials.settings = @{@"sdkKey" : kSDKKey, @"zone_id" : invalidZoneID};
  config.credentials = credentials;
  NSError *expectedError =
      [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                 code:GADMAdapterAppLovinErrorInvalidServerParameters
                             userInfo:nil];

  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadFailureIfAppLovinSdkKeyIsAbsent {
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{@"zone_id" : kZoneId};
  config.credentials = credentials;
  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                                      code:GADMAdapterAppLovinErrorMissingSDKKey
                                                  userInfo:nil];

  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadFailureIfALSdkSharedReturnsNil {
  [_appLovinSdkMock stopMocking];
  _appLovinSdkMock = OCMClassMock([ALSdk class]);
  OCMStub(ClassMethod([_appLovinSdkMock shared])).andReturn(nil);
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{@"sdkKey" : kSDKKey, @"zone_id" : kZoneId};
  config.credentials = credentials;
  config.adSize = GADAdSizeBanner;

  NSError *expectedError =
      [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                 code:GADMAdapterAppLovinErrorAppLovinSDKNotInitialized
                             userInfo:nil];

  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

#pragma mark - Effects of child tag and under-age tag on ad load

- (void)testLoadSuccessIfChildTagIsNilAndUnderAgeTagIsNil {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = nil;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = nil;

  [self loadAdAndAssertLoadSuccess];
}

- (void)testLoadSuccessIfChildTagIsNilAndUnderAgeTagIsFalse {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = nil;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = @NO;

  [self loadAdAndAssertLoadSuccess];
}

- (void)testLoadFailureIfChildTagIsNilAndUnderAgeTagIsTrue {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = nil;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = @YES;
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                                      code:GADMAdapterAppLovinErrorChildUser
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadSuccessIfChildTagIsFalseAndUnderAgeTagIsNil {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = @NO;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = nil;

  [self loadAdAndAssertLoadSuccess];
}

- (void)testLoadSuccessIfChildTagIsFalseAndUnderAgeTagIsFalse {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = @NO;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = @NO;

  [self loadAdAndAssertLoadSuccess];
}

- (void)testLoadFailureIfChildTagIsFalseAndUnderAgeTagIsTrue {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = @NO;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = @YES;
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                                      code:GADMAdapterAppLovinErrorChildUser
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadFailureIfChildTagIsTrueAndUnderAgeTagIsNil {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = @YES;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = nil;
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                                      code:GADMAdapterAppLovinErrorChildUser
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadFailureIfChildTagIsTrueAndUnderAgeTagIsFalse {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = @YES;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = @NO;
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                                      code:GADMAdapterAppLovinErrorChildUser
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadFailureIfChildTagIsTrueAndUnderAgeTagIsTrue {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = @YES;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = @YES;
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                                      code:GADMAdapterAppLovinErrorChildUser
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

- (void)testLoadFailureIfUserIsTaggedAsChildWithAgeRestrictedTreatment {
  GADMobileAds.sharedInstance.requestConfiguration.ageRestrictedTreatment =
      GADAgeRestrictedTreatmentChild;
  AUTKMediationBannerAdConfiguration *config = [[AUTKMediationBannerAdConfiguration alloc] init];

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterAppLovinConstant.errorDomain
                                                      code:GADMAdapterAppLovinErrorChildUser
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadBannerAdFailure(_adapter, config, expectedError);
}

#pragma mark - Ad View

- (void)testGetView {
  AUTKMediationBannerAdEventDelegate *eventDelegate = [self loadAdAndAssertLoadSuccess];

  XCTAssertEqual([eventDelegate.bannerAd view], _appLovinAdViewMock);
}

#pragma mark - Ad Lifecycle events

- (void)testAdDisplayed {
  AUTKMediationBannerAdEventDelegate *delegate = [self loadAdAndAssertLoadSuccess];

  [_appLovinDelegate ad:_adMock wasDisplayedIn:_appLovinAdViewMock];

  XCTAssertTrue(delegate.reportImpressionInvokeCount == 1);
}

- (void)testAdFailedToDisplay {
  AUTKMediationBannerAdEventDelegate *delegate = [self loadAdAndAssertLoadSuccess];

  // Let AppLovin's ad display fail with a fictitious AppLovin error code 1005.
  [_appLovinDelegate ad:_adMock didFailToDisplayInAdView:_appLovinAdViewMock withError:1005];

  XCTAssertEqual(delegate.didFailToPresentError.code, 1005);
  XCTAssertEqualObjects(delegate.didFailToPresentError.domain,
                        GADMAdapterAppLovinConstant.sdkErrorDomain);
}

- (void)testAdClick {
  AUTKMediationBannerAdEventDelegate *delegate = [self loadAdAndAssertLoadSuccess];

  [_appLovinDelegate ad:_adMock wasClickedIn:_appLovinAdViewMock];

  XCTAssertTrue(delegate.reportClickInvokeCount == 1);
}

- (void)testDidPresentFullscreen {
  AUTKMediationBannerAdEventDelegate *delegate = [self loadAdAndAssertLoadSuccess];

  [_appLovinDelegate ad:_adMock didPresentFullscreenForAdView:_appLovinAdViewMock];

  XCTAssertTrue(delegate.willPresentFullScreenViewInvokeCount == 1);
}

- (void)testDidDismissFullscreen {
  AUTKMediationBannerAdEventDelegate *delegate = [self loadAdAndAssertLoadSuccess];

  [_appLovinDelegate ad:_adMock didDismissFullscreenForAdView:_appLovinAdViewMock];

  XCTAssertTrue(delegate.didDismissFullScreenViewInvokeCount == 1);
}

- (void)testUnhandledEventsResultInNoCrash {
  [self loadAdAndAssertLoadSuccess];

  [_appLovinDelegate ad:_adMock wasHiddenIn:_appLovinAdViewMock];
  [_appLovinDelegate ad:_adMock willDismissFullscreenForAdView:_appLovinAdViewMock];
  [_appLovinDelegate ad:_adMock willLeaveApplicationForAdView:_appLovinAdViewMock];
}

@end
