// Copyright 2022 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

#import "GADMediationAdapterMintegral.h"

#import <AdapterUnitTestKit/AUTKAdConfiguration.h>
#import <AdapterUnitTestKit/AUTKMediationNativeAdLoadAssertions.h>
#import <GoogleMobileAds/GoogleMobileAds.h>
#import <MTGSDK/MTGAdChoicesView.h>
#import <MTGSDK/MTGBidNativeAdManager.h>
#import <MTGSDK/MTGSDK.h>
#import <OCMock/OCMock.h>
#import <XCTest/XCTest.h>

#import "GADMAdapterMintegralExtras.h"
#import "GADMediationAdapterMintegralConstants.h"

static NSString *const kPlacementID = @"12345";
static NSString *const kUnitID = @"67890";
static NSString *const kBidResponse = @"bidResponse";

@interface AUTMintegralRTBNativeAdTests : XCTestCase
@end

@implementation AUTMintegralRTBNativeAdTests {
  /// An adapter instance that is used to test loading an ad.
  GADMediationAdapterMintegral *_adapter;

  /// A mock instance of MTGBidNativeAdManager.
  id _nativeAdMock;

  /// A mock instance of MTGAdChoicesView.
  id _adChoicesViewMock;

  /// An ad loader.
  __block id<MTGBidNativeAdManagerDelegate, GADMediationNativeAd, MTGMediaViewDelegate> _adLoader;

  /// View controller for presentation passed to _nativeAdMock.
  UIViewController *_presentingViewController;

  MTGCampaign *_campaign;
}

- (void)setUp {
  [super setUp];

  _presentingViewController = [[UIViewController alloc] init];
  _campaign = [[MTGCampaign alloc] init];
  _campaign.appName = @"test app";
  _campaign.appDesc = @"app desc";
  _campaign.adCall = @"ad call";

  _campaign.iconUrl = @"https://www.fake_icon.com";
  _adapter = [[GADMediationAdapterMintegral alloc] init];

  _adChoicesViewMock = OCMClassMock([MTGAdChoicesView class]);
  OCMStub([_adChoicesViewMock alloc]).andReturn(_adChoicesViewMock);
  OCMStub([_adChoicesViewMock initWithFrame:CGRectZero]).andReturn(_adChoicesViewMock);

  _nativeAdMock = OCMClassMock([MTGBidNativeAdManager class]);
  OCMStub([_nativeAdMock alloc]).andReturn(_nativeAdMock);
  OCMStub([_nativeAdMock initWithPlacementId:kPlacementID
                                      unitID:kUnitID
                    presentingViewController:_presentingViewController])
      .andReturn(_nativeAdMock);

  // Whenever a delegate is set, save it and assert that it has the appropriate delegate type.
  OCMStub([_nativeAdMock setDelegate:[OCMArg checkWithBlock:^BOOL(id obj) {
                           self->_adLoader = obj;
                           return [obj conformsToProtocol:@protocol(MTGBidNativeAdManagerDelegate)];
                         }]]);
}

- (void)tearDown {
  [_nativeAdMock stopMocking];
  [_adChoicesViewMock stopMocking];
  _adLoader = nil;
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = nil;
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = nil;
  GADMobileAds.sharedInstance.requestConfiguration.ageRestrictedTreatment =
      GADAgeRestrictedTreatmentUnspecified;
  [super tearDown];
}

- (nonnull AUTKMediationNativeAdEventDelegate *)loadAd {
  NSData *watermarkData = [@"watermark" dataUsingEncoding:NSUTF8StringEncoding];
  // Must pass through the watermark.
  OCMExpect([_nativeAdMock setExtraInfo:watermarkData forKey:@"admob_watermark"]);

  OCMStub([_nativeAdMock loadWithBidToken:kBidResponse]).andDo(^(NSInvocation *invocation) {
    [self->_adLoader nativeAdsLoaded:@[ self->_campaign ] bidNativeManager:self->_nativeAdMock];
  });
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterMintegralPlacementID : kPlacementID, GADMAdapterMintegralAdUnitID : kUnitID};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.watermark = watermarkData;
  configuration.topViewController = _presentingViewController;

  AUTKMediationNativeAdEventDelegate *eventDelegate =
      AUTKWaitAndAssertLoadNativeAd(_adapter, configuration);
  XCTAssertNotNil(_adLoader);

  [_nativeAdMock verify];
  return eventDelegate;
}

