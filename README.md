> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/how-to-build-platform-integration-test/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# How To Build a Platform Integration Test Suite

*how-to-build-platform-integration-test* This codelab is a HarmonyOS wearable app that bundles several platform subsystems (Input Method, Huawei ID Login, Push Extension, Accessibility Gesture, Certificate Verify, Raw Resource, User Activity) into a single, self-contained integration test suite for the Huawei Watch 5. A dashboard lists each subsystem with its last known status; individual module panels let you exercise a subsystem in isolation, while "Run All Tests" drives every headless-capable module back-to-back and reports a pass/fail summary. Results are persisted with `@kit.ArkData` Preferences so the UI and the IME extension ability stay in sync across processes, and modules that require live human interaction are reported as skipped rather than faked. It demonstrates how to structure, run, and persist cross-subsystem tests on a HarmonyOS device.

# Preview

<div>
  <img src="screenshots/1.png" width="24%" >
  <img src="screenshots/2.png" width="24%" >
  <img src="screenshots/3.png" width="24%" >
  <img src="screenshots/4.png" width="24%" >
</div>

# Use Cases
1. The dashboard lists every platform subsystem under test (Input Method, Huawei ID Login, Push Extension, Accessibility Gesture, Certificate Verify, Raw Resource, User Activity) along with its last known status.
2. Tapping a module card opens its dedicated test panel to exercise that subsystem in isolation.
3. "Run All Tests" drives every module that can run headlessly back-to-back, timing each one with PerfTest when an AbilityDelegator is available (falling back to manual timing otherwise), and reports a pass/fail summary.
4. Modules that require live human interaction (Huawei ID sign-in, a real user-activity reading) are reported as skipped by the automated run instead of being faked, and must be verified from their own module screen.
5. Results are persisted through `@kit.ArkData` Preferences, so the dashboard and IME extension ability converge on the same result set regardless of which process last ran a test.

# Technology

## Stack

- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS 6.0.1(21)
- **Tools**: DevEco Studio Vers 6.0.0
- **Libraries**: @kit.ArkUI, @kit.AbilityKit, @kit.ArkData, @kit.DeviceCertificateKit, @kit.CoreFileKit, @kit.LocalizationKit, @kit.TestKit, @kit.PerformanceAnalysisKit, @kit.BasicServicesKit

# Directory Structure

```
entry
├───src
   ├───main
   │   ├───ets
   │   │   ├───entryability
   │   │   │       EntryAbility.ets
   │   │   ├───entrybackupability
   │   │   │       EntryBackupAbility.ets
   │   │   ├───imeability
   │   │   │       CustomWatchIME.ets
   │   │   ├───pushability
   │   │   │       WatchPushHandler.ets
   │   │   ├───common
   │   │   │       TestPageHeader.ets
   │   │   │       ResultBanner.ets
   │   │   ├───model
   │   │   │       TestTypes.ets
   │   │   │       TestResultStore.ets
   │   │   │       SubsystemTests.ets
   │   │   └───pages
   │   │           Index.ets
   │   │           RunAllTests.ets
   │   │           IMETestPanel.ets
   │   │           AccountLoginTest.ets
   │   │           PushExtensionTest.ets
   │   │           GestureCaptureTest.ets
   │   │           CryptoCertTest.ets
   │   │           RawResourceTest.ets
   │   │           UserActivityTest.ets
   │   └───resources
   │           rawfile
   │               sample_cert.der
   │               sample_data.bin
   ├───ohosTest
   │   └───ets
   │       └───test
   │               Ability.test.ets
   │               List.test.ets
   └───test
           List.test.ets
           LocalUnit.test.ets
```

# Constraints and Restrictions

## Supported Devices

- Huawei Watch 5

## Notes

- Requires the `ohos.permission.ACTIVITY_MOTION` permission for the User Activity module.
- The Huawei ID Login and User Activity modules need live, interactive verification; "Run All Tests" reports them as skipped rather than simulating a result.

# License

This project is distributed under the terms of the **MIT License**.
See the [LICENSE](LICENSE) for more information.
