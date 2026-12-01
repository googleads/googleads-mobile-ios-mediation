// Copyright 2025 Google LLC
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

#import "GADMAdapterFyberNativeAd.h"

#import <IASDKCore/IASDKCore.h>

#import "GADMAdapterFyberConstants.h"
#import "GADMAdapterFyberUtils.h"

@interface GADMAdapterFyberNativeAd () <IANativeAdDelegate>
@end

@implementation GADMAdapterFyberNativeAd {
  /// Ad configuration for the ad to be loaded.
  GADMediationNativeAdConfiguration *_adConfiguration;

  /// The completion handler to call when an ad loads successfully or fails.
  GADMediationNativeLoadCompletionHandler _loadCompletionHandler;

  /// The ad event delegate to forward ad rendering events to the Google Mobile Ads SDK.
  __weak id<GADMediationNativeAdEventDelegate> _delegate;

  /// DT Exchange Native Ad Spot to be loaded.
  IANativeAdSpot *_nativeAdSpot;
  IANativeAdAssets *_nativeAdAssets;
}

- (instancetype)initWithAdConfiguration:
    (nonnull GADMediationNativeAdConfiguration *)adConfiguration {
  self = [super init];
  if (self) {
    _adConfiguration = adConfiguration;
  }
  return self;
}

- (void)loadNativeAdWithCompletionHandler:
    (nonnull GADMediationNativeLoadCompletionHandler)completionHandler {
  _loadCompletionHandler = completionHandler;

  GADMAdapterFyberNativeAd *__weak weakSelf = self;
  GADMAdapterFyberInitializeWithAppId(
      _adConfiguration.credentials.settings[GADMAdapterFyberApplicationID],
      ^(BOOL success, NSError *_Nullable error) {
        GADMAdapterFyberNativeAd *strongSelf = weakSelf;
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

        [self loadNativeAd];
      });
}

- (void)loadNativeAd {
  GADMAdapterFyberNativeAd *__weak weakSelf = self;

  NSString *bidResponse = _adConfiguration.bidResponse;
  IAAdRequest *request;
  // Bidding flow only for native ads
  request = GADMAdapterFyberBuildRequestWithAdConfiguration(_adConfiguration);
  NSString *spotID = _adConfiguration.credentials.settings[GADMAdapterFyberSpotID];

  IASDKCore.sharedInstance.mediationType = [[IAMediationAdMob alloc] init];

  // The corner the publisher set for AdChoices in GADNativeAdViewAdOptions; top-right when unset.
  IANativeAdPrivacyIconPosition privacyIconPosition =
      GADMAdapterFyberPrivacyIconPositionFromOptions(_adConfiguration.options);

  _nativeAdSpot = [IANativeAdSpot build:^(id<IANativeAdSpotBuilder> _Nonnull builder) {
    builder.adRequest = request;
    builder.delegate = self;
    builder.privacyIconPosition = privacyIconPosition;
    if (spotID.length) {
      // example of `userInfo` usage in order to map among spot and callback
      // in case there are multimple spots:
      builder.userInfo = @{@"DTSpotID" : spotID};
    }
  }];

  [_nativeAdSpot loadAdWithMarkup:bidResponse
                withWatermarkData:_adConfiguration.watermark
                   withCompletion:^(IANativeAdAssets *nativeAdAssets, NSError *error) {
                     GADMAdapterFyberNativeAd *strongSelf = weakSelf;
                     if (!strongSelf) {
                       return;
                     }

                     if (!error) {
                       GADMediationNativeLoadCompletionHandler completionHandler =
                           [strongSelf takeLoadCompletionHandler];
                       if (!completionHandler) {
                         return;
                       }
                       strongSelf->_nativeAdAssets = nativeAdAssets;
                       strongSelf->_delegate = completionHandler(strongSelf, nil);
                     } else {
                       if (error) {
                         GADMAdapterFyberLog("Failed to initialize DT Exchange SDK: %@",
                                             error.localizedDescription);
                         [strongSelf callLoadCompletionHandlerIfNeededWithError:error];
                         return;
                       }
                     }
                   }];
}

