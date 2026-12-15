// Copyright 2019 Google LLC.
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

#import "GADFBNativeRenderer.h"
#import <AdSupport/AdSupport.h>
#import <FBAudienceNetwork/FBAudienceNetwork.h>

#include <stdatomic.h>
#import "GADFBExtraAssets.h"
#import "GADFBNetworkExtras.h"
#import "GADFBUtils.h"
#import "GADMAdapterFacebookConstants.h"
#import "GADMediationAdapterFacebook.h"

@interface GADFBNativeRenderer () <GADMediationNativeAd,
                                   FBNativeAdDelegate,
                                   FBNativeBannerAdDelegate,
                                   FBMediaViewDelegate>

@end

static Class gGADNativeAdViewAdOptionsClass = nil;
static Class gFBNativeAdClass = nil;
static Class gFBNativeBannerAdClass = nil;

static void GADFBInitializeClassReferences(void) {
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    gGADNativeAdViewAdOptionsClass = [GADNativeAdViewAdOptions class];
    gFBNativeAdClass = [FBNativeAd class];
    gFBNativeBannerAdClass = [FBNativeBannerAd class];
  });
}

@implementation GADFBNativeRenderer {
  // The completion handler to call when the ad loading succeeds or fails.
  GADMediationNativeLoadCompletionHandler _adLoadCompletionHandler;

  // The Meta Audience Network native ad.
  FBNativeAdBase *_nativeAd;

  // An ad event delegate to invoke when ad rendering events occur.
  __weak id<GADMediationNativeAdEventDelegate> _adEventDelegate;

  ///  A dictionary of asset names and object pairs for assets that are not handled by properties of
  ///  the GADMediatedUnifiedNativeAd subclass
  NSDictionary *_extraAssets;

  /// Holds the state for impression being logged.
  atomic_flag _impressionLogged;

  /// Preferred position of the AdOptions view inside Meta Audience Network native ad.
  FBNativeAdOptionsViewPosition _preferredAdOptionsViewPosition;

  /// Meta Audience Network media view.
  FBMediaView *_mediaView;
}

- (void)renderNativeAdForAdConfiguration:
            (nonnull GADMediationNativeAdConfiguration *)adConfiguration
                       completionHandler:
                           (nonnull GADMediationNativeLoadCompletionHandler)completionHandler {
  GADFBInitializeClassReferences();
  // Store the ad config and completion handler for later use.
  _adLoadCompletionHandler = completionHandler;

  NSString *placementID = adConfiguration.credentials.settings[GADMAdapterFacebookBiddingPubID];
  if (!placementID) {
    NSError *error =
        GADFBErrorWithCodeAndDescription(GADFBErrorInvalidRequest, @"Placement ID cannot be nil.");
    [self callLoadCompletionHandlerIfNeededWithError:error];
    return;
  }

  // This is the default position of the AdOptions view inside Meta Audience Network native ad.
  _preferredAdOptionsViewPosition = FBNativeAdOptionsViewPositionTopRight;
  for (GADAdLoaderOptions *loaderOptions in adConfiguration.options) {
    if ([loaderOptions isKindOfClass:gGADNativeAdViewAdOptionsClass]) {
      GADNativeAdViewAdOptions *nativeAdViewOptions = (GADNativeAdViewAdOptions *)loaderOptions;
      _preferredAdOptionsViewPosition = FBNativeAdOptionsViewPositionForGADAdChoicesPosition(
          nativeAdViewOptions.preferredAdChoicesPosition);
      break;
    }
  }

  _nativeAd = [FBNativeAdBase nativeAdWithPlacementId:placementID
                                           bidPayload:adConfiguration.bidResponse
                                                error:nil];
  if ([_nativeAd isKindOfClass:gFBNativeAdClass]) {
    FBNativeAd *nativeAd = (FBNativeAd *)_nativeAd;
    nativeAd.delegate = self;
    nativeAd.preferredAdOptionsViewPosition = _preferredAdOptionsViewPosition;
  } else if ([_nativeAd isKindOfClass:gFBNativeBannerAdClass]) {
    FBNativeBannerAd *nativeBannerAd = (FBNativeBannerAd *)_nativeAd;
    nativeBannerAd.delegate = self;
    nativeBannerAd.preferredAdOptionsViewPosition = _preferredAdOptionsViewPosition;
  }

  // Adds a watermark to the ad.
  FBAdExtraHint *watermarkHint = [[FBAdExtraHint alloc] init];
  watermarkHint.mediationData = [adConfiguration.watermark base64EncodedStringWithOptions:0];
  _nativeAd.extraHint = watermarkHint;

  // Load ad.
  [_nativeAd loadAdWithBidPayload:adConfiguration.bidResponse];
}

