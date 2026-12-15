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

#import "GADFBInterstitialRenderer.h"

#import <AdSupport/AdSupport.h>
#import <FBAudienceNetwork/FBAudienceNetwork.h>

#import "GADFBUtils.h"
#import "GADMAdapterFacebookConstants.h"
#import "GADMediationAdapterFacebook.h"

@interface GADFBInterstitialRenderer () <GADMediationInterstitialAd, FBInterstitialAdDelegate>
@end

@implementation GADFBInterstitialRenderer {
  /// The completion handler to call when the ad loading succeeds or fails.
  GADMediationInterstitialLoadCompletionHandler _adLoadCompletionHandler;

  /// The Meta Audience Network interstitial ad.
  FBInterstitialAd *_interstitialAd;

  /// An ad event delegate to invoke when ad rendering events occur.
  __weak id<GADMediationInterstitialAdEventDelegate> _adEventDelegate;

  /// Indicates whether presentFromViewController: was called on this renderer.
  BOOL _presentCalled;
}

- (void)renderInterstitialForAdConfiguration:
            (nonnull GADMediationInterstitialAdConfiguration *)adConfiguration
                           completionHandler:(nonnull GADMediationInterstitialLoadCompletionHandler)
                                                 completionHandler {
  // Store the completion handler for later use.
  _adLoadCompletionHandler = completionHandler;

  // -[FBInterstitialAd initWithPlacementID:adSize:rootViewController:] throws an
  // NSInvalidArgumentException if the placement ID is nil.
  NSString *placementID = adConfiguration.credentials.settings[GADMAdapterFacebookBiddingPubID];
  if (!placementID) {
    NSError *error =
        GADFBErrorWithCodeAndDescription(GADFBErrorInvalidRequest, @"Placement ID cannot be nil.");
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
    return;
  }

  // Create the interstitial.
  _interstitialAd = [[FBInterstitialAd alloc] initWithPlacementID:placementID];
  _interstitialAd.delegate = self;

  // Adds a watermark to the ad.
  FBAdExtraHint *watermarkHint = [[FBAdExtraHint alloc] init];
  watermarkHint.mediationData = [adConfiguration.watermark base64EncodedStringWithOptions:0];
  _interstitialAd.extraHint = watermarkHint;

  // Load ad.
  [_interstitialAd loadAdWithBidPayload:adConfiguration.bidResponse];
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

#pragma mark FBInterstitialAdDelegate

- (void)interstitialAdDidLoad:(FBInterstitialAd *)interstitialAd {
  [self callLoadCompletionHandlerIfNeededWithAd:self error:nil];
}

- (void)interstitialAd:(FBInterstitialAd *)interstitialAd didFailWithError:(NSError *)error {
  if (_presentCalled) {
    NSLog(@"Received a Meta Audience Network SDK error during presentation: %@",
          error.localizedDescription);
    [_adEventDelegate didFailToPresentWithError:error];
    return;
  }
  [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
}

- (void)interstitialAdWillLogImpression:(FBInterstitialAd *)interstitialAd {
  [_adEventDelegate reportImpression];
}

- (void)interstitialAdDidClick:(FBInterstitialAd *)interstitialAd {
  [_adEventDelegate reportClick];
}

- (void)interstitialAdWillClose:(FBInterstitialAd *)interstitialAd {
  // Google Mobile Ads SDK doesn't have a matching event.
}

- (void)interstitialAdDidClose:(FBInterstitialAd *)interstitialAd {
  id<GADMediationInterstitialAdEventDelegate> strongDelegate = _adEventDelegate;
  if (strongDelegate) {
    [strongDelegate didDismissFullScreenView];
  }
}

#pragma mark GADMediationInterstitialAd

- (void)presentFromViewController:(nonnull UIViewController *)viewController {
  // The Meta Audience Network SDK doesn't have a callback for an interstitial presenting a full
  // screen view. Invoke this callback on the Google Mobile Ads SDK within this method instead.
  id<GADMediationInterstitialAdEventDelegate> strongDelegate = _adEventDelegate;
  _presentCalled = YES;

  if (![_interstitialAd showAdFromRootViewController:viewController]) {
    NSString *description = [NSString
        stringWithFormat:@"%@ failed to present.", NSStringFromClass([FBInterstitialAd class])];
    NSError *error = GADFBErrorWithCodeAndDescription(GADFBErrorAdNotValid, description);
    [strongDelegate didFailToPresentWithError:error];
    return;
  }

  [strongDelegate willPresentFullScreenView];
}

@end
