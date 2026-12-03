# External Guest Access to a SharePoint Folder

**Context:** A clinical research organization. An external collaborator couldn't open one specific SharePoint folder despite explicit permissions, while other people from the same outside organization had onboarded without trouble.

## Root causes (there were several)

1. **Conditional Access used an "authentication strength" grant** instead of the standard *Require MFA* control. A guest using a **personal Microsoft account** has no home tenant to satisfy that strength, so redemption went in circles.
2. **Broken inheritance** on the folder. Folder-level permissions weren't honored on their own, which pointed to corrupted permission metadata.
3. **Two duplicate guest objects** for the same person.
4. Sign-in kept redirecting to the consumer-account flow; a Windows Hello PIN even blocked password sign-in in a private browser window.

## What I did

- Changed the CA grant from authentication strength to standard **Require MFA**, which broke the redemption loop.
- Proved the folder problem by temporarily adding the guest to the site: site access worked, folder-only access didn't.
- After exhausting the personal-account path, issued a **fresh B2B invite to a new Gmail address** and granted **Contribute directly on the folder**, scoped correctly.
- Cleaned up the duplicate guest objects.

## Related advice from follow-up cases

- **Exchange Online won't issue tokens to guest objects.** Giving an external user access to a shared mailbox isn't supported, whatever the licensing.
- Decoded B2B redemption `RequestId` / `CorrelationId` values to trace failures in a related case.

## Outcome

Scoped folder access worked through the clean B2B path. The authentication-strength vs personal-account interaction became the reference for later guest cases.

Runbook: [`guest-access-troubleshooting.md`](../runbooks/guest-access-troubleshooting.md)
