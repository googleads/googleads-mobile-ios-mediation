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
    case sourceId = "source_id"
    case placementId = "placement_id"
  }

  /// Prints the message with `BidMachineAdapter` prefix.
  static func log(_ message: String) {
    #if DEBUG
      print("BidMachineAdapter: \(message)")
    #endif
  }

  /// Returns a NSError object with the provided information.
  static func error(withDomain domain: String, code: Int, description: String) -> NSError {
    return NSError(
      domain: domain, code: code,
      userInfo: [
        NSLocalizedDescriptionKey: description,
        NSLocalizedFailureReasonErrorKey: description,
      ])
  }

  /// Retrieves a publisher ID from the provided mediation server configuration.
  ///
  /// - Throws: BidMachineAdapterError.serverConfigurationMissingPublisherId if the configuration
  /// contains no publisher ID.
  /// - Returns: A publisher ID from the configuration. If more than one ID was found, the it
  /// returns one random ID with printed warning message.
  static func sourceId(from config: MediationServerConfiguration) throws(BidMachineAdapterError)
    -> String
  {
    let sourceIdSet = Set<String>(
      config.credentials.compactMap {
        $0.settings[MediationConfigurationSettingKey.sourceId.rawValue] as? String
      })

    guard let sourceId = sourceIdSet.randomElement() else {
      throw BidMachineAdapterError(
        errorCode: .serverConfigurationMissingPublisherId,
        description: "The server configuration is missing an source ID.")
    }

    if sourceIdSet.count > 1 {
      log("Found more than one source ID in the server configuration. Using \(sourceId)")
    }

    return sourceId
  }

  /// Retrieves a placement ID from the provided mediation ad configuration.
  ///
  /// The placement ID is an optional setting. BidMachine uses it to attribute the request in its
  /// reporting, so it is forwarded whenever the publisher configured one, but its absence is not
  /// an error and must not fail the ad load.
  ///
  /// - Returns: A placement ID from the configuration, or nil if the configuration contains none
  /// or an empty one.
  static func placementId(from config: MediationAdConfiguration) -> String? {
    guard
      let placementId = config.credentials.settings[
        MediationConfigurationSettingKey.placementId.rawValue] as? String,
      !placementId.isEmpty
    else { return nil }
    return placementId
  }

  /// Retrieves the placement IDs from the provided credentials.
  ///
  /// - Returns: The unique non-empty placement IDs of the credentials, or an empty array if the
  /// credentials contain none.
  static func placementIds(from credentials: [MediationCredentials]) -> [String] {
    var placementIds = [String]()
    for credential in credentials {
      guard
        let placementId = credential.settings[MediationConfigurationSettingKey.placementId.rawValue]
          as? String,
        !placementId.isEmpty,
        !placementIds.contains(placementId)
      else { continue }
      placementIds.append(placementId)
    }
    return placementIds
  }

  /// Retrieves the root view controller of the current key window. If it is not available, returns
  /// nil.
  @MainActor static func rootViewController() -> UIViewController? {
    var viewController: UIViewController?
    // If failed to find the closest view controller, then find the app's root
    // view controller
    if #available(iOS 13.0, *) {
      let activeScene =
        UIApplication.shared.connectedScenes
        .filter { $0.activationState == .foregroundActive }
        .first(where: { $0 is UIWindowScene }) as? UIWindowScene

      let keyWindow = activeScene?.windows.first(where: { $0.isKeyWindow })
      viewController = keyWindow?.rootViewController
    } else {
      viewController = UIApplication.shared.keyWindow?.rootViewController
    }

    return viewController
  }

}