- (void)testLoadAd {
  [self loadAd];
  XCTAssertEqual([[MTGSDK sharedInstance] coppa], MTGBoolUnknown);

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqualObjects([_adLoader body], @"app desc");
  XCTAssertEqualObjects([_adLoader callToAction], @"ad call");

  XCTAssertEqual([_adLoader adChoicesView], _adChoicesViewMock);

  XCTAssertTrue([_adLoader hasVideoContent]);
  XCTAssertTrue([_adLoader handlesUserImpressions]);
  XCTAssertTrue([_adLoader handlesUserClicks]);

  XCTAssertNil([_adLoader images]);
  XCTAssertNil([_adLoader store]);
  XCTAssertNil([_adLoader price]);
  XCTAssertNil([_adLoader advertiser]);
  XCTAssertNil([_adLoader extraAssets]);
}

- (void)testLoadAdWithTagForChildIsYes {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = @YES;
  [self loadAd];
  XCTAssertEqual([[MTGSDK sharedInstance] coppa], MTGBoolYes);

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqualObjects([_adLoader body], @"app desc");
  XCTAssertEqualObjects([_adLoader callToAction], @"ad call");

  XCTAssertEqual([_adLoader adChoicesView], _adChoicesViewMock);

  XCTAssertTrue([_adLoader hasVideoContent]);
  XCTAssertTrue([_adLoader handlesUserImpressions]);
  XCTAssertTrue([_adLoader handlesUserClicks]);

  XCTAssertNil([_adLoader images]);
  XCTAssertNil([_adLoader store]);
  XCTAssertNil([_adLoader price]);
  XCTAssertNil([_adLoader advertiser]);
  XCTAssertNil([_adLoader extraAssets]);
}

- (void)testLoadAdWithTagForChildIsNo {
  GADMobileAds.sharedInstance.requestConfiguration.tagForChildDirectedTreatment = @NO;
  [self loadAd];
  XCTAssertEqual([[MTGSDK sharedInstance] coppa], MTGBoolNo);

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqualObjects([_adLoader body], @"app desc");
  XCTAssertEqualObjects([_adLoader callToAction], @"ad call");

  XCTAssertEqual([_adLoader adChoicesView], _adChoicesViewMock);

  XCTAssertTrue([_adLoader hasVideoContent]);
  XCTAssertTrue([_adLoader handlesUserImpressions]);
  XCTAssertTrue([_adLoader handlesUserClicks]);

  XCTAssertNil([_adLoader images]);
  XCTAssertNil([_adLoader store]);
  XCTAssertNil([_adLoader price]);
  XCTAssertNil([_adLoader advertiser]);
  XCTAssertNil([_adLoader extraAssets]);
}

- (void)testLoadAdWithTagForUnderAgeIsYes {
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = @YES;
  [self loadAd];
  XCTAssertEqual([[MTGSDK sharedInstance] coppa], MTGBoolYes);

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqualObjects([_adLoader body], @"app desc");
  XCTAssertEqualObjects([_adLoader callToAction], @"ad call");

  XCTAssertEqual([_adLoader adChoicesView], _adChoicesViewMock);

  XCTAssertTrue([_adLoader hasVideoContent]);
  XCTAssertTrue([_adLoader handlesUserImpressions]);
  XCTAssertTrue([_adLoader handlesUserClicks]);

  XCTAssertNil([_adLoader images]);
  XCTAssertNil([_adLoader store]);
  XCTAssertNil([_adLoader price]);
  XCTAssertNil([_adLoader advertiser]);
  XCTAssertNil([_adLoader extraAssets]);
}