- (nullable GADMediationNativeLoadCompletionHandler)takeLoadCompletionHandler {
  @synchronized(self) {
    GADMediationNativeLoadCompletionHandler completionHandler = _loadCompletionHandler;
    _loadCompletionHandler = nil;
    return completionHandler;
  }
}

- (void)callLoadCompletionHandlerIfNeededWithError:(nullable NSError *)error {
  GADMediationNativeLoadCompletionHandler completionHandler = [self takeLoadCompletionHandler];
  if (completionHandler) {
    completionHandler(nil, error);
  }
}

#pragma mark - GADMediationNativeAd

- (BOOL)handlesUserClicks {
  return YES;
}

- (BOOL)handlesUserImpressions {
  return YES;
}

#pragma mark - GADMediatedUnifiedNativeAd

- (NSString *)headline {
  return _nativeAdAssets.adTitle;
}

// assuming this method is solely for Native Image Ad
- (NSArray<GADNativeAdImage *> *)images {
  UIView *mediaView = _nativeAdAssets.mediaView;

  if ([mediaView isKindOfClass:[UIImageView class]]) {
    UIImageView *imageView = (UIImageView *)mediaView;

    if (imageView.image) {
      GADNativeAdImage *mappedImage = [GADNativeAdImage.alloc initWithImage:imageView.image];
      return @[ mappedImage ];
    }
  }
  return @[];
}

- (NSString *)body {
  return _nativeAdAssets.adDescription;
}

- (GADNativeAdImage *)icon {
  UIImageView *iconImageView = (UIImageView *)_nativeAdAssets.appIcon;
  if (iconImageView.image) {
    return [GADNativeAdImage.alloc initWithImage:iconImageView.image];
  }

  return nil;
}

- (NSString *)callToAction {
  return _nativeAdAssets.callToActionText;
}

- (NSDecimalNumber *)starRating {
  return _nativeAdAssets.rating
             ? [NSDecimalNumber decimalNumberWithDecimal:_nativeAdAssets.rating.decimalValue]
             : nil;
}

// in DTExchange SDK the mediaView contains image or video, according to Ad type: Native Image Ad or
// Native Video Ad
- (UIView *)mediaView {
  return _nativeAdAssets.mediaView;
}

- (BOOL)hasVideoContent {
  // we have found, that in order for the method: `- (UIView *)mediaView` to always be called
  // and hence return the `mediaView`, which DTExchange SDK requires for both Image and Video types,
  // this method should always return `YES`:
  return YES;

  // theoretically correct solution, but not working in practice,
  // since DTExchange SDK Native Image Ad doesn't recognize visibility:
  // return ![_nativeAdAssets.mediaView isKindOfClass:[UIImageView class]];
}

- (CGFloat)mediaContentAspectRatio {
  return _nativeAdAssets.mediaAspectRatio.floatValue;
}

// is not supported by DTExchange SDK
- (NSString *)store {
  return nil;
}

// is not supported by DTExchange SDK
- (NSString *)price {
  return nil;
}

// is not supported by DTExchange SDK
- (NSString *)advertiser {
  return nil;
}

// is not supported by DTExchange SDK
- (NSDictionary<NSString *, id> *)extraAssets {
  return nil;
}

// is not supported by DTExchange SDK
- (UIView *)adChoicesView {
  return nil;
}

- (void)didRenderInView:(UIView *)view
       clickableAssetViews:(NSDictionary<GADNativeAssetIdentifier, UIView *> *)clickableAssetViews
    nonclickableAssetViews:
        (NSDictionary<GADNativeAssetIdentifier, UIView *> *)nonclickableAssetViews
            viewController:(UIViewController *)viewController {
  // 'nonclickableAssetViews' are not relevant for DTExchange SDK

  // Id's according to DTExchange SDK
  static const NSInteger kViewTagMediaView = 2;
  static const NSInteger kViewTagIcon = 4;

  __block UIView *mediaView = nil;
  __block UIView *iconView = nil;
  NSMutableArray<UIView *> *otherClickableViews = NSMutableArray.array;

  [clickableAssetViews enumerateKeysAndObjectsUsingBlock:^(GADNativeAssetIdentifier assetIdentifier,
                                                           UIView *assetView, BOOL *stop) {
    switch (assetView.tag) {
      case kViewTagMediaView:
        mediaView = assetView;
        break;
      case kViewTagIcon:
        iconView = assetView;
        break;
      default:
        GADMAdapterFyberMutableArrayAddObject(otherClickableViews, assetView);
    }
  }];

  [_nativeAdAssets registerViewForInteraction:view
                                    mediaView:mediaView
                                     iconView:iconView
                               clickableViews:otherClickableViews];
}

