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

import AdapterUnitTestKit
import AppLovinSDK
import Foundation
import GoogleMobileAds
import Testing

@testable import AppLovinAdapter

extension AppLovinAdapterTestSuites {

  @MainActor
  struct AppLovinAdapterTests {
    // AppLovin expects an SDK Key of 86 characters.
    private static let testSDKKey =
      "21345678901234567890123456789012345678901234567890123456789012345678901234567890123456"
    private static let testSDKKey1 =
      "65432109876543210987654321098765432109876543210987654321098765432109876543210987654321"
    private static let testSDKKey2 =
      "01234567890123456789012345678901234567890123456789012345678901234567890123456789012345"

    private let fakeSDK: FakeAppLovinSDK

    init() {
      AppLovinAdapterTestSuites.resetRequestConfiguration()
      AppLovinEnvironment.current = .live
      let sdk = FakeAppLovinSDK()
      self.fakeSDK = sdk
      AppLovinEnvironment.current.sharedSDK = { sdk }
    }

    @Test func `Adapter version is within expected bounds`() {
      let version = GADMediationAdapterAppLovin.adapterVersion()

      #expect(version.majorVersion > 0)
      #expect(version.majorVersion <= 99)
      #expect(version.minorVersion >= 0)
      #expect(version.minorVersion <= 99)
      #expect(version.patchVersion >= 0)
      #expect(version.patchVersion <= 9999)
    }

    @Test func `Ad SDK version is within expected bounds`() {
      let version = GADMediationAdapterAppLovin.adSDKVersion()

      #expect(version.majorVersion > 0)
      #expect(version.majorVersion <= 99)
      #expect(version.minorVersion >= 0)
      #expect(version.minorVersion <= 99)
      #expect(version.patchVersion >= 0)
      #expect(version.patchVersion <= 99)
    }

    @Test func `Set up succeeds from background queue`() async throws {
      let sdkKey = Self.testSDKKey

      let error: Error? = await withCheckedContinuation { continuation in
        DispatchQueue.global(qos: .default).async {
          let credentials = AUTKMediationCredentials()
          credentials.settings = [GADMAdapterAppLovinConstant.sdkKey: sdkKey]
          let configuration = AUTKMediationServerConfiguration()
          configuration.credentials = [credentials]

          GADMediationAdapterAppLovin.setUp(with: configuration) { error in
            continuation.resume(returning: error)
          }
        }
      }

      #expect(error == nil)
      #expect(fakeSDK.initializeCallCount == 1)
      #expect(fakeSDK.initializedSDKKeys == [Self.testSDKKey])
      let builder = try #require(fakeSDK.initConfigBuilders.first)
      #expect(builder.mediationProvider == ALMediationProviderAdMob)
      #expect(builder.pluginVersion == GADMAdapterAppLovinConstant.adapterVersion)
    }

    @Test func `Version and metadata queries succeed from background queue`() async {
      let (adapterVersion, adSDKVersion, hasNetworkExtrasClass, hasMainAdapterClass) =
        await withCheckedContinuation {
          (continuation: CheckedContinuation<(VersionNumber, VersionNumber, Bool, Bool), Never>) in
          DispatchQueue.global(qos: .default).async {
            let adapterVersion = GADMediationAdapterAppLovin.adapterVersion()
            let adSDKVersion = GADMediationAdapterAppLovin.adSDKVersion()
            let hasNetworkExtrasClass = GADMediationAdapterAppLovin.networkExtrasClass() != nil
            let hasMainAdapterClass =
              (GADMediationAdapterAppLovin.self as AnyClass?) != nil
            continuation.resume(
              returning: (adapterVersion, adSDKVersion, hasNetworkExtrasClass, hasMainAdapterClass)
            )
          }
        }

      #expect(adapterVersion.majorVersion > 0)
      #expect(adSDKVersion.majorVersion > 0)
      #expect(hasNetworkExtrasClass)
      #expect(hasMainAdapterClass)
    }

    @Test func `Set up succeeds with valid SDK key`() async throws {
      let configuration = makeServerConfiguration(sdkKey: Self.testSDKKey)

      let error = await setUpAdapter(with: configuration)

      #expect(error == nil)
      #expect(fakeSDK.initializeCallCount == 1)
      #expect(fakeSDK.initializedSDKKeys == [Self.testSDKKey])
      let builder = try #require(fakeSDK.initConfigBuilders.first)
      #expect(builder.mediationProvider == ALMediationProviderAdMob)
      #expect(builder.pluginVersion == GADMAdapterAppLovinConstant.adapterVersion)
    }

