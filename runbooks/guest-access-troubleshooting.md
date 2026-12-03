# Runbook: External Guest Can't Access a Resource

Work top to bottom.

1. **Duplicate guests?** Search Entra for the guest's email. More than one object → keep one, remove the others.
2. **Redemption state.** Is the invitation *Accepted*? If stuck, check the sign-in logs and the `RequestId` / `CorrelationId` of the failure.
3. **Account type.** Work/school account in another tenant, personal Microsoft account, or Google/email one-time passcode?
4. **Conditional Access.**
   - Does a policy targeting guests use **authentication strength**? Personal Microsoft accounts often can't satisfy it, which causes a loop. Test with the standard *Require MFA* grant.
   - Check cross-tenant access settings (inbound trust of MFA/device claims).
5. **The resource itself.**
   - SharePoint: does the folder have broken inheritance? Test with site-level access. If site access works but folder-only doesn't, re-create the folder permission or move the content.
   - Is external sharing allowed at both the tenant and site level?
6. **Known limits.**
   - Guests can't get Exchange Online tokens, so no access to shared mailboxes. Use a shared calendar, a Microsoft 365 group, or a member account instead.
7. **Clean fallback:** a fresh B2B invite to a different address (for example a Gmail account using the one-time passcode or Google federation), with permissions granted directly on the target.
