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

#import "GADPangleInterstitialRenderer.h"
#import <PAGAdSDK/PAGAdSDK.h>
#import "GADMAdapterPangleUtils.h"
#import "GADMediationAdapterPangleConstants.h"
#import "GADPangleNetworkExtras.h"

@interface GADPangleInterstitialRenderer () <PAGLInterstitialAdDelegate>

@end

@implementation GADPangleInterstitialRenderer {
  /// The completion handler to call when the ad loading succeeds or fails.
  GADMediationInterstitialLoadCompletionHandler _loadCompletionHandler;
  /// The Pangle interstitial ad.
  PAGLInterstitialAd *_interstitialAd;
  /// An ad event delegate to invoke when ad rendering events occur.
  __weak id<GADMediationInterstitialAdEventDelegate> _delegate;
}

- (void)renderInterstitialForAdConfiguration:
            (nonnull GADMediationInterstitialAdConfiguration *)adConfiguration
                           completionHandler:(nonnull GADMediationInterstitialLoadCompletionHandler)
                                                 completionHandler {
  _loadCompletionHandler = completionHandler;

  NSString *placementId = adConfiguration.credentials.settings[GADMAdapterPanglePlacementID];
  if (!placementId.length) {
    NSError *error = GADMAdapterPangleErrorWithCodeAndDescription(
        GADPangleErrorInvalidServerParameters,
        [NSString stringWithFormat:@"%@ cannot be nil.", GADMAdapterPanglePlacementID]);
    GADMediationInterstitialLoadCompletionHandler loadCompletionHandler =
        [self takeLoadCompletionHandler];
    if (loadCompletionHandler) {
      loadCompletionHandler(nil, error);
    }
    return;
  }

  PAGInterstitialRequest *request = [PAGInterstitialRequest request];
  request.adString = adConfiguration.bidResponse;
  if (adConfiguration.watermark) {
    request.extraInfo = @{@"admob_watermark":adConfiguration.watermark?:@""};
  }
    
  GADPangleInterstitialRenderer *__weak weakSelf = self;
  [PAGLInterstitialAd
       loadAdWithSlotID:placementId
                request:request
      completionHandler:^(PAGLInterstitialAd *_Nullable interstitialAd, NSError *_Nullable error) {
        GADPangleInterstitialRenderer *strongSelf = weakSelf;
        if (!strongSelf) {
          return;
        }

        GADMediationInterstitialLoadCompletionHandler loadCompletionHandler =
            [strongSelf takeLoadCompletionHandler];
        if (!loadCompletionHandler) {
          return;
        }

        if (error) {
          loadCompletionHandler(nil, error);
          return;
        }

        strongSelf->_interstitialAd = interstitialAd;
        strongSelf->_interstitialAd.delegate = strongSelf;
        strongSelf->_delegate = loadCompletionHandler(strongSelf, nil);
      }];
}

- (nullable GADMediationInterstitialLoadCompletionHandler)takeLoadCompletionHandler {
  @synchronized(self) {
    GADMediationInterstitialLoadCompletionHandler completionHandler = _loadCompletionHandler;
    _loadCompletionHandler = nil;
    return completionHandler;
  }
}

#pragma mark - GADMediationInterstitialAd

- (void)presentFromViewController:(nonnull UIViewController *)viewController {
  [_interstitialAd presentFromRootViewController:viewController];
}

#pragma mark - PAGLInterstitialAdDelegate

- (void)adDidShow:(PAGLInterstitialAd *)ad {
  id<GADMediationInterstitialAdEventDelegate> delegate = _delegate;
  [delegate willPresentFullScreenView];
  [delegate reportImpression];
}

- (void)adDidClick:(PAGLInterstitialAd *)ad {
  id<GADMediationInterstitialAdEventDelegate> delegate = _delegate;
  [delegate reportClick];
}

- (void)adDidDismiss:(PAGLInterstitialAd *)ad {
  id<GADMediationInterstitialAdEventDelegate> delegate = _delegate;
  [delegate didDismissFullScreenView];
}

- (void)adDidShowFail:(id<PAGAdProtocol>)ad error:(NSError *)error {
  id<GADMediationInterstitialAdEventDelegate> delegate = _delegate;
  [delegate didFailToPresentWithError:error];
}

@end
