# Hybrid Secondary Email Domain

**Context:** A biotech company in hybrid M365 with two domains in one tenant (a primary and a newer secondary), with email filtering in front of Exchange Online. Goal: make the secondary domain fully usable: aliases, DKIM, DMARC, and send-as.

## Root causes found

- The **DKIM CNAME** in Cloudflare was missing its leading underscore and was set to **Proxied**. Both break DKIM.
- In hybrid, **recipient attributes are owned on-prem.** Changes made in Exchange Online get overwritten or refused; aliases have to be added in AD.
- **ADSI Edit** stages multi-valued edits in memory until you commit them, and silently keeps trailing whitespace. Both caused bad entries.

## What I did

1. Fixed the DKIM record (underscore, **DNS only**, not proxied).
2. Pointed the DMARC `rua` address at a mailbox **in the same domain**, so no cross-domain authorization record (RFC 7489) was needed.
3. Enabled org-wide **send from alias** in Exchange Online.
4. Replaced manual ADSI Edit work with a guarded bulk `Set-ADUser` loop: [`Add-SecondaryDomainProxyAddresses.ps1`](../scripts/Add-SecondaryDomainProxyAddresses.ps1). It:
   - derives each new `smtp:` alias (lowercase = secondary) from the user's existing primary address
   - supports `-WhatIf` and OU scoping
   - pre-checks for duplicates and whitespace
5. Ran a delta sync and confirmed the `@tenant.mail.onmicrosoft.com` routing address survived.

## Outcome

Secondary-domain aliasing, DKIM, DMARC, and send-as were configured, and the bulk method was handed over.

**Open item:** whether a live on-prem Exchange server applies an email-address policy. If it does, `Set-RemoteMailbox` is the correct tool instead of editing proxyAddresses directly.

## Takeaways

- In hybrid, ask "where is this attribute mastered?" before changing it.
- Proxied CNAMEs break DKIM. Every DKIM CNAME must be DNS-only.
