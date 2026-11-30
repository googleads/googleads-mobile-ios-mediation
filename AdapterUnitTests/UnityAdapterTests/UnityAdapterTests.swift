// Copyright 2025 Google LLC.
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
import Testing
import UnityAds

@testable import UnityAdapter

@Suite("Unity adapter information")
@MainActor
final class UnityAdapterInfoTests {

  init() {
    UnityAdsClientFactory.debugClient = FakeUnityAdsClient()
  }

  @Test("Adapter version validation")
  func adapterVersion_validates() {
    let adapterVersion = UnityAdapter.adapterVersion()
    #expect(adapterVersion.majorVersion > 0)
    #expect(adapterVersion.minorVersion >= 0)
    #expect(adapterVersion.patchVersion >= 0)
  }

  @Test("Ad SDK version validation")
  func adSdkVersion_validates() {
    let adSdkVersion = UnityAdapter.adSDKVersion()
    #expect(adSdkVersion.majorVersion > 0)
    #expect(adSdkVersion.minorVersion >= 0)
    #expect(adSdkVersion.patchVersion >= 0)
  }

  @Test("Adapter extra validation")
  func adapterExtra_validates() {
    #expect(UnityAdapter.networkExtrasClass() == nil)
  }

}

@Suite("Unity adapter set up")
@MainActor
final class UnityAdapterInitTests {

  let client: FakeUnityAdsClient

  init() {
    client = FakeUnityAdsClient()
    UnityAdsClientFactory.debugClient = client
  }

  @Test("Set up succeeds")
  func setUp_succeeds() async {
    let credentials = AUTKMediationCredentials()
    credentials.settings = ["gameId": "test_game_id"]
    let serverConfiguration = AUTKMediationServerConfiguration()
    serverConfiguration.credentials = [credentials]

    await confirmation("wait for the adapter set up") { setUpCompletion in
      UnityAdapter.setUp(with: serverConfiguration) { error in
        #expect(error == nil)
        setUpCompletion()
      }
    }
    #expect(client.initializationConfiguration?.gameId == "test_game_id")
  }

  @Test("Set up configuration has expected fields")
  func setUp_configurationFields() async {
    let credentials = AUTKMediationCredentials()
    credentials.settings = ["gameId": "test_game_id"]
    let serverConfiguration = AUTKMediationServerConfiguration()
    serverConfiguration.credentials = [credentials]

    await confirmation("wait for the adapter set up") { setUpCompletion in
      UnityAdapter.setUp(with: serverConfiguration) { error in
        setUpCompletion()
      }
    }

    let config = client.initializationConfiguration
    #expect(config?.gameId == "test_game_id")
    #expect(config?.mediationInfo?.name == UnityAdapter.mediationName)
    #expect(config?.mediationInfo?.adapterVersion == UnityAdapter.adapterVersionString)
    #expect(config?.isTestModeEnabled == false)
    #expect(config?.logLevel == .info)
  }

  @Test("Set up configuration has test mode enabled when set")
  func setUp_configurationWithTestMode() async {
    UnityAdapter.setTestMode(true)

    let credentials = AUTKMediationCredentials()
    credentials.settings = ["gameId": "test_game_id"]
    let serverConfiguration = AUTKMediationServerConfiguration()
    serverConfiguration.credentials = [credentials]

    await confirmation("wait for the adapter set up") { setUpCompletion in
      UnityAdapter.setUp(with: serverConfiguration) { error in
        setUpCompletion()
      }
    }

    let config = client.initializationConfiguration
    #expect(config?.isTestModeEnabled == true)
    #expect(config?.logLevel == .debug)

    UnityAdapter.setTestMode(false)
  }

