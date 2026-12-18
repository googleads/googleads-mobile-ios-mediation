// Copyright 2019 Google LLC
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

#import "GADMAdapterVungleRewardBasedVideoAd.h"
#import "GADMAdapterVungleConstants.h"
#import "GADMAdapterVungleRouter.h"
#import "GADMAdapterVungleUtils.h"

@interface GADMAdapterVungleRewardBasedVideoAd () <GADMAdapterVungleDelegate,
                                                   VungleRewardedDelegate>
@end

@implementation GADMAdapterVungleRewardBasedVideoAd {
  /// Ad configuration for the ad to be loaded.
  GADMediationRewardedAdConfiguration *_adConfiguration;

  /// The completion handler to call when an ad loads successfully or fails.
  GADMediationRewardedLoadCompletionHandler _adLoadCompletionHandler;

  /// The ad event delegate to forward ad rendering events to the Google Mobile Ads SDK.
  __weak id<GADMediationRewardedAdEventDelegate> _delegate;

  /// Liftoff Monitize rewarded ad instance.
  VungleRewarded *_rewardedAd;
}

@synthesize desiredPlacement;

/// TODO(Google): Remove this class once Google's server points to GADMediationAdapterVungle
/// directly to ask for a rewarded ad.
+ (nonnull Class<GADMediationAdapter>)mainAdapterClass {
  return [GADMediationAdapterVungle class];
}

- (nonnull instancetype)
    initWithAdConfiguration:(nonnull GADMediationRewardedAdConfiguration *)adConfiguration
          completionHandler:(nonnull GADMediationRewardedLoadCompletionHandler)handler {
  self = [super init];
  if (self) {
    _adConfiguration = adConfiguration;
    _adLoadCompletionHandler = handler;
  }
  return self;
}

- (void)dealloc {
  _adLoadCompletionHandler = nil;
  _adConfiguration = nil;
  _delegate = nil;
  _rewardedAd = nil;
}

- (void)requestRewardedAd {
  self.desiredPlacement =
      [GADMAdapterVungleUtils findPlacement:_adConfiguration.credentials.settings];
  if (![VungleAds isInitialized]) {
    NSString *appID = [GADMAdapterVungleUtils findAppID:_adConfiguration.credentials.settings];
    [GADMAdapterVungleRouter.sharedInstance initWithAppId:appID delegate:self];
    return;
  }

  [self loadRewardedAd];
}

- (void)loadRewardedAd {
  _rewardedAd = [[VungleRewarded alloc] initWithPlacementId:self.desiredPlacement];
  _rewardedAd.delegate = self;
  _rewardedAd.mediationPartnerName = GADMAdapterVungleMediationPartnerName;
  _rewardedAd.adapterAdFormat = NSStringFromClass(self.class);
  if ([_adConfiguration extras] &&
      [[_adConfiguration extras] isKindOfClass:[VungleAdNetworkExtras class]]) {
    VungleAdNetworkExtras *extras = (VungleAdNetworkExtras *)[_adConfiguration extras];
    if (extras && extras.userId) {
      [_rewardedAd setUserIdWithUserId:extras.userId];
    }
  }
  [_rewardedAd load:nil];
}

- (void)presentFromViewController:(nonnull UIViewController *)viewController {
  [_rewardedAd presentWith:viewController];
}

- (void)callLoadCompletionHandlerIfNeededWithAd:(nullable id<GADMediationRewardedAd>)ad
                                          error:(nullable NSError *)error {
  GADMediationRewardedLoadCompletionHandler completionHandler;
  @synchronized(self) {
    completionHandler = _adLoadCompletionHandler;
    _adLoadCompletionHandler = nil;
  }

  if (completionHandler) {
    _delegate = completionHandler(ad, error);
  }
}

#pragma mark - VungleRewardedDelegate

- (void)rewardedAdDidLoad:(nonnull VungleRewarded *)rewarded {
  [self callLoadCompletionHandlerIfNeededWithAd:self error:nil];
}

- (void)rewardedAdDidFailToLoad:(nonnull VungleRewarded *)rewarded
                      withError:(nonnull NSError *)error {
  [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
}

- (void)rewardedAdWillPresent:(nonnull VungleRewarded *)rewarded {
  [_delegate willPresentFullScreenView];
}

- (void)rewardedAdDidPresent:(nonnull VungleRewarded *)rewarded {
  [_delegate didStartVideo];
}

- (void)rewardedAdDidFailToPresent:(nonnull VungleRewarded *)rewarded
                         withError:(nonnull NSError *)error {
  [_delegate didFailToPresentWithError:error];
}

- (void)rewardedAdWillClose:(nonnull VungleRewarded *)rewarded {
  // Google Mobile Ads SDK doesn't have a matching event.
}

- (void)rewardedAdDidClose:(nonnull VungleRewarded *)rewarded {
  id<GADMediationRewardedAdEventDelegate> delegate = _delegate;
  if (!delegate) {
    return;
  }
  [delegate didEndVideo];
  [delegate didDismissFullScreenView];
}

- (void)rewardedAdDidTrackImpression:(nonnull VungleRewarded *)rewarded {
  [_delegate reportImpression];
}

- (void)rewardedAdDidClick:(nonnull VungleRewarded *)rewarded {
  [_delegate reportClick];
}

- (void)rewardedAdWillLeaveApplication:(nonnull VungleRewarded *)rewarded {
  // Google Mobile Ads SDK doesn't have a matching event.
}

- (void)rewardedAdDidRewardUser:(nonnull VungleRewarded *)rewarded {
  [_delegate didRewardUser];
}

#pragma mark - GADMAdapterVungleDelegate

- (void)initialized:(BOOL)isSuccess error:(nullable NSError *)error {
  if (!isSuccess) {
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
    return;
  }
  [self loadRewardedAd];
}

@end
