# Device compliance blocks an admin sign-in

A test administrator sees a message saying the device must be compliant before they can access Microsoft 365.

## Checks

- Note the app, time, device, and full error. Don't ask for credentials or MFA codes.
- Find the attempt in Entra ID sign-in logs and check which Conditional Access policy applied and which requirement failed.
- Check the policy's current state and assignments in the tenant. In this lab, CA003 (“Require Compliant Device for M365 Apps”) is report-only; CA006 applies MFA and device-compliance requirements to admin roles. Only an enabled policy that matched the sign-in can explain a block.
- In Intune, check the device's compliance status, assigned policy, last check-in, and any reported reason for non-compliance.
- Ask the user to sync the test device and address the requirement that's failing. Don't wipe the device or disable a broad policy as a first step.

## Close the ticket

Retry the sign-in and confirm the result in Entra logs. Record the policy, device status, fix, and outcome. If the policy result doesn't match the tenant configuration, escalate it.
