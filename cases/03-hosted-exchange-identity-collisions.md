# Hosted-Exchange Identity Collisions & Credential Loops

**Context:** Several clients on an MSP-hosted Exchange platform (a design/print company, an RDS-based client, and others). Users kept getting credential prompts or landing in the wrong mailbox.

## Problem

A user's single work email address was tied to up to **three identity systems** at once:
1. the hosted Exchange mailbox (NTLM `DOMAIN\user`)
2. an apps-only M365 work account (`@tenant.onmicrosoft.com`, licensed for Office only)
3. sometimes a consumer Microsoft account (MSA) registered with the same address

Outlook and Office couldn't tell which one to use.

## Root causes found

- **Autodiscover** resolved to the Microsoft 365 endpoint instead of the hosted Exchange server.
- The apps-only account's sign-in verification (and in one case a consumer MSA) prompted against the hosted mailbox.
- On the RDS client, the profile's **"Always prompt for logon credentials"** setting overrode saved credentials.

## What I did

- Applied Autodiscover exclusion registry values (`ExcludeExplicitO365Endpoint`, `ExcludeHttpsRootDomain`) so Outlook found the hosted server.
- Signed Office in through the **Office-level MSAL window**, not Outlook's own Sign In button, which fails for accounts without a mailbox.
- Cleaned Credential Manager **surgically**: removed only the per-host entries and kept the SSPI, `virtualapp/didlogical`, and `SSO_POP_Device` entries that other sign-ins rely on.
- Unchecked "Always prompt for logon credentials" and set the correct logon network security.
- **Corrected my own earlier fix.** Two registry values I had tried earlier (`SignInOptions=3`, `EnableADAL=0`) de-activated Office licensing. I reverted them and documented them as unsafe.
- Wrote client reports with screenshots and a safe/unsafe registry reference table.

## Outcome

- Stable sign-in for the design/print users.
- The RDS case was matched to the "credential loop" pattern rather than the "MSAL" pattern, which pointed straight to its fix.
- Fleet-wide recommendations: inventory consumer MSAs that use work addresses, remove those aliases at the source, and deploy the Autodiscover exclusions by GPO.
- One open item: whether a true consumer MSA exists on one account was **unconfirmed**.

## Takeaways

- Build a decision tree: **MSAL-popup pattern** vs **credential-loop pattern** have different fixes.
- Never wipe Credential Manager wholesale.
- When a fix makes things worse, revert it and write it down. That note saves the next engineer.
