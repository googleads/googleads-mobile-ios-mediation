// Copyright 2023 Google LLC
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

#import "GADMAdapterMyTargetBannerAd.h"

#import <MyTargetSDK/MyTargetSDK.h>

#import "GADMAdapterMyTargetConstants.h"
#import "GADMAdapterMyTargetExtras.h"
#import "GADMAdapterMyTargetUtils.h"

@interface GADMAdapterMyTargetBannerAd () <MTRGAdViewDelegate>
@end

@implementation GADMAdapterMyTargetBannerAd {
  /// Completion handler to forward ad load events to the Google Mobile Ads SDK.
  GADMediationBannerLoadCompletionHandler _completionHandler;

  /// Banner ad configuration of the ad request.
  GADMediationBannerAdConfiguration *_adConfiguration;

  /// Ad event delegate to forward ad rendering events to the Google Mobile Ads SDK.
  __weak id<GADMediationBannerAdEventDelegate> _adEventDelegate;

  /// myTarget ad view object.
  MTRGAdView *_adView;
}

- (nonnull instancetype)
    initWithAdConfiguration:(nonnull GADMediationBannerAdConfiguration *)adConfiguration
          completionHandler:(nonnull GADMediationBannerLoadCompletionHandler)completionHandler {
  self = [super init];
  if (self) {
    _completionHandler = completionHandler;
    _adConfiguration = adConfiguration;
  }
  return self;
}

- (void)loadBannerAd {
  MTRGLogInfo();
  id<GADAdNetworkExtras> networkExtras = _adConfiguration.extras;
  if (networkExtras && [networkExtras isKindOfClass:[GADMAdapterMyTargetExtras class]]) {
    GADMAdapterMyTargetExtras *extras = (GADMAdapterMyTargetExtras *)networkExtras;
    GADMAdapterMyTargetUtils.logEnabled = extras.isDebugMode;
  }

  NSDictionary<NSString *, id> *credentials = _adConfiguration.credentials.settings;
  MTRGLogDebug(@"Credentials: %@", credentials);

  NSUInteger slotId = GADMAdapterMyTargetSlotIdFromCredentials(credentials);
  if (slotId <= 0) {
    NSError *error = GADMAdapterMyTargetErrorWithCodeAndDescription(
        GADMAdapterMyTargetErrorInvalidServerParameters, @"Slot ID cannot be nil.");
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
    return;
  }

  GADAdSize adSize = _adConfiguration.adSize;
  NSError *error = nil;
  MTRGAdSize *mytargetAdSize = GADMAdapterMyTargetSizeFromRequestedSize(adSize, &error);
  if (error) {
    [self callLoadCompletionHandlerIfNeededWithAd:nil error:error];
    return;
  }
  CGFloat width = mytargetAdSize.size.width;
  CGFloat height = mytargetAdSize.size.height;
  MTRGLogDebug(@"adSize: %.fx%.f", width, height);

  _adView = [MTRGAdView adViewWithSlotId:slotId shouldRefreshAd:NO];
  _adView.adSize = mytargetAdSize;
  _adView.frame = CGRectMake(0, 0, width, height);
  _adView.delegate = self;
  _adView.viewController = _adConfiguration.topViewController;
  GADMAdapterMyTargetFillCustomParams(_adView.customParams, networkExtras);
  [_adView.customParams setCustomParam:kMTRGCustomParamsMediationAdmob
                                forKey:kMTRGCustomParamsMediationKey];
  [_adView load];
}

- (void)callLoadCompletionHandlerIfNeededWithAd:(nullable id<GADMediationBannerAd>)ad
                                          error:(nullable NSError *)error {
  GADMediationBannerLoadCompletionHandler completionHandler;
  @synchronized(self) {
    completionHandler = _completionHandler;
    _completionHandler = nil;
  }

  if (completionHandler) {
    _adEventDelegate = completionHandler(ad, error);
  }
}

#pragma mark - GADMediationBannerAd

- (UIView *)view {
  return _adView;
}

#pragma mark - MTRGAdViewDelegate

- (void)onLoadWithAdView:(MTRGAdView *)adView;
{
  MTRGLogInfo();
  [self callLoadCompletionHandlerIfNeededWithAd:self error:nil];
}

- (void)onLoadFailedWithError:(NSError *)error adView:(MTRGAdView *)adView {
  MTRGLogInfo();
  MTRGLogError(error.localizedDescription);
  NSError *noFillError = GADMAdapterMyTargetErrorWithCodeAndDescription(
      GADMAdapterMyTargetErrorNoFill, error.localizedDescription);
  [self callLoadCompletionHandlerIfNeededWithAd:nil error:noFillError];
}

- (void)onAdShowWithAdView:(MTRGAdView *)adView {
  MTRGLogInfo();
  [_adEventDelegate reportImpression];
}

- (void)onAdClickWithAdView:(MTRGAdView *)adView {
  MTRGLogInfo();
  [_adEventDelegate reportClick];
}

@end
