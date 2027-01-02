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

import Foundation
import GoogleMobileAds

final class Util {

  private enum MediationConfigurationSettingKey: String {
    case gameId = "gameId"
    case placementId = "zoneId"
  }

  static func log(_ message: @autoclosure () -> String) {
    #if DEBUG
      print("[UnityAdapter] \(message())")
    #endif
  }

  static func gameId(from config: MediationServerConfiguration) throws(UnityAdapterError)
    -> String
  {
    let gameIdSet = Set<String>(
      config.credentials.compactMap {
        $0.settings[MediationConfigurationSettingKey.gameId.rawValue] as? String
      })

    guard let gameId = gameIdSet.randomElement() else {
      throw UnityAdapterError(
        errorCode: .serverConfigurationMissingGameId,
        description: "The server configuration is missing a game ID.")
    }

    if gameIdSet.count > 1 {
      log("Found more than one game ID in the server configuration. Using \(gameId)")
    }

    return gameId
  }

  /// Returns the game ID from a single ad request's credentials. Waterfall and RTB loads use this to
  /// initialize the Unity Ads SDK when `setUp` has not already done so.
  static func gameId(from credentials: MediationCredentials) throws(UnityAdapterError) -> String {
    guard let gameId = credentials.settings[MediationConfigurationSettingKey.gameId.rawValue]
      as? String, !gameId.isEmpty
    else {
      throw UnityAdapterError(
        errorCode: .serverConfigurationMissingGameId,
        description: "The ad configuration is missing a game ID.")
    }
    return gameId
  }

  /// Result of checking Google's Additional Consent string for a vendor.
  enum ConsentResult: Equatable {
    /// GDPR does not apply, the string is missing/malformed, or consent was not explicitly detected.
    case unknown
    case granted
    case denied
  }

  /// Checks whether the user consented to the given Google Ad Technology Provider in Google's
  /// Additional Consent specification (`IABTCF_AddtlConsent`).
  /// https://support.google.com/admob/answer/9681920
  static func additionalConsent(
    forVendor vendorId: Int, userDefaults: UserDefaults = .standard
  ) -> ConsentResult {
    guard userDefaults.integer(forKey: "IABTCF_gdprApplies") == 1 else { return .unknown }
    guard let acString = userDefaults.string(forKey: "IABTCF_AddtlConsent"), !acString.isEmpty
    else { return .unknown }

    let vendor = String(vendorId)
    let parts = acString.components(separatedBy: "~")
    let version = Int(parts[0]) ?? 0

    switch version {
    case 1:
      log(
        "The IABTCF_AddtlConsent string uses version 1 of Google's Additional Consent spec. "
          + "Version 1 does not report vendors to whom the user denied consent. To detect "
          + "denied vendors, upgrade to a CMP that supports version 2.")
      guard parts.count == 2 else {
        if parts.count > 2 { logAdditionalConsentParseError(acString, "More parts than expected.") }
        return .unknown
      }
      return parts[1].components(separatedBy: ".").contains(vendor) ? .granted : .unknown
    case 2...:
      guard parts.count >= 3 else {
        logAdditionalConsentParseError(acString, "Fewer parts than expected.")
        return .unknown
      }
      let disclosed = parts[2].components(separatedBy: ".")
      guard disclosed.first == "dv" else {
        logAdditionalConsentParseError(acString, "Expected the disclosed vendors part to start with \"dv\".")
        return .unknown
      }
      if parts[1].components(separatedBy: ".").contains(vendor) { return .granted }
      return disclosed.contains(vendor) ? .denied : .unknown
    default:
      logAdditionalConsentParseError(acString, "Unexpected spec version.")
      return .unknown
    }
  }

  private static func logAdditionalConsentParseError(_ acString: String, _ reason: String) {
    log("Could not parse the IABTCF_AddtlConsent string \"\(acString)\". \(reason) Did your CMP write it correctly?")
  }

  static func adFormat(
    from params: RTBRequestParameters
  ) throws(UnityAdapterError) -> AdFormat {
    guard let adFormat = params.configuration.credentials.first?.format else {
      throw UnityAdapterError(
        errorCode: .unsupportedAdFormat,
        description:
          "Failed to collect signals because the configuration is missing the credentials.")
    }

    return adFormat
  }

}
