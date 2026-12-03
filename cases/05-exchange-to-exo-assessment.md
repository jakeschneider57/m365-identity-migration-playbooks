# Exchange 2019 → Exchange Online: Scope & Assessment

**Context:** An on-prem Exchange 2019 environment: 35 mailboxes, about 459 GB (refined to 29 in-scope mailboxes, about 441 GB). Deliverable: an executive scope document and a pre-migration assessment recommending a migration path.

## Key correction: the architecture

- **Initial assessment:** dual-forest. That would have justified third-party migration tooling.
- **What I found:** every mailbox account lived in the **same forest, under one OU**.
- **New recommendation:** a native **Hybrid Configuration Wizard (HCW) remote move**, once that OU is in Entra Connect sync scope.
  - $0 in tooling.
  - Outlook reconfigures itself through Autodiscover.
  - Less user disruption than a staged or third-party migration.

## Inventory work

`Get-Mailbox | Get-MailboxStatistics` was unreliable here:
- never-used mailboxes returned a null `TotalItemSize`
- the remote pipeline dropped its session part-way through

I fixed it by storing the mailboxes first, then iterating by DistinguishedName with try/catch around each one. That pattern is [`Get-MailboxInventory.ps1`](../scripts/Get-MailboxInventory.ps1).

## Risks flagged

- One mailbox at **97.75 GB**, close to the 100 GB Exchange Online ceiling.
- Two mailboxes over 50 GB, which need a license with a 100 GB mailbox (Exchange Online Plan 2 / E3).
- Service mailboxes using SMTP AUTH, which need moving to OAuth or another relay method.
- MX stays on the existing email security gateway, so no public MX change at cutover.
- Bandwidth: the uplink speed was used to estimate move duration.

## Outcome

The executive scope document was delivered with the corrected native-HCW recommendation, risk flags, and licensing guidance. The migration itself had **not been executed** at the time of writing.

## Takeaways

- Verify the forest topology yourself. It decides the whole migration path and budget.
- Mailbox-size limits are licensing decisions. Surface them before the project, not during it.

See [`migration-path-decision-matrix.md`](../runbooks/migration-path-decision-matrix.md).
