# M365 Identity & Migration Playbooks

Real-world identity and migration work from an MSP Tier 3 engineering role: hybrid identity merges, sync-error reconciliation, domain cutovers, migration planning, partner (GDAP) onboarding, and guest-access troubleshooting.

Each case follows the same shape: **context → problem → root cause → what I did → outcome → takeaway.** The runbooks and scripts are the reusable parts I built along the way.

> **Confidentiality:** Client names, domains, user names, and tenant details are removed or generalized. Industries are kept for context only. Scripts are generic and contain no client data.

## Cases

| # | Case | Core skills |
|---|---|---|
| 01 | [Hybrid identity merge with Entra Cloud Sync](cases/01-cloud-sync-soft-match-merge.md) | Cloud Sync, soft-match, UPN engineering, change gating |
| 02 | [ImmutableID hard-match & duplicate-object cleanup](cases/02-immutableid-hard-match.md) | Entra Connect, Graph PowerShell, proxyAddresses |
| 03 | [Hosted-Exchange identity collisions & credential loops](cases/03-hosted-exchange-identity-collisions.md) | Autodiscover, MSAL, Credential Manager |
| 04 | [Primary-domain cutover across all mailboxes](cases/04-primary-domain-cutover.md) | Exchange Online, DNS, NDR diagnosis |
| 05 | [Exchange 2019 → Exchange Online scope & assessment](cases/05-exchange-to-exo-assessment.md) | Migration planning, capacity/licensing |
| 06 | [Municipal M365 → Google Workspace migration](cases/06-m365-to-google-workspace.md) | Google Workspace, Vault, licensing design |
| 07 | [GDAP partner-tenant onboarding](cases/07-gdap-onboarding.md) | Partner Center, least-privilege roles |
| 08 | [External guest access to SharePoint](cases/08-b2b-guest-conditional-access.md) | Entra B2B, Conditional Access, SharePoint |
| 09 | [Hybrid secondary email domain](cases/09-hybrid-secondary-domain.md) | AD proxyAddresses, DKIM/DMARC, hybrid Exchange |
| 10 | [Apps-only M365 licensing (Exchange disabled)](cases/10-apps-only-licensing.md) | License app plans, scope management |

## Runbooks

- [Hybrid merge (soft-match) runbook](runbooks/hybrid-merge-soft-match.md)
- [Domain cutover runbook](runbooks/domain-cutover.md)
- [Migration path decision matrix](runbooks/migration-path-decision-matrix.md)
- [GDAP onboarding runbook](runbooks/gdap-onboarding.md)
- [Guest access troubleshooting](runbooks/guest-access-troubleshooting.md)

## Scripts

All scripts that change anything support `-WhatIf` (PowerShell `ShouldProcess`). Run with `-WhatIf` first.

| Script | Purpose |
|---|---|
| [`Get-MailboxInventory.ps1`](scripts/Get-MailboxInventory.ps1) | Exchange mailbox sizes/item counts, resilient to null sizes and session drops. Read-only. |
| [`Set-UpnForSoftMatch.ps1`](scripts/Set-UpnForSoftMatch.ps1) | CSV-driven on-prem UPN alignment to existing cloud UPNs before sync. |
| [`Set-ImmutableIdHardMatch.ps1`](scripts/Set-ImmutableIdHardMatch.ps1) | Computes ImmutableID from the AD ObjectGUID and stamps the cloud user. |
| [`Add-SecondaryDomainProxyAddresses.ps1`](scripts/Add-SecondaryDomainProxyAddresses.ps1) | Derives secondary-domain aliases from existing primary addresses. |

## License

MIT. See [LICENSE](LICENSE).