  @Test("Set up fails when missing game ID")
  func setUp_failsMissingGameId() async {
    let credentials = AUTKMediationCredentials()
    credentials.settings = [:]
    let serverConfiguration = AUTKMediationServerConfiguration()
    serverConfiguration.credentials = [credentials]

    await confirmation("wait for the adapter set up") { setUpCompletion in
      UnityAdapter.setUp(with: serverConfiguration) { error in
        #expect(error != nil)
        setUpCompletion()
      }
    }
  }

  @Test("Set up fails when initialization fails")
  func setUp_failsWhenInitFails() async {
    client.shouldInitializeSucceed = false

    let credentials = AUTKMediationCredentials()
    credentials.settings = ["gameId": "test_game_id"]
    let serverConfiguration = AUTKMediationServerConfiguration()
    serverConfiguration.credentials = [credentials]

    await confirmation("wait for the adapter set up") { setUpCompletion in
      UnityAdapter.setUp(with: serverConfiguration) { error in
        let nsError = error as NSError?
        #expect(nsError?.domain == UnityAdapterError.errorDomain)
        #expect(nsError?.code == UnityAdapterError.ErrorCode.adInitializationFailure.rawValue)
        setUpCompletion()
      }
    }
  }

}

@Suite("Unity adapter privacy forwarding")
@MainActor
final class UnityAdapterPrivacyTests {

  let client: FakeUnityAdsClient

  init() {
    client = FakeUnityAdsClient()
    UnityAdsClientFactory.debugClient = client
    MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = nil
    MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = nil
  }

  deinit {
    MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = nil
    MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = nil
  }

  /// Runs `UnityAdapter.setUp(...)` with a minimal valid server configuration so the
  /// `updatePrivacyPreferences(client:)` branch fires before SDK initialization.
  private func runSetUp() async {
    let credentials = AUTKMediationCredentials()
    credentials.settings = ["gameId": "test_game_id"]
    let serverConfiguration = AUTKMediationServerConfiguration()
    serverConfiguration.credentials = [credentials]

    await confirmation("wait for the adapter set up") { setUpCompletion in
      UnityAdapter.setUp(with: serverConfiguration) { _ in
        setUpCompletion()
      }
    }
  }

  @Test("Set up sets nonBehavioral=true when both privacy tags are nil (privacy-protective default)")
  func setUp_nonBehavioralTrue_whenBothTagsNil() async {
    await runSetUp()

    #expect(client.setNonBehavioralCallCount == 1)
    #expect(client.lastNonBehavioralValue == true)
  }

  @Test("Set up sets nonBehavioral=true when tagForChildDirectedTreatment is true")
  func setUp_nonBehavioralTrue_whenChildTagTrue() async {
    MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = true

    await runSetUp()

    #expect(client.lastNonBehavioralValue == true)
  }

  @Test("Set up sets nonBehavioral=true when tagForUnderAgeOfConsent is true")
  func setUp_nonBehavioralTrue_whenUnderAgeTagTrue() async {
    MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = true

    await runSetUp()

    #expect(client.lastNonBehavioralValue == true)
  }

  @Test("Set up sets nonBehavioral=false when tagForChildDirectedTreatment is false")
  func setUp_nonBehavioralFalse_whenChildTagFalse() async {
    MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = false

    await runSetUp()

    #expect(client.lastNonBehavioralValue == false)
  }

  @Test("Set up sets nonBehavioral=false when tagForUnderAgeOfConsent is false")
  func setUp_nonBehavioralFalse_whenUnderAgeTagFalse() async {
    MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = false

    await runSetUp()

    #expect(client.lastNonBehavioralValue == false)
  }

  @Test("Set up sets nonBehavioral=false when both privacy tags are explicitly false")
  func setUp_nonBehavioralFalse_whenBothTagsFalse() async {
    MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = false
    MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = false

    await runSetUp()

    #expect(client.lastNonBehavioralValue == false)
  }

