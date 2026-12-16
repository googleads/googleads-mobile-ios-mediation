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

#import "GADMAdapterMintegralRTBRewardedAdLoader.h"
#import "GADMAdapterMintegralExtras.h"
#import "GADMAdapterMintegralUtils.h"
#import "GADMediationAdapterMintegralConstants.h"

#import <MTGSDK/MTGSDK.h>
#import <MTGSDKReward/MTGBidRewardAdManager.h>
#import <MTGSDKReward/MTGRewardAd.h>

@interface GADMAdapterMintegralRTBRewardedAdLoader () <MTGRewardAdLoadDelegate,
                                                       MTGRewardAdShowDelegate>

@end

@implementation GADMAdapterMintegralRTBRewardedAdLoader {
  /// The completion handler to call when the ad loading succeeds or fails.
  GADMediationRewardedLoadCompletionHandler _adLoadCompletionHandler;

  /// Ad configuration for the ad to be loaded.
  GADMediationRewardedAdConfiguration *_adConfiguration;

  /// The Mintegral rewarded ad.
  MTGBidRewardAdManager *_rewardedAd;

  /// The ad event delegate to forward ad rendering events to the Google Mobile Ads SDK.
  __weak id<GADMediationRewardedAdEventDelegate> _adEventDelegate;

  /// The Mintegral rewarded ad Unit ID.
  NSString *_adUnitId;

  /// The Mintegral rewarded ad Placement ID.
  NSString *_placementId;
}

- (void)loadRTBRewardedAdForAdConfiguration:
            (nonnull GADMediationRewardedAdConfiguration *)adConfiguration
                          completionHandler:
                              (nonnull GADMediationRewardedLoadCompletionHandler)completionHandler {
  _adConfiguration = adConfiguration;
  _adLoadCompletionHandler = completionHandler;

  _adUnitId = adConfiguration.credentials.settings[GADMAdapterMintegralAdUnitID];
  _placementId = adConfiguration.credentials.settings[GADMAdapterMintegralPlacementID];
  if (!_adUnitId.length || !_placementId.length) {
    NSError *error = GADMAdapterMintegralErrorWithCodeAndDescription(
        GADMintegralErrorInvalidServerParameters, @"Ad Unit ID or Placement ID cannot be nil.");
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
    return;
  }

  _rewardedAd = [MTGBidRewardAdManager sharedInstance];
  [_rewardedAd setExtraInfo:adConfiguration.watermark forKey:@"admob_watermark" unitId:_adUnitId];
  [_rewardedAd loadVideoWithBidToken:_adConfiguration.bidResponse
                         placementId:_placementId
                              unitId:_adUnitId
                            delegate:self];
}

- (void)callLoadCompletionHandlerIfNeededWithAd:(nullable id<GADMediationRewardedAd>)ad
                                          error:(nullable NSError *)error {
  GADMediationRewardedLoadCompletionHandler completionHandler;
  @synchronized(self) {
    completionHandler = _adLoadCompletionHandler;
    _adLoadCompletionHandler = nil;
  }

  if (completionHandler) {
    _adEventDelegate = completionHandler(ad, error);
  }
}

#pragma mark - MTGRewardAdLoadDelegate
- (void)onVideoAdLoadSuccess:(nullable NSString *)placementId unitId:(nullable NSString *)unitId {
  [self callLoadCompletionHandlerIfNeededWithAd:self error:nil];
}

- (void)onVideoAdLoadFailed:(nullable NSString *)placementId
                     unitId:(nullable NSString *)unitId
                      error:(nonnull NSError *)error {
  [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
}

#pragma mark - MTGRewardAdShowDelegate
- (void)onVideoAdShowSuccess:(nullable NSString *)placementId unitId:(nullable NSString *)unitId {
  id<GADMediationRewardedAdEventDelegate> adEventDelegate = _adEventDelegate;
  if (!adEventDelegate) {
    return;
  }

  [adEventDelegate willPresentFullScreenView];
  [adEventDelegate reportImpression];
  [adEventDelegate didStartVideo];
}

- (void)onVideoAdShowFailed:(nullable NSString *)placementId
                     unitId:(nullable NSString *)unitId
                  withError:(nonnull NSError *)error {
  [_adEventDelegate didFailToPresentWithError:error];
}

- (void)onVideoPlayCompleted:(nullable NSString *)placementId unitId:(nullable NSString *)unitId {
  [_adEventDelegate didEndVideo];
}

- (void)onVideoAdClicked:(nullable NSString *)placementId unitId:(nullable NSString *)unitId {
  [_adEventDelegate reportClick];
}

- (void)onVideoAdDismissed:(nullable NSString *)placementId
                    unitId:(nullable NSString *)unitId
             withConverted:(BOOL)converted
            withRewardInfo:(nullable MTGRewardAdInfo *)rewardInfo {
  id<GADMediationRewardedAdEventDelegate> adEventDelegate = _adEventDelegate;
  if (!adEventDelegate) {
    return;
  }

  if (converted) {
    [adEventDelegate didRewardUser];
  }
}

- (void)onVideoAdDidClosed:(nullable NSString *)placementId unitId:(nullable NSString *)unitId {
  [_adEventDelegate didDismissFullScreenView];
}

#pragma mark - GADMediationRewardedAd
- (void)presentFromViewController:(nonnull UIViewController *)viewController {
  if (!_adUnitId.length || !_placementId.length) {
    NSError *error = GADMAdapterMintegralErrorWithCodeAndDescription(
        GADMintegralErrorInvalidServerParameters, @"Ad Unit ID or Placement ID cannot be nil.");
    [_adEventDelegate didFailToPresentWithError:error];
    return;
  }
    GADMAdapterMintegralExtras *extras = _adConfiguration.extras;
    _rewardedAd = MTGBidRewardAdManager.sharedInstance;
    _rewardedAd.playVideoMute = extras.muteVideoAudio;
    [_rewardedAd showVideoWithPlacementId:_placementId
                                   unitId:_adUnitId
                             withRewardId:nil
                                   userId:nil
                                 delegate:self
                           viewController:viewController];
}

@end
