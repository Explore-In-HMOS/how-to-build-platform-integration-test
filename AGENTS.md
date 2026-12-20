# How To Build a Platform Integration Test Suite

HarmonyOS smart watch codelab that bundles seven platform subsystems into one on-device test suite: Input Method (a custom `InputMethodExtensionAbility` with voice, handwriting and T9 subtypes, plus a stroke panel with mock recognition), Huawei ID login (Account Kit `LoginPanel` and `LoginWithHuaweiIDButton`), Push Extension (a `PushExtensionAbility` that logs messages; the page test simulates the payload locally), Accessibility gesture capture (`GesturePath`/`GesturePoint`), certificate verification (DER X.509 from rawfile through Device Certificate Kit), raw resource read (`getRawFdSync` + checksum) and user activity (`userStatus` age group detection). An `ArcList` dashboard shows each module's last status; "Run All Tests" runs the headless modules back to back, timed with `PerfTest` when an `AbilityDelegator` exists, and marks interactive ones as skipped. Results persist in ArkData preferences so the UI and the IME process share them. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model, single page (`pages/Index`) with `Navigation` and a `navDestination` builder; module panels are components, not pages |
| SDK | HarmonyOS 6.0.1(21), target and compatible (`build-profile.json5`) |
| Kits | IME Kit, Account Kit, Push Kit, Accessibility Kit, Device Certificate Kit (`cert`), Multimodal Awareness Kit (`userStatus`), Test Kit (`PerfTest`, `abilityDelegatorRegistry`), ArkData (`preferences`), Core File Kit, Localization Kit, Ability Kit, Basic Services Kit |
| Extension abilities | `CustomWatchIME` (`inputMethod`, exported), `WatchPushHandler` (`push`), `EntryBackupAbility` (`backup`) |
| Permissions | `ohos.permission.ACTIVITY_MOTION` (`inuse`; no runtime request in code) |
| Third-party packages | None |
| Tested on | Huawei Watch 5 |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | `ArcList` dashboard, `Navigation` host, route names `pages/<Panel>`, "Run All Tests" |
| `entry/src/main/ets/pages/RunAllTests.ets` | Sequential headless run, `PerfTest` timing with manual fallback, skips AUTH and ACTIVITY |
| `entry/src/main/ets/pages/IMETestPanel.ets`, `AccountLoginTest.ets`, `PushExtensionTest.ets`, `GestureCaptureTest.ets`, `CryptoCertTest.ets`, `RawResourceTest.ets`, `UserActivityTest.ets` | One panel per module |
| `entry/src/main/ets/model/SubsystemTests.ets` | Headless test bodies: cert verify, raw resource read, mock recognition, simulated push payload |
| `entry/src/main/ets/model/TestResultStore.ets`, `TestTypes.ets` | Preferences store `integration_test_results`; `ModuleKey`, `TestStatus`, module list |
| `entry/src/main/ets/imeability/CustomWatchIME.ets` | IME extension; records IME results on create, `inputStart`, `setSubtype` |
| `entry/src/main/ets/pushability/WatchPushHandler.ets` | Push extension; only logs `onReceiveMessage` |
| `entry/src/main/resources/base/profile/input_method_config.json` | IME subtypes |
| `entry/src/main/resources/rawfile/sample_cert.der`, `sample_data.bin` | Self-signed test certificate and raw test data |
| `entry/src/ohosTest/`, `entry/src/test/` | Template Hypium tests |

## Before it runs

- Huawei ID login needs the app registered in AppGallery Connect with a matching bundle name (`com.hmosdemos.wearable.how_to_build_platform_integration_test`) and its `client_id` added as module `metadata`; none is configured, so the login panel is expected to fail until then. Account Kit components may also be missing on the emulator; the page degrades instead of crashing.
- A real push needs Push Kit set up in AppGallery Connect; the Push page only simulates the payload.
- The IME test passes once the system binds `CustomWatchIME`; enable it as an input method on the watch first.
- `PerfTest` timing works only under an instrumented ohosTest run; a normal launch falls back to manual timing.

## Build and run

1. Open the repository root in DevEco Studio 6.0.1 or later.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature (Account Kit and Push Kit need a manual profile tied to the AppGallery Connect app).
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default`.
4. Run on a watch: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Report modules that need a human as skipped; never fake a pass in "Run All Tests".
- Extension abilities run in their own process: share results only through `TestResultStore`, not `AppStorage`.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`) or `agconnect-services.json` with real IDs.
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
