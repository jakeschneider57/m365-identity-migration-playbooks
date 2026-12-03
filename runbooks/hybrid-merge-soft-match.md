# Runbook: Hybrid Merge (Soft-Match) with Entra Cloud Sync or Connect

Goal: link existing cloud accounts to their on-prem AD objects **in place**, with no duplicate users.

## 1. Decide the match key
| Situation | Match key |
|---|---|
| Mailboxes in Exchange Online, primary SMTP populated | SMTP (proxyAddresses) |
| No EXO mailboxes / empty proxyAddresses | **UPN** |
| Cloud account already has an ImmutableID or was synced before | Hard-match (ImmutableID) |

Check each cloud user: `DirSyncEnabled` must be false/empty and `OnPremisesImmutableId` empty for soft-match.

## 2. Prepare attributes on-prem
- [ ] Add the routable domain as a UPN suffix (Domains & Trusts).
- [ ] Set each on-prem UPN to the **exact** cloud UPN; keep an override table for name differences.
- [ ] Optionally stamp `SMTP:primary@domain` in proxyAddresses as a second key.
- [ ] Pre-check: no duplicate proxyAddresses, no whitespace, no second user with the same UPN.

## 3. Exclude what must not sync
- [ ] Global Admin / break-glass accounts stay cloud-only and out of scope.
- [ ] Service accounts and built-in objects stay out of scope.

## 4. Configure sync
- [ ] Scope to the users OU by **full DN** (not `CN=Users`).
- [ ] Enable Password Hash Sync.
- [ ] Set an accidental-deletion threshold.

## 5. Gate
- [ ] **Provision on Demand** for one known user. Expected: *match / update*, not *create*.
- [ ] Only then enable the job; review the provisioning logs after the first cycle.

## 6. After
- [ ] Spot-check in Entra: `On-premises sync enabled = Yes`, UPN unchanged.
- [ ] Tell users their password is now their domain password.
