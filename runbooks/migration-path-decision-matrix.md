# Migration Path Decision Matrix (Exchange → Exchange Online)

| Factor | Hybrid (HCW) remote move | Cutover / staged | Third-party tool |
|---|---|---|---|
| Same forest, AD synced to Entra | **Best fit** | Possible | Unnecessary cost |
| Separate forest / no trust | Not possible | Possible | **Best fit** |
| Outlook profile rebuild | No (Autodiscover redirects) | Usually yes | Depends on tool |
| Tooling cost | $0 | $0 | Per-mailbox licensing |
| Can move in batches with rollback | Yes | Limited | Yes |
| Free/busy & mail flow during coexistence | Yes | Limited | Tool-dependent |

## Pre-migration checks
- [ ] Forest topology confirmed by inspection, not assumed.
- [ ] Mailbox inventory: size, item count, last logon ([`Get-MailboxInventory.ps1`](../scripts/Get-MailboxInventory.ps1)).
- [ ] Mailboxes > 50 GB → license with 100 GB quota; near 100 GB → archive or clean up first.
- [ ] Service accounts / devices using SMTP AUTH → plan OAuth, a relay connector, or direct send.
- [ ] MX: stays on the filtering gateway, or moves? Decide before cutover day.
- [ ] Bandwidth estimate: total GB ÷ realistic throughput, plus a buffer.
