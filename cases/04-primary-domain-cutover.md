# Primary-Domain Cutover Across All Mailboxes

**Context:** A construction services company with one M365 tenant. They were replacing their primary email domain and keeping the old one as an alias for inbound mail.

## What I did

1. **DNS.** Got delegated access to the new domain's DNS through the registrar's per-domain sharing feature. Published the full M365 record set: verification TXT, MX, SPF, autodiscover, and both DKIM selector CNAMEs.
2. **DKIM.** Enabled DKIM signing in the Defender portal and confirmed it was active.
3. **Mailbox cutover.** The two-step pattern (add new SMTP, then remove/demote old) left mailboxes in conflicting intermediate states. I switched to a single **atomic** change per mailbox:
   ```powershell
   Set-Mailbox -Identity $m -WindowsEmailAddress "$local@newdomain.com"
   ```
   This sets the new primary and keeps the old address as an alias in one step.
4. **Post-cutover bounces.** A few senders got `551 5.5.1 ATTR45` NDRs. I confirmed the domain was `Authoritative` (`Get-AcceptedDomain`) and DNS was correct. The cause was **Exchange Online Protection's directory cache catching up**, not a misconfiguration. It resolved itself within minutes.
5. **Documentation.** A 4-phase cutover report with scripts, DNS tables, and the NDR analysis.

## Outcome

Cutover completed across all mailboxes; the bounces stopped on their own.

**Deferred, by agreement:**
- a DMARC `p=none` starter record
- changing sign-in UPNs to the new domain, which needs user communication and Outlook profile rebuilds

## Takeaways

- `Set-Mailbox -WindowsEmailAddress` is the safe default for primary-address changes.
- Wait 15–30 minutes before treating a single post-cutover NDR as a configuration error.
- Changing the **email** domain and changing the **sign-in** (UPN) domain are separate projects with separate user impact.

Runbook: [`domain-cutover.md`](../runbooks/domain-cutover.md)