  @Test("Set up sets nonBehavioral=true when signals conflict (child=true overrides underAge=false)")
  func setUp_nonBehavioralTrue_whenChildTrueAndUnderAgeFalse() async {
    MobileAds.shared.requestConfiguration.tagForChildDirectedTreatment = true
    MobileAds.shared.requestConfiguration.tagForUnderAgeOfConsent = false

    await runSetUp()

    #expect(client.lastNonBehavioralValue == true)
  }

}

@Suite("Unity adapter signals collection")
@MainActor
final class UnityAdapterSignalsCollectionTests {

  let client: FakeUnityAdsClient
  
  init() {
    client = FakeUnityAdsClient()
    UnityAdsClientFactory.debugClient = client
  }

  @Test("The adapter collects signals for a banner ad request successfully.")
  func signalCollection_succeeds_whenRequestFormatIsBanner() async {
    let credentials = AUTKMediationCredentials()
    credentials.format = .banner
    let configurations = AUTKRTBMediationSignalsConfiguration()
    configurations.credentials = [credentials]
    let requestParams = AUTKRTBRequestParameters()
    requestParams.configuration = configurations
    let bannerSize = CGSize(width: 320, height: 50)
    requestParams.adSize = AdSize(size: bannerSize, flags: 0)

    let adapter = UnityAdapter()
    await confirmation("wait for the adapter collect signals") { signalsCollectionCompleted in
      await withCheckedContinuation { continuation in
        adapter.collectSignals(for: requestParams) { signals, error in
          #expect(error == nil)
          #expect(signals != nil)
          continuation.resume()
        }
      }
      signalsCollectionCompleted()
    }
    let config = client.tokenConfiguration
    #expect(config?.adFormat == .banner)
    #expect(config?.mediationInfo?.name == UnityAdapter.mediationName)
    #expect(config?.mediationInfo?.adapterVersion == UnityAdapter.adapterVersionString)
    #expect(config?.bannerSize == bannerSize)
  }

  @Test("The adapter collects signals for an interstitial ad request successfully.")
  func signalCollection_succeeds_whenRequestFormatIsInterstitial() async {
    let credentials = AUTKMediationCredentials()
    credentials.format = .interstitial
    let configurations = AUTKRTBMediationSignalsConfiguration()
    configurations.credentials = [credentials]
    let requestParams = AUTKRTBRequestParameters()
    requestParams.configuration = configurations

    let adapter = UnityAdapter()
    await confirmation("wait for the adapter collect signals") { signalsCollectionCompleted in
      await withCheckedContinuation { continuation in
        adapter.collectSignals(for: requestParams) { signals, error in
          #expect(error == nil)
          #expect(signals != nil)
          continuation.resume()
        }
      }
      signalsCollectionCompleted()
    }
    let config = client.tokenConfiguration
    #expect(config?.adFormat == .interstitial)
    #expect(config?.mediationInfo?.name == UnityAdapter.mediationName)
    #expect(config?.mediationInfo?.adapterVersion == UnityAdapter.adapterVersionString)
    #expect(config?.bannerSize == .zero)
  }

  @Test("The adapter collects signals for a rewarded ad request successfully.")
  func signalCollection_succeeds_whenRequestFormatIsRewarded() async {
    let credentials = AUTKMediationCredentials()
    credentials.format = .rewarded
    let configurations = AUTKRTBMediationSignalsConfiguration()
    configurations.credentials = [credentials]
    let requestParams = AUTKRTBRequestParameters()
    requestParams.configuration = configurations

    let adapter = UnityAdapter()
    await confirmation("wait for the adapter collect signals") { signalsCollectionCompleted in
      await withCheckedContinuation { continuation in
        adapter.collectSignals(for: requestParams) { signals, error in
          #expect(error == nil)
          #expect(signals != nil)
          continuation.resume()
        }
      }
      signalsCollectionCompleted()
    }
    let config = client.tokenConfiguration
    #expect(config?.adFormat == .rewarded)
    #expect(config?.mediationInfo?.name == UnityAdapter.mediationName)
    #expect(config?.mediationInfo?.adapterVersion == UnityAdapter.adapterVersionString)
    #expect(config?.bannerSize == .zero)
  }

