# Microsoft 365 sign-in issue

A user can open Teams but gets an access or MFA error in Outlook.

## Checks

- Note the app, time, device, and full error message. Never ask for a password or MFA code.
- Verify the user's identity using the lab's normal process. Check that the account is active and has the expected licence and group memberships.
- Find the attempt in Entra ID sign-in logs. Check the failure reason, MFA result, and Conditional Access policy.
- Confirm the policy is enabled. A report-only policy does not block sign-ins.
- If the policy depends on device state, check the matching Intune record, compliance status, policy assignment, and last check-in.
- Fix the cause if you find a misconfiguration. Avoid adding a broad policy exclusion just to get the user in.

## Close the ticket

Ask the user to try again. Record what you checked, any change made, and whether access works. Leave credentials and verification codes out of the notes.
