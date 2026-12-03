# Municipal M365 → Google Workspace Migration

**Context:** A small municipal government office, about 15 staff, moving from Microsoft 365 to Google Workspace. Public-records (Right-to-Know) requests require **Google Vault** for retention and eDiscovery. Role: project owner.

## Licensing design (cost-tiered, compliance-driven)

| Group | License | Why |
|---|---|---|
| Two officials | Business Plus (includes Vault) | Records-request and retention obligations |
| Staff | Business Starter, email-only, in a restricted OU | Lower cost; Vault add-on evaluated separately |

Tip learned: **turn off OU auto-licensing before creating free Cloud Identity admin accounts**, or they consume paid licenses.

## Discovery

- Parsed the M365 user export (CSV with a UTF-8 BOM) and separated internal users from guests (`#EXT#` in the UPN = external guest).
- Found dependencies that **can't** move to Google: an ERP tie-in and a document-archive system account. These were flagged so nobody was surprised later.
- Designed a "Users" Shared Drive that mirrors the server's home folders, with per-user isolation.

## Blockers

1. The existing M365 subscription didn't include the right services, so the decision was to rebuild the Google side on a proper Business plan.
2. After the old Google subscription was removed, Google reported **"domain already in use"**, and the self-service recovery path looped.
3. A workaround verification on a different domain was blocked by that domain's own DNS problems. Fallback: **HTML/meta-tag verification** instead of DNS TXT.
4. Recommended escalating the domain lock through a **Google Workspace reseller/partner**, since unsubscribed accounts can't reach that support path.

## Status

- Users provisioned in the new tenant.
- Content migration scoped to 5 mailboxes, **in progress**.
- Domain-conflict resolution pending partner escalation.

## Takeaways

- Phase it: discovery → licensing design → tenant setup → verification → cutover.
- Compliance needs (Vault) should drive the license tiers, not the other way around.
- Know your escalation paths *before* you delete a subscription.