  @Test("The adapter collects signals for a rewarded interstitial ad request successfully.")
  func signalCollection_succeeds_whenRequestFormatIsRewardedInterstitial() async {
    let credentials = AUTKMediationCredentials()
    credentials.format = .rewardedInterstitial
    let configurations = AUTKRTBMediationSignalsConfiguration()
    configurations.credentials = [credentials]
    let requestParams = AUTKRTBRequestParameters()
    requestParams.configuration = configurations

    let adapter = UnityAdapter()
    await confirmation("wait for the adapter collect signals") { signalsCollectionCompleted in
      await withCheckedContinuation { continuation in
        adapter.collectSignals(for: requestParams) { signals, error in
          #expect(error == nil)
          #expect(signals != nil)
          continuation.resume()
        }
      }
      signalsCollectionCompleted()
    }
    let config = client.tokenConfiguration
    #expect(config?.adFormat == .rewarded)
    #expect(config?.mediationInfo?.name == UnityAdapter.mediationName)
    #expect(config?.mediationInfo?.adapterVersion == UnityAdapter.adapterVersionString)
    #expect(config?.bannerSize == .zero)
  }

  @Test("The adapter fails to collect signals for a native ad request.")
  func signalCollection_fails_whenRequestFormatIsNative() async {
    let credentials = AUTKMediationCredentials()
    credentials.format = .native
    let configurations = AUTKRTBMediationSignalsConfiguration()
    configurations.credentials = [credentials]
    let requestParams = AUTKRTBRequestParameters()
    requestParams.configuration = configurations

    let adapter = UnityAdapter()
    await confirmation("wait for the adapter collect signals") { signalsCollectionCompleted in
      await withCheckedContinuation { continuation in
        adapter.collectSignals(for: requestParams) { signals, error in
          #expect(error != nil)
          #expect(signals == nil)
          continuation.resume()
        }
      }
      signalsCollectionCompleted()
    }
  }

}

@Suite("Unity adapter empty bidding token")
@MainActor
final class UnityAdapterEmptyTokenTests {

  let client: FakeUnityAdsClient

  init() {
    client = FakeUnityAdsClient()
    UnityAdsClientFactory.debugClient = client
  }

  private func collectSignals() async -> (String?, NSError?) {
    let credentials = AUTKMediationCredentials()
    credentials.format = .interstitial
    let configurations = AUTKRTBMediationSignalsConfiguration()
    configurations.credentials = [credentials]
    let requestParams = AUTKRTBRequestParameters()
    requestParams.configuration = configurations

    let adapter = UnityAdapter()
    return await withCheckedContinuation { continuation in
      adapter.collectSignals(for: requestParams) { signals, error in
        continuation.resume(returning: (signals, error as NSError?))
      }
    }
  }

  @Test("A nil bidding token fails signal collection with the empty-token error")
  func signalCollection_fails_whenTokenIsNil() async {
    client.signalsToReturn = nil
    let (signals, error) = await collectSignals()
    #expect(signals == nil)
    #expect(error?.code == UnityAdapterError.ErrorCode.emptyBiddingToken.rawValue)
  }

  @Test("An empty bidding token fails signal collection with the empty-token error")
  func signalCollection_fails_whenTokenIsEmpty() async {
    client.signalsToReturn = ""
    let (signals, error) = await collectSignals()
    #expect(signals == nil)
    #expect(error?.code == UnityAdapterError.ErrorCode.emptyBiddingToken.rawValue)
  }

}

@Suite("Unity adapter additional consent parsing")
struct UnityAdapterAdditionalConsentTests {