- (void)testLoadAdWithTagForUnderAgeIsNo {
  GADMobileAds.sharedInstance.requestConfiguration.tagForUnderAgeOfConsent = @NO;
  [self loadAd];
  XCTAssertEqual([[MTGSDK sharedInstance] coppa], MTGBoolNo);

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqualObjects([_adLoader body], @"app desc");
  XCTAssertEqualObjects([_adLoader callToAction], @"ad call");

  XCTAssertEqual([_adLoader adChoicesView], _adChoicesViewMock);

  XCTAssertTrue([_adLoader hasVideoContent]);
  XCTAssertTrue([_adLoader handlesUserImpressions]);
  XCTAssertTrue([_adLoader handlesUserClicks]);

  XCTAssertNil([_adLoader images]);
  XCTAssertNil([_adLoader store]);
  XCTAssertNil([_adLoader price]);
  XCTAssertNil([_adLoader advertiser]);
  XCTAssertNil([_adLoader extraAssets]);
}

- (void)testLoadAdWithAgeRestrictedTreatmentIsChild {
  GADMobileAds.sharedInstance.requestConfiguration.ageRestrictedTreatment =
      GADAgeRestrictedTreatmentChild;
  [self loadAd];
  XCTAssertEqual([[MTGSDK sharedInstance] coppa], MTGBoolYes);

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqualObjects([_adLoader body], @"app desc");
  XCTAssertEqualObjects([_adLoader callToAction], @"ad call");

  XCTAssertEqual([_adLoader adChoicesView], _adChoicesViewMock);

  XCTAssertTrue([_adLoader hasVideoContent]);
  XCTAssertTrue([_adLoader handlesUserImpressions]);
  XCTAssertTrue([_adLoader handlesUserClicks]);

  XCTAssertNil([_adLoader images]);
  XCTAssertNil([_adLoader store]);
  XCTAssertNil([_adLoader price]);
  XCTAssertNil([_adLoader advertiser]);
  XCTAssertNil([_adLoader extraAssets]);
}

- (void)testLoadAdWithAgeRestrictedTreatmentIsTeen {
  GADMobileAds.sharedInstance.requestConfiguration.ageRestrictedTreatment =
      GADAgeRestrictedTreatmentTeen;
  [self loadAd];
  XCTAssertEqual([[MTGSDK sharedInstance] coppa], MTGBoolUnknown);

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqualObjects([_adLoader body], @"app desc");
  XCTAssertEqualObjects([_adLoader callToAction], @"ad call");

  XCTAssertEqual([_adLoader adChoicesView], _adChoicesViewMock);

  XCTAssertTrue([_adLoader hasVideoContent]);
  XCTAssertTrue([_adLoader handlesUserImpressions]);
  XCTAssertTrue([_adLoader handlesUserClicks]);

  XCTAssertNil([_adLoader images]);
  XCTAssertNil([_adLoader store]);
  XCTAssertNil([_adLoader price]);
  XCTAssertNil([_adLoader advertiser]);
  XCTAssertNil([_adLoader extraAssets]);
}

- (void)testLoadAdWithAgeRestrictedTreatmentIsUnspecified {
  GADMobileAds.sharedInstance.requestConfiguration.ageRestrictedTreatment =
      GADAgeRestrictedTreatmentUnspecified;
  [self loadAd];
  XCTAssertEqual([[MTGSDK sharedInstance] coppa], MTGBoolUnknown);

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqualObjects([_adLoader body], @"app desc");
  XCTAssertEqualObjects([_adLoader callToAction], @"ad call");

  XCTAssertEqual([_adLoader adChoicesView], _adChoicesViewMock);

  XCTAssertTrue([_adLoader hasVideoContent]);
  XCTAssertTrue([_adLoader handlesUserImpressions]);
  XCTAssertTrue([_adLoader handlesUserClicks]);

  XCTAssertNil([_adLoader images]);
  XCTAssertNil([_adLoader store]);
  XCTAssertNil([_adLoader price]);
  XCTAssertNil([_adLoader advertiser]);
  XCTAssertNil([_adLoader extraAssets]);
}

