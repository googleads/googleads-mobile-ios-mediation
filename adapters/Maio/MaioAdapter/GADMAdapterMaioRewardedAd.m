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

#import "GADMAdapterMaioRewardedAd.h"
#import <Maio/Maio-Swift.h>
#import "GADMAdapterMaioUtils.h"
#import "GADMMaioConstants.h"

@interface GADMAdapterMaioRewardedAd () <MaioRewardedLoadCallback, MaioRewardedShowCallback>

@property(nonatomic, copy) GADMediationRewardedLoadCompletionHandler completionHandler;
@property(nonatomic, weak) id<GADMediationRewardedAdEventDelegate> adEventDelegate;
@property(nonatomic, copy) NSString *zoneId;

@property(nonatomic) MaioRewarded *rewarded;

@end

@implementation GADMAdapterMaioRewardedAd

- (void)loadRewardedAdForAdConfiguration:(GADMediationRewardedAdConfiguration *)adConfiguration
                       completionHandler:
                           (GADMediationRewardedLoadCompletionHandler)completionHandler {
  self.completionHandler = completionHandler;

  _zoneId = adConfiguration.credentials.settings[GADMMaioAdapterZoneIdKey];

  MaioRequest *request = [[MaioRequest alloc] initWithZoneId:self.zoneId
                                                    testMode:adConfiguration.isTestRequest];
  self.rewarded = [MaioRewarded loadAdWithRequest:request callback:self];
}

- (void)presentFromViewController:(nonnull UIViewController *)viewController {
  [self.rewarded showWithViewContext:viewController callback:self];
}

- (void)callLoadCompletionHandlerIfNeededWithAd:(nullable id<GADMediationRewardedAd>)ad
                                          error:(nullable NSError *)error {
  GADMediationRewardedLoadCompletionHandler completionHandler;
  @synchronized(self) {
    completionHandler = self.completionHandler;
    self.completionHandler = nil;
  }

  if (completionHandler) {
    self.adEventDelegate = completionHandler(ad, error);
  }
}

#pragma mark - MaioRewardedLoadCallback, MaioRewardedShowCallback

- (void)didLoad:(MaioRewarded *)ad {
  [self callLoadCompletionHandlerIfNeededWithAd:self error:nil];
}

- (void)didFail:(MaioRewarded *)ad errorCode:(NSInteger)errorCode {
  NSString *description = @"maio SDK returned an error.";
  NSDictionary *userInfo =
      @{NSLocalizedDescriptionKey : description, NSLocalizedFailureReasonErrorKey : description};
  NSError *error = [NSError errorWithDomain:GADMMaioSDKErrorDomain
                                       code:errorCode
                                   userInfo:userInfo];

  if (10000 <= errorCode && errorCode < 20000) {
    // Fail to load.
    NSLog(@"maio rewarded ad failed to load with error code: %@", error);
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
  } else if (20000 <= errorCode && errorCode < 30000) {
    // Fail to show.
    NSLog(@"maio rewarded ad failed to show with error code: %@", error);
    [self.adEventDelegate didFailToPresentWithError:error];
  } else {
    // Unknown error code

    NSLog(@"maio rewarded ad received an error with error code: %@", error);
    // Notify an error when loading.
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
  }
}

- (void)didOpen:(MaioRewarded *)ad {
  id<GADMediationRewardedAdEventDelegate> adEventDelegate = self.adEventDelegate;
  [adEventDelegate willPresentFullScreenView];
  [adEventDelegate reportImpression];
  [adEventDelegate didStartVideo];
}

- (void)didClose:(MaioRewarded *)ad {
  id<GADMediationRewardedAdEventDelegate> adEventDelegate = self.adEventDelegate;
  [adEventDelegate didEndVideo];
  [adEventDelegate didDismissFullScreenView];
}

- (void)didReward:(MaioRewarded *)ad reward:(RewardData *)reward {
  [self.adEventDelegate didRewardUser];
}

@end
