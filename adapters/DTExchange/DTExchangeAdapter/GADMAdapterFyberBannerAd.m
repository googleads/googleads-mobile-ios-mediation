// Copyright 2020 Google LLC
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

#import "GADMAdapterFyberBannerAd.h"

#import <IASDKCore/IASDKCore.h>

#import "GADMAdapterFyberConstants.h"
#import "GADMAdapterFyberUtils.h"

@interface GADMAdapterFyberBannerAd () <GADMediationBannerAd, IAUnitDelegate>
@end

@implementation GADMAdapterFyberBannerAd {
  /// Ad configuration for the ad to be loaded.
  GADMediationBannerAdConfiguration *_adConfiguration;

  /// The completion handler to call when an ad loads successfully or fails.
  GADMediationBannerLoadCompletionHandler _loadCompletionHandler;

  /// The ad event delegate to forward ad rendering events to the Google Mobile Ads SDK.
  __weak id<GADMediationBannerAdEventDelegate> _delegate;

  /// DT Exchange Ad Spot to be loaded.
  IAAdSpot *_adSpot;

  /// DT Exchange MRAID controller to support HTML ads.
  IAMRAIDContentController *_MRAIDContentController;

  /// DT Exchange view controller to catch banner related ad events.
  IAViewUnitController *_viewUnitController;
}

- (instancetype)initWithAdConfiguration:
    (nonnull GADMediationBannerAdConfiguration *)adConfiguration {
  self = [super init];
  if (self) {
    _adConfiguration = adConfiguration;
  }
  return self;
}

- (void)loadBannerAdWithCompletionHandler:
    (nonnull GADMediationBannerLoadCompletionHandler)completionHandler {
  _loadCompletionHandler = completionHandler;

  GADMAdapterFyberBannerAd *__weak weakSelf = self;
  GADMAdapterFyberInitializeWithAppId(
      _adConfiguration.credentials.settings[GADMAdapterFyberApplicationID],
      ^(BOOL success, NSError *_Nullable error) {
        GADMAdapterFyberBannerAd *strongSelf = weakSelf;
        if (!strongSelf) {
          return;
        }

        if (success) {
          // DTExchange requires to set COPPA after every successful initialization.
          GADMAdapterFyberSetCOPPA();
        }

        if (error) {
          GADMAdapterFyberLog("Failed to initialize DT Exchange SDK: %@",
                              error.localizedDescription);
          [strongSelf callLoadCompletionHandlerIfNeededWithError:error];
          return;
        }

        [self loadBannerAd];
      });
}

