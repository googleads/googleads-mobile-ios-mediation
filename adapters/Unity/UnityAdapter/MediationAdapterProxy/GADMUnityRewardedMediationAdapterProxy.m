// Copyright 2021 Google LLC.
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

#import "GADMUnityRewardedMediationAdapterProxy.h"
#import "GADMAdapterUnityUtils.h"

@interface GADMUnityRewardedMediationAdapterProxy ()
@property(nonatomic, weak) id<GADMediationRewardedAd> ad;
@property(nonatomic, copy) GADMediationRewardedLoadCompletionHandler loadCompletionHandler;
@end

@implementation GADMUnityRewardedMediationAdapterProxy

- (nonnull instancetype)initWithAd:(id<GADMediationRewardedAd>)ad
                 completionHandler:(GADMediationRewardedLoadCompletionHandler)completionHandler {
  self = [super init];
  if (self) {
    _ad = ad;
    _loadCompletionHandler = completionHandler;
  }
  return self;
}

- (void)callLoadCompletionHandlerIfNeededWithAd:(nullable id<GADMediationRewardedAd>)ad
                                          error:(nullable NSError *)error {
  GADMediationRewardedLoadCompletionHandler completionHandler;
  @synchronized(self) {
    completionHandler = _loadCompletionHandler;
    _loadCompletionHandler = nil;
  }

  if (completionHandler) {
    self.eventDelegate = completionHandler(ad, error);
  }
}

#pragma mark UnityAdsLoadDelegate

- (void)unityAdsAdFailedToLoad:(nonnull NSString *)placementId
                     withError:(UnityAdsLoadError)loadError
                   withMessage:(nonnull NSString *)message {
  NSError *error = GADMAdapterUnitySDKErrorWithUnityAdsLoadErrorAndMessage(loadError, message);
  [self callLoadCompletionHandlerIfNeededWithAd:self.ad error:error];
}

- (void)unityAdsAdLoaded:(nonnull NSString *)placementId {
  [self callLoadCompletionHandlerIfNeededWithAd:self.ad error:nil];
}

#pragma mark UnityAdsShowDelegate

- (void)unityAdsShowComplete:(nonnull NSString *)placementId
             withFinishState:(UnityAdsShowCompletionState)state {
  id<GADMediationRewardedAdEventDelegate> eventDelegate =
      (id<GADMediationRewardedAdEventDelegate>)self.eventDelegate;

  [eventDelegate didEndVideo];
  if (state == kUnityShowCompletionStateCompleted) {
    [eventDelegate didRewardUser];
  }

  [super unityAdsShowComplete:placementId withFinishState:state];
}

- (void)unityAdsShowStart:(nonnull NSString *)placementId {
  [super unityAdsShowStart:placementId];
  [(id<GADMediationRewardedAdEventDelegate>)self.eventDelegate didStartVideo];
}

@end