- (nullable NSString *)advertiser {
  return _nativeAd.advertiserName;
}

- (nullable NSString *)body {
  return _nativeAd.bodyText;
}

- (nullable NSArray<GADNativeAdImage *> *)images {
  return nil;
}

- (nullable UIView *)mediaView {
  return _mediaView;
}

- (nullable UIView *)adChoicesView {
  return nil;
}

- (nullable GADNativeAdImage *)icon {
  return [[GADNativeAdImage alloc] initWithImage:_nativeAd.iconImage];
}

- (nullable NSString *)callToAction {
  return _nativeAd.callToAction;
}

- (nullable NSDictionary<NSString *, id> *)extraAssets {
  NSString *socialContext = [_nativeAd.socialContext copy];
  if (socialContext) {
    return @{GADFBSocialContext : socialContext};
  }
  return nil;
}

- (nullable NSString *)headline {
  return _nativeAd.headline;
}

- (nullable NSString *)price {
  return nil;
}

- (nullable NSDecimalNumber *)starRating {
  return nil;
}

- (nullable NSString *)store {
  return nil;
}

- (BOOL)handlesUserClicks {
  return YES;
}

- (BOOL)handlesUserImpressions {
  return YES;
}

- (void)didRenderInView:(UIView *)view
       clickableAssetViews:(NSDictionary<GADNativeAssetIdentifier, UIView *> *)clickableAssetViews
    nonclickableAssetViews:
        (NSDictionary<GADNativeAssetIdentifier, UIView *> *)nonclickableAssetViews
            viewController:(UIViewController *)viewController {
  GADFBInitializeClassReferences();
  NSArray *assets = clickableAssetViews.allValues;
  UIImageView *iconView = nil;
  if ([clickableAssetViews[GADNativeIconAsset] isKindOfClass:[UIImageView class]]) {
    iconView = (UIImageView *)clickableAssetViews[GADNativeIconAsset];
  }

  if ([_nativeAd isKindOfClass:gFBNativeAdClass]) {
    FBNativeAd *nativeAd = (FBNativeAd *)_nativeAd;
    [nativeAd registerViewForInteraction:view
                               mediaView:_mediaView
                           iconImageView:iconView
                          viewController:viewController
                          clickableViews:assets];
  } else if ([_nativeAd isKindOfClass:gFBNativeBannerAdClass]) {
    FBNativeBannerAd *nativeBannerAd = (FBNativeBannerAd *)_nativeAd;
    [nativeBannerAd registerViewForInteraction:view
                                 iconImageView:iconView
                                viewController:viewController
                                clickableViews:assets];
  }
}

- (void)didUntrackView:(UIView *)view {
  [_nativeAd unregisterView];
}

/// Returns YES if the ad has video content.
/// Because the Meta Audience Network SDK doesn't offer a way to determine whether a native ad
/// contains a video asset or not, the adapter always returns a MediaView and claims to have video
/// content.
- (BOOL)hasVideoContent {
  return YES;
}

#pragma mark - FBNativeAdDelegate

- (void)nativeAdDidLoad:(FBNativeAd *)nativeAd {
  [self nativeAdBaseDidLoad:nativeAd];
}

- (void)nativeAdDidClick:(FBNativeAd *)nativeAd {
  [self nativeAdBaseDidClick:nativeAd];
}

- (void)nativeAd:(FBNativeAd *)nativeAd didFailWithError:(NSError *)error {
  [self nativeAdBase:nativeAd didFailWithError:error];
}

