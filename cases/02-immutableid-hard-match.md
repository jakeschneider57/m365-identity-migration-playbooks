# ImmutableID Hard-Match & Duplicate-Object Cleanup

**Context:** Two separate escalations: a non-profit and a religious organization, both running hybrid AD with Entra Connect.

## Case A: user shows `@tenant.onmicrosoft.com` instead of the company domain

**Root cause**
- The cloud account was created **before** directory sync, so it was never linked to the on-prem object (no ImmutableID).
- The on-prem user also had a malformed proxyAddress, `SMTP: user@domain` (with a stray space), which blocked primary-address matching.

**What I did**
1. Computed the ImmutableID from the AD ObjectGUID:
   `[Convert]::ToBase64String((Get-ADUser user).ObjectGUID.ToByteArray())`
2. Stamped it on the cloud user with Microsoft Graph (`Update-MgUser -OnPremisesImmutableId`). The legacy MSOnline module failed on authentication/TLS, so I switched to Graph.
3. Removed the malformed proxyAddress and forced a delta sync (`Start-ADSyncSyncCycle -PolicyType Delta`).

**Outcome:** after sync, the primary address showed the company domain. Script: [`Set-ImmutableIdHardMatch.ps1`](../scripts/Set-ImmutableIdHardMatch.ps1)

## Case B: sync error, "another object with the same value"

**Root cause:** two Entra objects claimed the same proxy address: one synced from AD, one cloud-only (Source = cloud, ImmutableID "not available"). Entra Connect can't reconcile two objects with one address.

**What I did:** identified the cloud-only duplicate, advised backing up its mailbox and OneDrive **first**, then deleting it so the on-prem object could sync cleanly, followed by a delta sync.

## Takeaways

- Order of operations matters: an account created in the cloud before sync needs a hard-match.
- Whitespace in a proxyAddress is invisible in most UIs and breaks matching. Check for it.
- Before deleting a duplicate, back up its data. The duplicate is often the one people were actually using.
