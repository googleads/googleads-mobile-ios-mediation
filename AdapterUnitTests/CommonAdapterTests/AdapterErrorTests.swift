// Copyright 2026 Google LLC.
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
import Testing

@testable import CommonAdapter

@Suite("AdapterError tests")
struct AdapterErrorTests {

  @Test("domain matches the common mediation error domain")
  func domain_matchesCommonDomain() {
    #expect(AdapterError.domain == "com.google.ads.mediation.common")
  }

  @Test(
    "ErrorCode raw values match the unified adapter error code definitions",
    arguments: [
      (AdapterError.ErrorCode.invalidAccountKey, 130),
      (AdapterError.ErrorCode.invalidAppKey, 131),
      (AdapterError.ErrorCode.ageRestricted, 132),
      (AdapterError.ErrorCode.unsupportedOSVersion, 133),
      (AdapterError.ErrorCode.sdkInitializationFailure, 134),
    ]
  )
  func errorCode_hasExpectedRawValue(errorCode: AdapterError.ErrorCode, expectedRawValue: Int) {
    #expect(errorCode.rawValue == expectedRawValue)
  }

  @Test("init stores errorCode and description")
  func init_storesErrorCodeAndDescription() {
    let adapterError = AdapterError(
      errorCode: .invalidAppKey,
      description: "Application key is missing."
    )

    #expect(adapterError.errorCode == .invalidAppKey)
    #expect(adapterError.description == "Application key is missing.")
  }

  @Test(
    "toNSError converts every ErrorCode using the common domain and description",
    arguments: [
      (AdapterError.ErrorCode.invalidAccountKey, 130, "Invalid account key."),
      (AdapterError.ErrorCode.invalidAppKey, 131, "Invalid app key."),
      (AdapterError.ErrorCode.ageRestricted, 132, "Age-restricted request."),
      (AdapterError.ErrorCode.unsupportedOSVersion, 133, "Unsupported OS version."),
      (AdapterError.ErrorCode.sdkInitializationFailure, 134, "SDK failed to initialize."),
    ]
  )
  func toNSError_populatesDomainCodeAndUserInfo(
    errorCode: AdapterError.ErrorCode,
    expectedCode: Int,
    description: String
  ) {
    let adapterError = AdapterError(errorCode: errorCode, description: description)

    let nsError = adapterError.toNSError()

    #expect(nsError.domain == "com.google.ads.mediation.common")
    #expect(nsError.code == expectedCode)
    #expect(nsError.localizedDescription == description)
    #expect(nsError.localizedFailureReason == description)
    #expect(nsError.userInfo[NSLocalizedDescriptionKey] as? String == description)
    #expect(nsError.userInfo[NSLocalizedFailureReasonErrorKey] as? String == description)
  }

  @Test("toNSError preserves an empty description in userInfo")
  func toNSError_preservesEmptyDescription() {
    let adapterError = AdapterError(errorCode: .sdkInitializationFailure, description: "")

    let nsError = adapterError.toNSError()

    #expect(nsError.domain == "com.google.ads.mediation.common")
    #expect(nsError.code == 134)
    #expect(nsError.userInfo[NSLocalizedDescriptionKey] as? String == "")
    #expect(nsError.userInfo[NSLocalizedFailureReasonErrorKey] as? String == "")
  }

  @Test("error(withDomain:code:description:) creates NSError with custom domain and code")
  func errorWithDomain_createsCustomNSError() {
    let adapterError = AdapterError(errorCode: .invalidAccountKey, description: "Unused")

    let nsError = adapterError.error(
      withDomain: "com.example.custom.domain",
      code: 42,
      description: "Custom failure message."
    )

    #expect(nsError.domain == "com.example.custom.domain")
    #expect(nsError.code == 42)
    #expect(nsError.localizedDescription == "Custom failure message.")
    #expect(nsError.localizedFailureReason == "Custom failure message.")
    #expect(nsError.userInfo[NSLocalizedDescriptionKey] as? String == "Custom failure message.")
    #expect(
      nsError.userInfo[NSLocalizedFailureReasonErrorKey] as? String == "Custom failure message.")
  }

  @Test("AdapterError can be thrown and caught as a Swift Error")
  func adapterError_canBeThrownAndCaught() {
    func throwError() throws {
      throw AdapterError(errorCode: .ageRestricted, description: "Age restricted.")
    }

    do {
      try throwError()
      Issue.record("Expected throwError() to throw AdapterError.")
    } catch let error as AdapterError {
      #expect(error.errorCode == .ageRestricted)
      #expect(error.description == "Age restricted.")
    } catch {
      Issue.record("Unexpected error type: \(error)")
    }
  }
}
