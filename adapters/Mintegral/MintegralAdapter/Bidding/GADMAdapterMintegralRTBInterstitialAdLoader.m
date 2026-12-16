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

#import "GADMAdapterMintegralRTBInterstitialAdLoader.h"
#import "GADMAdapterMintegralExtras.h"
#import "GADMAdapterMintegralUtils.h"
#import "GADMediationAdapterMintegralConstants.h"

#import <MTGSDKNewInterstitial/MTGNewInterstitialBidAdManager.h>
#import <MTGSDKNewInterstitial/MTGSDKNewInterstitial.h>

@interface GADMAdapterMintegralRTBInterstitialAdLoader () <MTGNewInterstitialBidAdDelegate>

@end

@implementation GADMAdapterMintegralRTBInterstitialAdLoader {
  /// The completion handler to call when the ad loading succeeds or fails.
  GADMediationInterstitialLoadCompletionHandler _adLoadCompletionHandler;

  /// Ad configuration for the ad to be loaded.
  GADMediationInterstitialAdConfiguration *_adConfiguration;

  /// The Mintegral interstitial ad.
  MTGNewInterstitialBidAdManager *_interstitialAd;

  /// The ad event delegate to forward ad rendering events to the Google Mobile Ads SDK.
  __weak id<GADMediationInterstitialAdEventDelegate> _adEventDelegate;
}

- (void)loadRTBInterstitialAdForAdConfiguration:
            (nonnull GADMediationInterstitialAdConfiguration *)adConfiguration
                              completionHandler:
                                  (nonnull GADMediationInterstitialLoadCompletionHandler)
                                      completionHandler {
  _adConfiguration = adConfiguration;
  _adLoadCompletionHandler = completionHandler;

  NSString *adUnitId = adConfiguration.credentials.settings[GADMAdapterMintegralAdUnitID];
  NSString *placementId = adConfiguration.credentials.settings[GADMAdapterMintegralPlacementID];
  if (!adUnitId.length || !placementId.length) {
    NSError *error = GADMAdapterMintegralErrorWithCodeAndDescription(
        GADMintegralErrorInvalidServerParameters, @"Ad Unit ID or Placement ID cannot be nil.");
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
    return;
  }

  _interstitialAd = [[MTGNewInterstitialBidAdManager alloc] initWithPlacementId:placementId
                                                                         unitId:adUnitId
                                                                       delegate:self];
  [_interstitialAd setExtraInfo:adConfiguration.watermark forKey:@"admob_watermark"];
  [_interstitialAd loadAdWithBidToken:adConfiguration.bidResponse];
}

- (void)callLoadCompletionHandlerIfNeededWithAd:(nullable id<GADMediationInterstitialAd>)ad
                                          error:(nullable NSError *)error {
  GADMediationInterstitialLoadCompletionHandler completionHandler;
  @synchronized(self) {
    completionHandler = _adLoadCompletionHandler;
    _adLoadCompletionHandler = nil;
  }

  if (completionHandler) {
    _adEventDelegate = completionHandler(ad, error);
  }
}

#pragma mark - MTGNewInterstitialBidAdDelegate
- (void)newInterstitialBidAdResourceLoadSuccess:
    (MTGNewInterstitialBidAdManager *_Nonnull)adManager {
  [self callLoadCompletionHandlerIfNeededWithAd:self error:nil];
}

- (void)newInterstitialBidAdLoadFail:(nonnull NSError *)error
                           adManager:(MTGNewInterstitialBidAdManager *_Nonnull)adManager {
  [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
}

- (void)newInterstitialBidAdShowSuccess:(MTGNewInterstitialBidAdManager *_Nonnull)adManager {
  id<GADMediationInterstitialAdEventDelegate> adEventDelegate = _adEventDelegate;
  if (!adEventDelegate) {
    return;
  }

  [adEventDelegate willPresentFullScreenView];
  [adEventDelegate reportImpression];
}

- (void)newInterstitialBidAdShowFail:(nonnull NSError *)error
                           adManager:(MTGNewInterstitialBidAdManager *_Nonnull)adManager {
  [_adEventDelegate didFailToPresentWithError:error];
}

- (void)newInterstitialBidAdClicked:(MTGNewInterstitialBidAdManager *_Nonnull)adManager {
  [_adEventDelegate reportClick];
}

- (void)newInterstitialBidAdDismissedWithConverted:(BOOL)converted
                                         adManager:
                                             (MTGNewInterstitialBidAdManager *_Nonnull)adManager {
  // Not used.
}

- (void)newInterstitialBidAdDidClosed:(MTGNewInterstitialBidAdManager *_Nonnull)adManager {
  [_adEventDelegate didDismissFullScreenView];
}

#pragma mark - GADMediationInterstitialAd
- (void)presentFromViewController:(nonnull UIViewController *)viewController {
  GADMAdapterMintegralExtras *extras = _adConfiguration.extras;
  _interstitialAd.playVideoMute = extras.muteVideoAudio;
  [_interstitialAd showFromViewController:viewController];
}

@end