- (void)didUntrackView:(nullable UIView *)view {
  // The ad is no longer rendered in the view (for example, a reused native ad view now shows another
  // ad): stop handling its clicks, privacy icon and impression there.
  [_nativeAdAssets unregisterViews];
}

#pragma mark - IANativeAdDelegate

- (UIViewController *)iaParentViewControllerForAdSpot:(IANativeAdSpot *)adSpot {
  return _adConfiguration.topViewController;
}

- (void)iaNativeAdDidReceiveClick:(IANativeAdSpot *)adSpot origin:(NSString *)origin {
  [_delegate reportClick];
}

- (void)iaNativeAdWillLogImpression:(IANativeAdSpot *)adSpot {
  [_delegate reportImpression];
}

- (void)iaNativeAdWillPresentFullscreen:(IANativeAdSpot *)adSpot {
  [_delegate willPresentFullScreenView];
}

- (void)iaNativeAdDidPresentFullscreen:(IANativeAdSpot *)adSpot {
  GADMAdapterFyberLog(@"iaNativeAdDidPresentFullscreen, unitID: %@, spotID %@",
                      adSpot.adRequest.unitID, adSpot.userInfo[@"DTSpotID"]);
}

- (void)iaNativeAdWillDismissFullscreen:(IANativeAdSpot *)adSpot {
  // Google Mobile Ads SDK doesn't have a matching event.
}

- (void)iaNativeAdDidDismissFullscreen:(IANativeAdSpot *)adSpot {
  [_delegate didDismissFullScreenView];
}

- (void)iaNativeAdWillOpenExternalApp:(IANativeAdSpot *)adSpot {
  // Google Mobile Ads SDK doesn't have a matching event.
}

- (void)iaNativeAdDidExpire:(IANativeAdSpot *)adSpot {
  // as of DT Exchange SDK v8.4.0, "iaAdDidExpire" callback is triggered only from
  // IAFullscreenUnitController
  GADMAdapterFyberLog(@"iaNativeAdDidExpire, unitID: %@, spotID %@", adSpot.adRequest.unitID,
                      adSpot.userInfo[@"DTSpotID"]);
}

// native video callbacks
- (void)iaNativeAd:(IANativeAdSpot *)adSpot videoDurationUpdated:(NSTimeInterval)videoDuration {
  GADMAdapterFyberLog(
      @"iaNativeAd:videoDurationUpdated:, duration is %.2f, for unitID: %@, spotID %@",
      videoDuration, adSpot.adRequest.unitID, adSpot.userInfo[@"DTSpotID"]);
}

- (void)iaNativeAd:(IANativeAdSpot *)adSpot videoInterruptedWithError:(NSError *)error {
  GADMAdapterFyberLog(@"iaNativeAd:videoInterruptedWithError: %@, for unitID: %@, spotID %@", error,
                      adSpot.adRequest.unitID, adSpot.userInfo[@"DTSpotID"]);
}

- (void)iaNativeAdVideoCompleted:(IANativeAdSpot *)adSpot {
  [_delegate didEndVideo];
}

// native image callbacks
- (void)iaNativeAdSpot:(IANativeAdSpot *)adSpot
    didFailToLoadImageFromUrl:(NSURL *)url
                         with:(NSError *)error {
  GADMAdapterFyberLog(
      @"iaNativeAdSpot:didFailToLoadImageFromUrl: %@, with error: %@, for unitID: %@, spotID %@",
      url.absoluteString, error, adSpot.adRequest.unitID, adSpot.userInfo[@"DTSpotID"]);
}

- (void)iaNativeAd:(IANativeAdSpot *)adSpot didLoadImageFromUrl:(NSURL *)url {
  GADMAdapterFyberLog(@"iaNativeAd:didLoadImageFromUrl %@, spotID %@", url,
                      adSpot.userInfo[@"DTSpotID"]);
}

@end
