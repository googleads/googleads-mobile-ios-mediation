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

#import "GADMAdapterMintegralRTBBannerAdLoader.h"
#import "GADMAdapterMintegralUtils.h"
#import "GADMediationAdapterMintegralConstants.h"

#import <MTGSDK/MTGSDK.h>
#import <MTGSDKBanner/MTGBannerAdView.h>
#import <MTGSDKBanner/MTGBannerAdViewDelegate.h>

@interface GADMAdapterMintegralRTBBannerAdLoader () <MTGBannerAdViewDelegate>

@end

@implementation GADMAdapterMintegralRTBBannerAdLoader {
  /// The completion handler to call when the ad loading succeeds or fails.
  GADMediationBannerLoadCompletionHandler _adLoadCompletionHandler;

  /// The ad event delegate to forward ad rendering events to the Google Mobile Ads SDK.
  __weak id<GADMediationBannerAdEventDelegate> _adEventDelegate;

  /// The Mintegral banner ad.
  MTGBannerAdView *_bannerAdView;
}

- (void)loadRTBBannerAdForAdConfiguration:
            (nonnull GADMediationBannerAdConfiguration *)adConfiguration
                        completionHandler:
                            (nonnull GADMediationBannerLoadCompletionHandler)completionHandler {
  _adLoadCompletionHandler = completionHandler;

  UIViewController *rootViewController = adConfiguration.topViewController;
  NSString *adUnitId = adConfiguration.credentials.settings[GADMAdapterMintegralAdUnitID];
  NSString *placementId = adConfiguration.credentials.settings[GADMAdapterMintegralPlacementID];
  if (!adUnitId.length || !placementId.length) {
    NSError *error = GADMAdapterMintegralErrorWithCodeAndDescription(
        GADMintegralErrorInvalidServerParameters, @"Ad Unit ID or Placement ID cannot be nil.");
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
    return;
  }

  NSError *error = nil;
  CGSize bannerSize = [GADMAdapterMintegralUtils bannerSizeFromAdConfiguration:adConfiguration
                                                                         error:&error];
  if (error) {
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
    return;
  }

  _bannerAdView = [[MTGBannerAdView alloc] initBannerAdViewWithAdSize:bannerSize
                                                          placementId:placementId
                                                               unitId:adUnitId
                                                   rootViewController:rootViewController];
  _bannerAdView.delegate = self;
  _bannerAdView.autoRefreshTime = 0;
  [_bannerAdView setExtraInfo:adConfiguration.watermark forKey:@"admob_watermark"];
  [_bannerAdView loadBannerAdWithBidToken:adConfiguration.bidResponse];
}

- (void)callLoadCompletionHandlerIfNeededWithAd:(nullable id<GADMediationBannerAd>)ad
                                          error:(nullable NSError *)error {
  GADMediationBannerLoadCompletionHandler completionHandler;
  @synchronized(self) {
    completionHandler = _adLoadCompletionHandler;
    _adLoadCompletionHandler = nil;
  }

  if (completionHandler) {
    _adEventDelegate = completionHandler(ad, error);
  }
}

#pragma mark - MTGBannerAdViewDelegate
- (void)adViewLoadSuccess:(MTGBannerAdView *)adView {
  [self callLoadCompletionHandlerIfNeededWithAd:self error:nil];
}

- (void)adViewLoadFailedWithError:(NSError *)error adView:(MTGBannerAdView *)adView {
  [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
}

- (void)adViewWillLogImpression:(MTGBannerAdView *)adView {
  [_adEventDelegate reportImpression];
}

- (void)adViewDidClicked:(MTGBannerAdView *)adView {
  [_adEventDelegate reportClick];
}

- (void)adViewWillOpenFullScreen:(MTGBannerAdView *)adView {
  [_adEventDelegate willPresentFullScreenView];
}

- (void)adViewCloseFullScreen:(MTGBannerAdView *)adView {
  [_adEventDelegate didDismissFullScreenView];
}

- (void)adViewWillLeaveApplication:(MTGBannerAdView *)adView {
  // Do nothing.
}

- (void)adViewClosed:(MTGBannerAdView *)adView {
  // Do nothing.
}

#pragma mark - GADMediationBannerAd
- (UIView *)view {
  return _bannerAdView;
}

@end
