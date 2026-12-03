# GDAP Partner-Tenant Onboarding

**Context:** A new customer tenant had to be brought into the MSP's Microsoft Partner Center with **Granular Delegated Admin Privileges (GDAP)**.

## The procedural catch

It takes **two separate links, each accepted by the customer**:
1. a **reseller relationship** link, which puts the customer into Partner Center at all
2. a **GDAP admin-relationship** link, which grants the scoped roles

## What I did

- Sent the reseller link, then the GDAP request with the maximum duration (730 days) and **auto-extend**.
- Requested **scoped roles instead of Global Admin**:
  - User, Exchange, Teams, SharePoint, Helpdesk, and License Administrator
  - Security, Conditional Access, Authentication, and Cloud Device Administrator
- Mapped security groups:
  - **AdminAgents** → all requested roles
  - **HelpdeskAgents** → a helpdesk-level subset
- Verified the relationship showed **Active**.
- Wrote a branded runbook with role tables and a verification checklist, and added it to the team knowledge base.

## Takeaways

- Least privilege applies to your own MSP access too. Global Admin through GDAP is rarely needed.
- Group-to-role mapping is where tiered access lives. Design it once, reuse it for every customer.

Runbook: [`gdap-onboarding.md`](../runbooks/gdap-onboarding.md)
