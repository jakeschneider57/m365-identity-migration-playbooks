# Runbook: M365 Primary Email Domain Cutover

## Before
- [ ] Add and verify the new domain in the tenant.
- [ ] Publish MX, SPF, autodiscover, and both DKIM selector CNAMEs. If there's a filtering gateway, MX points there instead.
- [ ] Enable DKIM signing and confirm it's active.
- [ ] Add a DMARC record starting at `p=none` with reporting.
- [ ] Decide separately whether **sign-in UPNs** change too; that needs user comms and profile rebuilds.

## Cutover
```powershell
# Atomic: new primary in, old primary becomes an alias
Get-Mailbox -ResultSize Unlimited -RecipientTypeDetails UserMailbox | ForEach-Object {
    $local = $_.PrimarySmtpAddress.ToString().Split('@')[0]
    Set-Mailbox -Identity $_.Identity -WindowsEmailAddress "$local@newdomain.com" -WhatIf
}
```
Remove `-WhatIf` once the preview looks right. Repeat for shared mailboxes and groups as needed.

## After
- [ ] Send test mail both ways, from inside and outside.
- [ ] Expect possible `5.5.1 ATTR45`-type NDRs for 15–30 minutes while EOP's directory cache converges. Confirm `Get-AcceptedDomain` shows `Authoritative` before treating them as config errors.
- [ ] Update signatures, printers/scanners, and any app that sends mail as the old address.