  private func result(gdprApplies: Int?, acString: String?) -> Util.ConsentResult {
    let suiteName = "UnityAdapterAdditionalConsentTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defer { defaults.removePersistentDomain(forName: suiteName) }
    if let gdprApplies { defaults.set(gdprApplies, forKey: "IABTCF_gdprApplies") }
    if let acString { defaults.set(acString, forKey: "IABTCF_AddtlConsent") }
    return Util.additionalConsent(forVendor: Util.adTechnologyProviderId, userDefaults: defaults)
  }

  @Test("Unknown when GDPR does not apply or is missing", arguments: [nil, 0, -1])
  func unknown_whenGdprDoesNotApply(gdprApplies: Int?) {
    #expect(result(gdprApplies: gdprApplies, acString: "2~3234~dv.5") == .unknown)
  }

  @Test("Unknown when the additional consent string is missing or empty", arguments: [nil, ""])
  func unknown_whenAdditionalConsentMissing(acString: String?) {
    #expect(result(gdprApplies: 1, acString: acString) == .unknown)
  }

  @Test("Version 2 reports granted, denied and unknown vendors correctly")
  func version2() {
    #expect(result(gdprApplies: 1, acString: "2~99.3234~dv.5") == .granted)
    #expect(result(gdprApplies: 1, acString: "2~99~dv.3234.5") == .denied)
    #expect(result(gdprApplies: 1, acString: "2~99~dv.5") == .unknown)
  }

  @Test("Version 1 can only report granted vendors")
  func version1() {
    #expect(result(gdprApplies: 1, acString: "1~99.3234") == .granted)
    #expect(result(gdprApplies: 1, acString: "1~99") == .unknown)
    #expect(result(gdprApplies: 1, acString: "1") == .unknown)
    #expect(result(gdprApplies: 1, acString: "1~3234~extra") == .unknown)
  }

  @Test("Malformed strings are unknown", arguments: ["0~3234~dv.3234", "a~3234~dv.3234", "2~3234", "2~3234~3234"])
  func malformed(acString: String) {
    #expect(result(gdprApplies: 1, acString: acString) == .unknown)
  }

}

@Suite("Unity adapter consent forwarding")
@MainActor
final class UnityAdapterConsentForwardingTests {

  let client: FakeUnityAdsClient

  init() {
    client = FakeUnityAdsClient()
    UnityAdsClientFactory.debugClient = client
  }

  deinit {
    UserDefaults.standard.removeObject(forKey: "IABTCF_gdprApplies")
    UserDefaults.standard.removeObject(forKey: "IABTCF_AddtlConsent")
  }

  private func runSetUp() async {
    let credentials = AUTKMediationCredentials()
    credentials.settings = ["gameId": "test_game_id"]
    let serverConfiguration = AUTKMediationServerConfiguration()
    serverConfiguration.credentials = [credentials]
    await confirmation("wait for the adapter set up") { setUpCompletion in
      UnityAdapter.setUp(with: serverConfiguration) { _ in setUpCompletion() }
    }
  }

  @Test("Set up forwards granted consent")
  func setUp_forwardsGrantedConsent() async {
    UserDefaults.standard.set(1, forKey: "IABTCF_gdprApplies")
    UserDefaults.standard.set("2~3234~dv.5", forKey: "IABTCF_AddtlConsent")
    await runSetUp()
    #expect(client.userConsentValues == [true])
  }

  @Test("Set up forwards denied consent")
  func setUp_forwardsDeniedConsent() async {
    UserDefaults.standard.set(1, forKey: "IABTCF_gdprApplies")
    UserDefaults.standard.set("2~99~dv.3234", forKey: "IABTCF_AddtlConsent")
    await runSetUp()
    #expect(client.userConsentValues == [false])
  }

  @Test("Set up does not forward consent when it is unknown")
  func setUp_doesNotForwardUnknownConsent() async {
    UserDefaults.standard.removeObject(forKey: "IABTCF_gdprApplies")
    UserDefaults.standard.removeObject(forKey: "IABTCF_AddtlConsent")
    await runSetUp()
    #expect(client.userConsentValues.isEmpty)
  }

}
