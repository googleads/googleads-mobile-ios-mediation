// swift-tools-version:5.6

// Copyright 2026 Google LLC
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

import PackageDescription

let sharedDependencies: [Target.Dependency] = [
  .product(name: "GoogleMobileAds", package: "swift-package-manager-google-mobile-ads"),
  .product(name: "AppLovinAdapterTarget", package: "googleads-mobile-ios-mediation-applovin"),
  .product(name: "BidMachineAdapterTarget", package: "googleads-mobile-ios-mediation-bidmachine"),
  .product(name: "BigoAdapterTarget", package: "googleads-mobile-ios-mediation-bigo"),
  .product(name: "ChartboostAdapterTarget", package: "googleads-mobile-ios-mediation-chartboost"),
  .product(name: "DTExchangeAdapterTarget", package: "googleads-mobile-ios-mediation-dtexchange"),
  .product(name: "IMobileAdapterTarget", package: "googleads-mobile-ios-mediation-imobile"),
  .product(name: "InMobiAdapterTarget", package: "googleads-mobile-ios-mediation-inmobi"),
  .product(name: "IronSourceAdapterTarget", package: "googleads-mobile-ios-mediation-ironsource"),
  .product(
    name: "LiftoffMonetizeAdapterTarget",
    package: "googleads-mobile-ios-mediation-liftoffmonetize"
  ),
  .product(name: "LineAdapterTarget", package: "googleads-mobile-ios-mediation-line"),
  .product(name: "MaioAdapterTarget", package: "googleads-mobile-ios-mediation-maio"),
  .product(name: "MetaAdapterTarget", package: "googleads-mobile-ios-mediation-meta"),
  .product(name: "MintegralAdapterTarget", package: "googleads-mobile-ios-mediation-mintegral"),
  .product(name: "MolocoAdapterTarget", package: "googleads-mobile-ios-mediation-moloco"),
  .product(name: "MyTargetAdapterTarget", package: "googleads-mobile-ios-mediation-mytarget"),
  .product(name: "PangleAdapterTarget", package: "googleads-mobile-ios-mediation-pangle"),
  .product(name: "PubMaticAdapterTarget", package: "googleads-mobile-ios-mediation-pubmatic"),
  .product(name: "UnityAdapterTarget", package: "googleads-mobile-ios-mediation-unity"),
  .product(name: "VerveAdapterTarget", package: "googleads-mobile-ios-mediation-verve"),
]

let package = Package(
  name: "Snippets",
  platforms: [.iOS(.v15)],
  products: [
    .library(
      name: "Snippets",
      targets: ["SnippetsObjC", "SnippetsSwift"]
    )
  ],
  dependencies: [
    .package(
      url: "https://github.com/googleads/swift-package-manager-google-mobile-ads.git",
      from: "13.6.0"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-applovin.git",
      from: "13.7.000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-bidmachine.git",
      from: "3.8.200"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-bigo.git",
      from: "6.1.0"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-chartboost.git",
      from: "9.14.200"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-dtexchange.git",
      from: "8.5.200"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-imobile.git",
      from: "2.3.408"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-inmobi.git",
      from: "11.5.000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-ironsource.git",
      from: "9.8.00000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-liftoffmonetize.git",
      from: "7.8.000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-line.git",
      from: "3.1.200"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-maio.git",
      from: "2.2.300"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-meta.git",
      from: "6.22.100"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-mintegral.git",
      from: "8.1.900"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-moloco.git",
      from: "4.12.000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-mytarget.git",
      from: "5.48.000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-pangle.git",
      from: "8.4.00500"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-pubmatic.git",
      from: "5.5.000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-unity.git",
      from: "4.21.000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-verve.git",
      from: "3.8.0"
    ),
  ],
  targets: [
    .target(
      name: "SnippetsObjC",
      dependencies: sharedDependencies,
      path: "Objective-C",
      publicHeadersPath: "."
    ),
    .target(
      name: "SnippetsSwift",
      dependencies: sharedDependencies,
      path: "Swift"
    ),
  ]
)