- (void)loadBannerAd {
  _MRAIDContentController =
      [IAMRAIDContentController build:^(id<IAMRAIDContentControllerBuilder> _Nonnull builder){
      }];

  GADMAdapterFyberBannerAd *__weak weakSelf = self;
  _viewUnitController =
      [IAViewUnitController build:^(id<IAViewUnitControllerBuilder> _Nonnull builder) {
        GADMAdapterFyberBannerAd *strongSelf = weakSelf;
        if (!strongSelf) {
          return;
        }

        builder.unitDelegate = strongSelf;
        [builder addSupportedContentController:strongSelf->_MRAIDContentController];
      }];

  NSString *bidResponse = _adConfiguration.bidResponse;
  IAAdRequest *request;
  if (!bidResponse) {
    // Waterfall flow
    NSString *spotID = _adConfiguration.credentials.settings[GADMAdapterFyberSpotID];
    if (!spotID.length) {
      NSError *error = GADMAdapterFyberErrorWithCodeAndDescription(
          GADMAdapterFyberErrorInvalidServerParameters, @"Missing or Invalid Spot ID.");
      GADMAdapterFyberLog(@"%@", error.localizedDescription);
      [self callLoadCompletionHandlerIfNeededWithError:error];
      return;
    }

    request = GADMAdapterFyberBuildRequestWithSpotIDAndAdConfiguration(spotID, _adConfiguration);
  } else {
    // Bidding flow
    request = GADMAdapterFyberBuildRequestWithAdConfiguration(_adConfiguration);
  }

  IASDKCore.sharedInstance.mediationType = [[IAMediationAdMob alloc] init];
  _adSpot = [IAAdSpot build:^(id<IAAdSpotBuilder> _Nonnull builder) {
    builder.adRequest = request;

    GADMAdapterFyberBannerAd *strongSelf = weakSelf;
    if (!strongSelf) {
      return;
    }

    [builder addSupportedUnitController:strongSelf->_viewUnitController];
  }];

  IAAdSpotAdResponseBlock completionCallback = ^(
      IAAdSpot *_Nullable adSpot, IAAdModel *_Nullable adModel, NSError *_Nullable error) {
    // Set constraints for rotations or banner expand support.
    dispatch_async(dispatch_get_main_queue(), ^{
      GADMAdapterFyberBannerAd *strongSelf = weakSelf;
      if (!strongSelf) {
        return;
      }

      if (error) {
        GADMAdapterFyberLog(@"Failed to load banner ad: %@", error.localizedDescription);
        [strongSelf callLoadCompletionHandlerIfNeededWithError:error];
        return;
      }

      // For waterfall, verify the loaded ad size with the requested ad size.
      if (!bidResponse) {
        GADAdSize loadedAdSize = GADAdSizeFromCGSize(
            CGSizeMake(strongSelf->_viewUnitController.adView.frame.size.width,
                       strongSelf->_viewUnitController.adView.frame.size.height));
        NSArray<NSValue *> *potentials = @[ NSValueFromGADAdSize(loadedAdSize) ];
        GADAdSize closestSize =
            GADClosestValidSizeForAdSizes(strongSelf->_adConfiguration.adSize, potentials);
        if (!IsGADAdSizeValid(closestSize)) {
          NSString *errorMessage =
              [NSString stringWithFormat:@"The loaded ad size did not match the requested ad size. "
                                         @"Requested ad size: %@. Loaded size: %@.",
                                         NSStringFromGADAdSize(strongSelf->_adConfiguration.adSize),
                                         NSStringFromGADAdSize(loadedAdSize)];
          NSError *error = GADMAdapterFyberErrorWithCodeAndDescription(
              GADMAdapterFyberErrorBannerSizeMismatch, errorMessage);
          GADMAdapterFyberLog(@"%@", error.localizedDescription);
          [strongSelf callLoadCompletionHandlerIfNeededWithError:error];
          return;
        }
      }

      GADMediationBannerLoadCompletionHandler completionHandler =
          [strongSelf takeLoadCompletionHandler];
      if (!completionHandler) {
        return;
      }

      strongSelf->_delegate = completionHandler(strongSelf, nil);
      UIView *view = strongSelf->_viewUnitController.adView;
      if (view.superview) {
        view.translatesAutoresizingMaskIntoConstraints = NO;

        [view.superview
            addConstraint:[NSLayoutConstraint constraintWithItem:view
                                                       attribute:NSLayoutAttributeCenterX
                                                       relatedBy:NSLayoutRelationEqual
                                                          toItem:view.superview
                                                       attribute:NSLayoutAttributeCenterX
                                                      multiplier:1
                                                        constant:0]];

        [view.superview
            addConstraint:[NSLayoutConstraint constraintWithItem:view
                                                       attribute:NSLayoutAttributeCenterY
                                                       relatedBy:NSLayoutRelationEqual
                                                          toItem:view.superview
                                                       attribute:NSLayoutAttributeCenterY
                                                      multiplier:1
                                                        constant:0]];

        [view.superview addConstraint:[NSLayoutConstraint constraintWithItem:view
                                                                   attribute:NSLayoutAttributeWidth
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:view
                                                                   attribute:NSLayoutAttributeWidth
                                                                  multiplier:1
                                                                    constant:0]];

        [view.superview addConstraint:[NSLayoutConstraint constraintWithItem:view
                                                                   attribute:NSLayoutAttributeHeight
                                                                   relatedBy:NSLayoutRelationEqual
                                                                      toItem:view
                                                                   attribute:NSLayoutAttributeHeight
                                                                  multiplier:1
                                                                    constant:0]];
      }
    });
  };

  if (bidResponse) {
    [_adSpot loadAdWithMarkup:bidResponse
                watermarkData:_adConfiguration.watermark
               withCompletion:completionCallback];
  } else {
    [_adSpot fetchAdWithCompletion:completionCallback];
  }
}

- (nullable GADMediationBannerLoadCompletionHandler)takeLoadCompletionHandler {
  @synchronized(self) {
    GADMediationBannerLoadCompletionHandler completionHandler = _loadCompletionHandler;
    _loadCompletionHandler = nil;
    return completionHandler;
  }
}

- (void)callLoadCompletionHandlerIfNeededWithError:(nullable NSError *)error {
  GADMediationBannerLoadCompletionHandler completionHandler = [self takeLoadCompletionHandler];
  if (completionHandler) {
    completionHandler(nil, error);
  }
}

#pragma mark - GADMediationBannerAd

- (UIView *)view {
  return _viewUnitController.adView;
}

#pragma mark - IAUnitDelegate

- (nonnull UIViewController *)IAParentViewControllerForUnitController:
    (nullable IAUnitController *)unitController {
  return _adConfiguration.topViewController;
}

- (void)IAAdDidReceiveClick:(nullable IAUnitController *)unitController {
  [_delegate reportClick];
}

- (void)IAAdWillLogImpression:(nullable IAUnitController *)unitController {
  [_delegate reportImpression];
}

- (void)IAUnitControllerWillPresentFullscreen:(nullable IAUnitController *)unitController {
  [_delegate willPresentFullScreenView];
}

- (void)IAUnitControllerWillDismissFullscreen:(nullable IAUnitController *)unitController {
  // Google Mobile Ads SDK doesn't have a matching event.
}

- (void)IAUnitControllerDidDismissFullscreen:(nullable IAUnitController *)unitController {
  [_delegate didDismissFullScreenView];
}

- (void)IAUnitControllerWillOpenExternalApp:(nullable IAUnitController *)unitController {
  // Google Mobile Ads SDK doesn't have a matching event.
}

@end