    @Test func `Set up succeeds with multiple SDK keys across calls`() async throws {
      let configuration1 = makeServerConfiguration(sdkKey: Self.testSDKKey1)
      let configuration2 = makeServerConfiguration(sdkKey: Self.testSDKKey2)

      let error1 = await setUpAdapter(with: configuration1)
      let error2 = await setUpAdapter(with: configuration2)

      #expect(error1 == nil)
      #expect(error2 == nil)
      #expect(fakeSDK.initializeCallCount == 2)
      #expect(fakeSDK.initializedSDKKeys == [Self.testSDKKey1, Self.testSDKKey2])
      try #require(fakeSDK.initConfigBuilders.count == 2)
      #expect(fakeSDK.initConfigBuilders[0].mediationProvider == ALMediationProviderAdMob)
      #expect(
        fakeSDK.initConfigBuilders[0].pluginVersion == GADMAdapterAppLovinConstant.adapterVersion)
      #expect(fakeSDK.initConfigBuilders[1].mediationProvider == ALMediationProviderAdMob)
      #expect(
        fakeSDK.initConfigBuilders[1].pluginVersion == GADMAdapterAppLovinConstant.adapterVersion)
    }

    @Test func `Set up fails if user is tagged as child`() async throws {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = true
      let configuration = makeServerConfiguration(sdkKey: nil)

      let error = await setUpAdapter(with: configuration)

      let nsError = try #require(error as NSError?)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
      #expect(fakeSDK.initializeCallCount == 0)
    }

    @Test func `Set up fails if user is tagged as under age`() async throws {
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = true
      let configuration = makeServerConfiguration(sdkKey: nil)

      let error = await setUpAdapter(with: configuration)

      let nsError = try #require(error as NSError?)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
      #expect(fakeSDK.initializeCallCount == 0)
    }

    @Test func `Set up fails if user is tagged as child with age restricted treatment`()
      async throws
    {
      MobileAds.shared.requestConfiguration.ageRestrictedTreatment = .child
      let configuration = makeServerConfiguration(sdkKey: nil)

      let error = await setUpAdapter(with: configuration)

      let nsError = try #require(error as NSError?)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
      #expect(fakeSDK.initializeCallCount == 0)
    }

    @Test func `Set up fails with invalid SDK key`() async throws {
      let configuration = makeServerConfiguration(sdkKey: "notValid")

      let error = await setUpAdapter(with: configuration)

      let nsError = try #require(error as NSError?)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.missingSDKKey.rawValue)
      #expect(fakeSDK.initializeCallCount == 0)
    }

    @Test func `Set up fails with missing SDK key`() async throws {
      let configuration = makeServerConfiguration(sdkKey: nil)

      let error = await setUpAdapter(with: configuration)

      let nsError = try #require(error as NSError?)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.missingSDKKey.rawValue)
      #expect(fakeSDK.initializeCallCount == 0)
    }

    @Test func `Collect signals succeeds when SDK returns bid token`() async {
      let adapter = GADMediationAdapterAppLovin()
      fakeSDK.isInitialized = true
      fakeSDK.adService.bidTokenResult = ("token", nil)
      let parameters = makeRTBRequestParameters(sdkKey: Self.testSDKKey)

      let (signals, error) = await collectSignals(adapter: adapter, parameters: parameters)

      #expect(signals == "token")
      #expect(error == nil)
    }

    @Test func `Collect signals fails when SDK fails to return bid token`() async throws {
      let adapter = GADMediationAdapterAppLovin()
      let errorMessage = "no token"
      fakeSDK.isInitialized = true
      fakeSDK.adService.bidTokenResult = (nil, errorMessage)
      let parameters = makeRTBRequestParameters(sdkKey: Self.testSDKKey)

      let (signals, error) = await collectSignals(adapter: adapter, parameters: parameters)

      #expect(signals == nil)
      let nsError = try #require(error as NSError?)
      #expect(nsError.localizedFailureReason == errorMessage)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.failedToReturnBidToken.rawValue)
    }

    @Test func `Collect signals fails when SDK returns empty bid token`() async throws {
      let adapter = GADMediationAdapterAppLovin()
      fakeSDK.isInitialized = true
      fakeSDK.adService.bidTokenResult = ("", nil)
      let parameters = makeRTBRequestParameters(sdkKey: Self.testSDKKey)

      let (signals, error) = await collectSignals(adapter: adapter, parameters: parameters)

      #expect(signals == nil)
      let nsError = try #require(error as NSError?)
      #expect(!nsError.description.isEmpty)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.emptyBidToken.rawValue)
    }

    @Test func `Collect signals fails for unsupported native format`() async throws {
      let adapter = GADMediationAdapterAppLovin()
      let parameters = makeRTBRequestParameters(sdkKey: nil, format: .native)

      let (signals, error) = await collectSignals(adapter: adapter, parameters: parameters)

      #expect(signals == nil)
      let nsError = try #require(error as NSError?)
      #expect(!nsError.description.isEmpty)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.unsupportedAdFormat.rawValue)
    }

    @Test func `Collect signals fails if user is tagged as child`() async throws {
      MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = true
      let adapter = GADMediationAdapterAppLovin()
      let parameters = AUTKRTBRequestParameters()

      let (signals, error) = await collectSignals(adapter: adapter, parameters: parameters)

      #expect(signals == nil)
      let nsError = try #require(error as NSError?)
      #expect(!nsError.description.isEmpty)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Collect signals fails if user is tagged as under age`() async throws {
      MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = true
      let adapter = GADMediationAdapterAppLovin()
      let parameters = AUTKRTBRequestParameters()

      let (signals, error) = await collectSignals(adapter: adapter, parameters: parameters)

      #expect(signals == nil)
      let nsError = try #require(error as NSError?)
      #expect(!nsError.description.isEmpty)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.childUser.rawValue)
    }

    @Test func `Collect signals fails if shared SDK is nil`() async throws {
      AppLovinEnvironment.current.sharedSDK = { nil }
      let adapter = GADMediationAdapterAppLovin()
      let parameters = makeRTBRequestParameters(sdkKey: Self.testSDKKey)

      let (signals, error) = await collectSignals(adapter: adapter, parameters: parameters)

      #expect(signals == nil)
      let nsError = try #require(error as NSError?)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.appLovinSDKNotInitialized.rawValue)
    }

    @Test func `Collect signals fails if SDK is not initialized`() async throws {
      let adapter = GADMediationAdapterAppLovin()
      fakeSDK.isInitialized = false
      let parameters = makeRTBRequestParameters(sdkKey: Self.testSDKKey)

      let (signals, error) = await collectSignals(adapter: adapter, parameters: parameters)

      #expect(signals == nil)
      let nsError = try #require(error as NSError?)
      #expect(nsError.domain == GADMAdapterAppLovinConstant.errorDomain)
      #expect(nsError.code == GADMAdapterAppLovinErrorCode.appLovinSDKNotInitialized.rawValue)
      #expect(nsError.localizedFailureReason == "AppLovin SDK not initialized.")
      #expect(fakeSDK.adService.collectBidTokenCallCount == 0)
    }

    private func makeServerConfiguration(sdkKey: String?) -> AUTKMediationServerConfiguration {
      let credentials = AUTKMediationCredentials()
      if let sdkKey {
        credentials.settings = [GADMAdapterAppLovinConstant.sdkKey: sdkKey]
      }
      let configuration = AUTKMediationServerConfiguration()
      configuration.credentials = [credentials]
      return configuration
    }

    private func makeRTBRequestParameters(
      sdkKey: String?,
      format: AdFormat? = nil
    ) -> AUTKRTBRequestParameters {
      let credentials = AUTKMediationCredentials()
      if let sdkKey {
        credentials.settings = [GADMAdapterAppLovinConstant.sdkKey: sdkKey]
      }
      if let format {
        credentials.format = format
      }
      let configuration = AUTKRTBMediationSignalsConfiguration()
      configuration.credentials = [credentials]
      let parameters = AUTKRTBRequestParameters()
      parameters.configuration = configuration
      return parameters
    }

    private func setUpAdapter(with configuration: AUTKMediationServerConfiguration) async -> Error?
    {
      await withCheckedContinuation { continuation in
        GADMediationAdapterAppLovin.setUp(with: configuration) { error in
          continuation.resume(returning: error)
        }
      }
    }

    private func collectSignals(
      adapter: GADMediationAdapterAppLovin,
      parameters: AUTKRTBRequestParameters
    ) async -> (String?, Error?) {
      await withCheckedContinuation { continuation in
        adapter.collectSignals(for: parameters) { signals, error in
          continuation.resume(returning: (signals, error))
        }
      }
    }
  }
}