- (void)testMediaViewDelegateMethods {
  AUTKMediationNativeAdEventDelegate *adEventDelegate = [self loadAd];

  MTGMediaView *mediaView = (MTGMediaView *)[_adLoader mediaView];
  XCTAssertNotNil(mediaView);

  [_adLoader MTGMediaViewWillEnterFullscreen:mediaView];
  XCTAssertEqual(adEventDelegate.willPresentFullScreenViewInvokeCount, 1);

  [_adLoader MTGMediaViewDidExitFullscreen:mediaView];
  XCTAssertEqual(adEventDelegate.didDismissFullScreenViewInvokeCount, 1);

  [_adLoader MTGMediaViewVideoDidStart:mediaView];
  XCTAssertEqual(adEventDelegate.didPlayVideoInvokeCount, 1);

  [_adLoader MTGMediaViewVideoPlayCompleted:mediaView];
  XCTAssertEqual(adEventDelegate.didEndVideoInvokeCount, 1);

  [_adLoader nativeAdDidClick:_campaign mediaView:mediaView];
  XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 1);

  [_adLoader nativeAdImpressionWithType:MTGAD_SOURCE_API_OFFER mediaView:mediaView];
  XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 1);
}

- (void)testDelegateMethods {
  AUTKMediationNativeAdEventDelegate *adEventDelegate = [self loadAd];

  [_adLoader nativeAdDidClick:_campaign bidNativeManager:_nativeAdMock];
  XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 1);

  [_adLoader nativeAdImpressionWithType:MTGAD_SOURCE_API_OFFER bidNativeManager:_nativeAdMock];
  XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 1);
}

- (void)testRepeatedLoadSuccessPreservesEventDelegate {
  AUTKMediationNativeAdEventDelegate *adEventDelegate = [self loadAd];
  UIView *originalMediaView = [_adLoader mediaView];
  UIView *originalAdChoicesView = [_adLoader adChoicesView];
  MTGCampaign *secondCampaign = [[MTGCampaign alloc] init];
  secondCampaign.appName = @"second app";
  secondCampaign.iconUrl = @"";

  // Simulate a duplicate load-success callback from the Mintegral SDK with a new campaign.
  [_adLoader nativeAdsLoaded:@[ secondCampaign ] bidNativeManager:_nativeAdMock];
  [_adLoader nativeAdDidClick:_campaign bidNativeManager:_nativeAdMock];
  [_adLoader nativeAdImpressionWithType:MTGAD_SOURCE_API_OFFER bidNativeManager:_nativeAdMock];

  XCTAssertEqualObjects([_adLoader headline], @"test app");
  XCTAssertEqual([_adLoader mediaView], originalMediaView);
  XCTAssertEqual([_adLoader adChoicesView], originalAdChoicesView);
  XCTAssertEqual(adEventDelegate.reportClickInvokeCount, 1);
  XCTAssertEqual(adEventDelegate.reportImpressionInvokeCount, 1);
}

- (void)testDidRenderInView {
  [self loadAd];

  UIView *view = [[UIView alloc] init];
  UIView *assetView = [[UIView alloc] init];
  NSDictionary<GADNativeAssetIdentifier, UIView *> *clickableAssetViews =
      @{GADNativeHeadlineAsset : assetView};
  NSDictionary<GADNativeAssetIdentifier, UIView *> *nonclickableAssetViews = @{};

  OCMExpect([_nativeAdMock registerViewForInteraction:view
                                   withClickableViews:clickableAssetViews.allValues
                                         withCampaign:_campaign]);

  [_adLoader didRenderInView:view
         clickableAssetViews:clickableAssetViews
      nonclickableAssetViews:nonclickableAssetViews
              viewController:_presentingViewController];

  OCMVerifyAll(_nativeAdMock);
}

- (void)testExtrasMuteVideoAudio {
  GADMAdapterMintegralExtras *extras = [[GADMAdapterMintegralExtras alloc] init];
  extras.muteVideoAudio = YES;

  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterMintegralPlacementID : kPlacementID, GADMAdapterMintegralAdUnitID : kUnitID};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.topViewController = _presentingViewController;
  configuration.extras = extras;

  OCMStub([_nativeAdMock loadWithBidToken:kBidResponse]).andDo(^(NSInvocation *invocation) {
    [self->_adLoader nativeAdsLoaded:@[ self->_campaign ] bidNativeManager:self->_nativeAdMock];
  });

  AUTKWaitAndAssertLoadNativeAd(_adapter, configuration);
  XCTAssertNotNil(_adLoader);

  MTGMediaView *mediaView = (MTGMediaView *)[_adLoader mediaView];
  XCTAssertTrue(mediaView.mute);
}