- (void)nativeAdWillLogImpression:(FBNativeAd *)nativeAd {
  [self nativeAdBaseWillLogImpression:nativeAd];
}

- (void)nativeAdDidFinishHandlingClick:(FBNativeAd *)nativeAd {
  // Do nothing.
}

- (void)nativeAdDidDownloadMedia:(FBNativeAd *)nativeAd {
  // Do nothing.
}

#pragma mark - FBNativeBannerAdDelegate

- (void)nativeBannerAdDidLoad:(FBNativeBannerAd *)nativeBannerAd {
  [self nativeAdBaseDidLoad:nativeBannerAd];
}

- (void)nativeBannerAdDidClick:(FBNativeBannerAd *)nativeBannerAd {
  [self nativeAdBaseDidClick:nativeBannerAd];
}

- (void)nativeBannerAd:(FBNativeBannerAd *)nativeBannerAd didFailWithError:(NSError *)error {
  [self nativeAdBase:nativeBannerAd didFailWithError:error];
}

- (void)nativeBannerAdWillLogImpression:(FBNativeBannerAd *)nativeBannerAd {
  [self nativeAdBaseWillLogImpression:nativeBannerAd];
}

- (nullable GADMediationNativeLoadCompletionHandler)takeLoadCompletionHandler {
  GADMediationNativeLoadCompletionHandler completionHandler;
  @synchronized(self) {
    completionHandler = _adLoadCompletionHandler;
    _adLoadCompletionHandler = nil;
  }
  return completionHandler;
}

- (void)callLoadCompletionHandlerIfNeededWithError:(nullable NSError *)error {
  GADMediationNativeLoadCompletionHandler completionHandler = [self takeLoadCompletionHandler];
  if (completionHandler) {
    completionHandler(nil, error);
  }
}

#pragma mark - Common delegate methods

- (void)nativeAdBaseDidLoad:(FBNativeAdBase *)nativeAd {
  GADMediationNativeLoadCompletionHandler completionHandler = [self takeLoadCompletionHandler];
  if (!completionHandler) {
    return;
  }
  GADFBInitializeClassReferences();
  if (_nativeAd) {
    [_nativeAd unregisterView];
  }
  _nativeAd = nativeAd;
  if ([nativeAd isKindOfClass:gFBNativeAdClass]) {
    _mediaView = [[FBMediaView alloc] init];
    _mediaView.delegate = self;
  }
  _adEventDelegate = completionHandler(self, nil);
}

- (void)nativeAdBaseDidClick:(FBNativeAdBase *)nativeAd {
  [_adEventDelegate reportClick];
}

- (void)nativeAdBase:(FBNativeAdBase *)nativeAd didFailWithError:(NSError *)error {
  [self callLoadCompletionHandlerIfNeededWithError:error];
}

- (void)nativeAdBaseWillLogImpression:(FBNativeAdBase *)nativeAd {
  if (atomic_flag_test_and_set(&_impressionLogged)) {
    GADFB_LOG(@"FBNativeAd is trying to log an impression again. Adapter will ignore "
              @"duplicate impression pings.");
    return;
  }
  [_adEventDelegate reportImpression];
}

#pragma mark - FBMediaViewDelegate

- (void)mediaViewVideoDidComplete:(FBMediaView *)mediaView {
  [_adEventDelegate didEndVideo];
}

- (void)mediaViewVideoDidPlay:(FBMediaView *)mediaView {
  [_adEventDelegate didPlayVideo];
}

- (void)mediaViewVideoDidPause:(FBMediaView *)mediaView {
  [_adEventDelegate didPauseVideo];
}

- (void)mediaViewWillEnterFullscreen:(FBMediaView *)mediaView {
  [_adEventDelegate willPresentFullScreenView];
}

- (void)mediaViewDidExitFullscreen:(FBMediaView *)mediaView {
  [_adEventDelegate didDismissFullScreenView];
}

- (void)mediaView:(FBMediaView *)mediaView videoVolumeDidChange:(float)volume {
  // Do nothing.
}

- (void)mediaViewDidLoad:(FBMediaView *)mediaView {
  // Do nothing.
}

@end
