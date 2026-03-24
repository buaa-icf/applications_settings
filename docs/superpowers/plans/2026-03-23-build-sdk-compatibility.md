# OpenHarmony SDK Compatibility Build Fix Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restore `product=default` phone-module compilation by adding the missing OpenHarmony API type surface expected by this repository and then fixing only the remaining source-level type errors.

**Architecture:** Keep runtime behavior unchanged where possible. First add a single compatibility declaration layer for missing or moved system APIs so existing source continues to compile against the installed SDK. Then rerun the build and make minimal source edits only for residual ArkTS issues that declarations cannot solve.

**Tech Stack:** ArkTS, OpenHarmony API 20, hvigor, ambient declaration files

---

### Task 1: Add Compatibility Type Layer

**Files:**
- Create: `product/phone/src/main/ets/types/sdk-compatibility.d.ts`

- [ ] **Step 1: Define the missing module declarations**

Declare the missing modules used by the repository:
- `@ohos.accessibility.config`
- `@ohos.bundle.bundleMonitor`
- `@ohos.systemparameter`
- `@ohos.systemParameterEnhance`
- `@ohos.brightness`
- `@ohos.update`
- `@ohos.enterprise.dateTimeManager`

- [ ] **Step 2: Augment existing SDK namespaces with legacy methods**

Augment the installed SDK types for:
- `@ohos.wifi`
- `@ohos.net.vpn`
- `@ohos.data.dataShare`
- `@ohos.bluetooth`
- `@ohos.bluetooth.connection`
- `@ohos.bluetooth.pbap`
- `@ohos.bluetooth.map`
- `@ohos.bundle.bundleManager`
- `@ohos.application.appManager`
- `@ohos.bundle`
- `@ohos.i18n`
- `@ohos.file.environment`
- `@ohos.geoLocationManager`
- `@ohos.account.osAccount`
- `@ohos.multimedia.audio`
- `@kit.DeviceCertificateKit`
- `@ohos.deviceAttest`

- [ ] **Step 3: Add global interface merges**

Merge the legacy members used by the app into:
- `UIExtensionContentSession`
- `Context`

### Task 2: Reproduce and Reduce the Error Set

**Files:**
- Modify: `product/phone/src/main/ets/types/sdk-compatibility.d.ts`

- [ ] **Step 1: Run the same hvigor build**

Run:
`/Applications/DevEco-Studio.app/Contents/tools/node/bin/node /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw.js clean --mode module -p product=default assembleHap --analyze=normal --parallel --incremental --daemon`

Expected:
The original missing-module and missing-method errors are substantially reduced or eliminated.

- [ ] **Step 2: Inspect only the residual failures**

If errors remain, group them into:
- declaration gaps
- source-level ArkTS type issues
- real API mismatch that requires code changes

### Task 3: Fix Residual Source-Level Errors

**Files:**
- Modify only the specific files still failing after Task 2

- [ ] **Step 1: Apply the smallest source edits necessary**

Examples:
- replace implicit `any` callback parameters with explicit local types
- adjust imports only if the declaration layer cannot cover the SDK mismatch
- keep behavior identical

- [ ] **Step 2: Re-run the build**

Expected:
`COMPILE RESULT:SUCCEED` or a materially smaller, clearly categorized residual set.

