# Hybrid Identity Merge with Entra Cloud Sync

**Context:** A manufacturer with an on-prem AD forest (non-routable `.int` domain), about 23 in-scope users, and existing cloud accounts. Mail lived on a hosted Exchange platform, not Exchange Online. Role: project owner.

## Problem

Unify on-prem logon and M365 passwords **without creating duplicate users**. Every existing cloud account had to merge with its on-prem object and keep its UPN on the verified domain.

## Root cause / key decision

- Entra soft-match can use **SMTP** (proxyAddresses) or **UPN**. Because mail wasn't in Exchange Online, most cloud accounts had empty `proxyAddresses`, so **UPN was the only reliable match key.**
- The on-prem UPNs were `user@domain.int`. Syncing as-is would miss the match *and* rewrite the cloud UPN to `.onmicrosoft.com`.
- Fix: register the routable suffix, then align each on-prem UPN to the **exact** cloud UPN before sync.

## What I did

1. **Pre-flight.** Confirmed every in-scope cloud account had `DirSyncEnabled = False` and no ImmutableID (eligible for soft-match). Ran `Get-Mailbox` in Exchange Online: not found, which confirmed UPN-only matching.
2. **Attribute prep.**
   - Added the routable domain as a UPN suffix (AD Domains & Trusts).
   - Bulk-rewrote on-prem UPNs from a CSV, with an override table for users whose local part differed between on-prem and cloud (see [`Set-UpnForSoftMatch.ps1`](../scripts/Set-UpnForSoftMatch.ps1)).
   - Stamped primary `SMTP:` proxyAddresses as a backup match key, after a duplicate-proxy pre-check.
3. **Cloud Sync.** Installed the provisioning agent (gMSA) on a domain-joined server. Scoped it to the users OU by full DN (not the built-in `CN=Users` container), enabled Password Hash Sync, and set an accidental-deletion threshold.
4. **Validation gate.** Ran **Provision on Demand** against a known account and confirmed the result was *match / update existing*, not *create*, before enabling the job.
5. **Privileged accounts.** Kept the Global Admin / break-glass account out of sync scope. Entra's hard-match hardening blocks on-prem objects from taking over privileged cloud accounts, and break-glass should stay cloud-only anyway.

## Outcome

- Provision on Demand confirmed clean single-object merges with the verified-domain UPN preserved.
- Two cloud-only users with no on-prem object were flagged to stay cloud-managed.
- Full-fleet enablement was **in progress** at the time of writing.

## Takeaways

- Decide the match key *before* touching anything. If mailboxes aren't in EXO, SMTP soft-match probably won't work.
- Provision on Demand is the cheapest possible test. Never enable a sync job without it.
- Break-glass accounts never sync.

Runbook: [`hybrid-merge-soft-match.md`](../runbooks/hybrid-merge-soft-match.md)
