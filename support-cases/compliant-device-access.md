# Support case: admin blocked by device compliance

> **Type:** Simulated lab exercise. Use a fictional administrator and enrolled test device.

## Report

A lab administrator receives a message that the device must be compliant before Microsoft 365 access is allowed.

## Triage

1. Capture the app, time, device, and full error wording. Do not ask the user to share credentials or MFA codes.
2. In Entra ID sign-in logs, locate the attempt and identify the policy that actually applied, its result, and the grant control that failed.
3. Check the policy's current state and assignments. In this lab, CA003 (“Require Compliant Device for M365 Apps”) is documented as report-only, while CA006 applies MFA and compliant-device requirements to admin roles. Attribute a block only to a policy that is enabled and matched the sign-in.
4. In Intune, check that the device is assigned to the expected compliance policy, has checked in recently, and reports the reason for any non-compliant state.
5. Ask the user to sync the enrolled test device and correct the underlying requirement if appropriate. Do not wipe or retire the device, or disable a broad Conditional Access policy, as a first-line fix.

## Verify and document

Retry the same sign-in and confirm the expected policy result in the log. Record the device status, relevant policy, correction, and outcome. Escalate if the policy result and configured state do not agree.

## Lab notes

The scenario reflects the policy states described in this repository. Recheck them in the sandbox before using the exercise, since lab configuration can change.