- (void)testLoadAdFailureWithNoCampaigns {
  OCMStub([_nativeAdMock loadWithBidToken:kBidResponse]).andDo(^(NSInvocation *invocation) {
    [self->_adLoader nativeAdsLoaded:@[] bidNativeManager:self->_nativeAdMock];
  });
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterMintegralPlacementID : kPlacementID, GADMAdapterMintegralAdUnitID : kUnitID};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.topViewController = _presentingViewController;

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterMintegralErrorDomain
                                                      code:GADMintegralErrorAdNotAvailable
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadNativeAdFailure(_adapter, configuration, expectedError);
}

- (void)testLoadAdFailureWithNilCampaigns {
  OCMStub([_nativeAdMock loadWithBidToken:kBidResponse]).andDo(^(NSInvocation *invocation) {
    [self->_adLoader nativeAdsLoaded:nil bidNativeManager:self->_nativeAdMock];
  });
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterMintegralPlacementID : kPlacementID, GADMAdapterMintegralAdUnitID : kUnitID};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.topViewController = _presentingViewController;

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterMintegralErrorDomain
                                                      code:GADMintegralErrorAdNotAvailable
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadNativeAdFailure(_adapter, configuration, expectedError);
}

- (void)testLoadAdFailureIfMintegralFailsToLoadAd {
  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterMintegralErrorDomain
                                                      code:GADMintegralErrorAdNotAvailable
                                                  userInfo:nil];
  OCMStub([_nativeAdMock loadWithBidToken:kBidResponse]).andDo(^(NSInvocation *invocation) {
    [self->_adLoader nativeAdsFailedToLoadWithError:expectedError
                                   bidNativeManager:self->_nativeAdMock];
  });
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterMintegralPlacementID : kPlacementID, GADMAdapterMintegralAdUnitID : kUnitID};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.topViewController = _presentingViewController;

  AUTKWaitAndAssertLoadNativeAdFailure(_adapter, configuration, expectedError);
}

- (void)testLoadAdFailureWithNoPlacementID {
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{GADMAdapterMintegralAdUnitID : kUnitID};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.topViewController = _presentingViewController;

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterMintegralErrorDomain
                                                      code:GADMintegralErrorInvalidServerParameters
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadNativeAdFailure(_adapter, configuration, expectedError);
}

- (void)testLoadAdFailureWithEmptyPlacementID {
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterMintegralPlacementID : @"", GADMAdapterMintegralAdUnitID : kUnitID};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.topViewController = _presentingViewController;

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterMintegralErrorDomain
                                                      code:GADMintegralErrorInvalidServerParameters
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadNativeAdFailure(_adapter, configuration, expectedError);
}

- (void)testLoadAdFailureWithNoAdUnitID {
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings = @{GADMAdapterMintegralPlacementID : kPlacementID};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.topViewController = _presentingViewController;

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterMintegralErrorDomain
                                                      code:GADMintegralErrorInvalidServerParameters
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadNativeAdFailure(_adapter, configuration, expectedError);
}

- (void)testLoadAdFailureWithEmptyAdUnitID {
  AUTKMediationCredentials *credentials = [[AUTKMediationCredentials alloc] init];
  credentials.settings =
      @{GADMAdapterMintegralPlacementID : kPlacementID, GADMAdapterMintegralAdUnitID : @""};
  AUTKMediationNativeAdConfiguration *configuration =
      [[AUTKMediationNativeAdConfiguration alloc] init];
  configuration.credentials = credentials;
  configuration.bidResponse = kBidResponse;
  configuration.topViewController = _presentingViewController;

  NSError *expectedError = [[NSError alloc] initWithDomain:GADMAdapterMintegralErrorDomain
                                                      code:GADMintegralErrorInvalidServerParameters
                                                  userInfo:nil];
  AUTKWaitAndAssertLoadNativeAdFailure(_adapter, configuration, expectedError);
}

@end
