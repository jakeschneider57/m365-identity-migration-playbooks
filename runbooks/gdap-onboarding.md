# Runbook: GDAP Customer Onboarding

1. **Reseller relationship.** Partner Center → Customers → *Request a reseller relationship*. Send the link; the customer's Global Admin accepts. The customer now appears in Partner Center.
2. **GDAP request.** Customer → *Admin relationships* → *Request admin relationship*.
   - Duration: 730 days, auto-extend on.
   - Roles: scoped, not Global Admin. Example set:

| Role | AdminAgents | HelpdeskAgents |
|---|---|---|
| User Administrator | ✓ | ✓ |
| Helpdesk Administrator | ✓ | ✓ |
| License Administrator | ✓ | ✓ |
| Exchange Administrator | ✓ | |
| Teams Administrator | ✓ | |
| SharePoint Administrator | ✓ | |
| Security Administrator | ✓ | |
| Conditional Access Administrator | ✓ | |
| Authentication Administrator | ✓ | ✓ |
| Cloud Device Administrator | ✓ | |

3. The customer accepts the GDAP link (a second, separate acceptance).
4. **Assign security groups** to roles on the relationship.
5. **Verify:** relationship status = *Active*; an agent can open the customer's admin center with only the expected roles.
6. Record the relationship end date and auto-extend status in the customer record.
