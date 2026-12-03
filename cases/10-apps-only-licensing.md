# Apps-Only M365 Licensing (Exchange Online Disabled)

**Context:** A manufacturer with about 25 users whose mail stays on a hosted Exchange platform. They wanted Microsoft 365 desktop apps and SharePoint **without** Exchange Online mailboxes, to control licensing cost.

## Scope pivot

The project started as a full mailbox migration:
- created a migration service account in a dedicated OU
- granted it FullAccess and ApplicationImpersonation
- began MRSProxy / migration-endpoint discovery

Then the scope changed to apps-only, so the migration endpoint, MRSProxy, and MX work was **stopped deliberately** rather than finished for no reason.

A useful fix from that phase: `Get-Mailbox | Add-MailboxPermission` failed with a serialization error over remote PowerShell. Expanding `PrimarySmtpAddress` to plain strings first and then looping solved it.

## What I did

1. Verified the custom domain with a TXT record on the DNS host.
2. Assigned Business Standard licenses with the **Exchange Online service plan (`EXCHANGE_S_STANDARD`) disabled** per user. This is done in the admin center's app list, or in bulk with PowerShell.
3. Left mail untouched on the hosted platform.

## Outcome

Users got Office apps and SharePoint with no Exchange Online mailbox, so no mail-routing conflicts and the intended license savings.

## Takeaways

- Disabling one service plan inside a license is a precise and underused cost lever.
- When the scope changes, stop the abandoned workstream cleanly and document why.
- Apps-only accounts are one source of the identity collisions in [case 03](03-hosted-exchange-identity-collisions.md). Plan for that.
