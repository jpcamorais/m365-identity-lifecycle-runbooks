# M365 Identity Lifecycle Runbooks

Generic, sanitised scripts and process notes from day-to-day identity and access administration on a managed service desk in a hybrid Microsoft environment (on-prem Active Directory, Entra ID, Exchange Online).

The work behind this repo is high-volume lifecycle administration: joiners, leavers, line manager and job title changes, group and distribution list membership, mailbox and calendar delegation, and application access. No client, user, group or tenant details appear here.

## Scripts

| Script | Purpose | Safety |
|---|---|---|
| [Get-UserAccessReport.ps1](scripts/Get-UserAccessReport.ps1) | Report a user's AD groups, Entra memberships and Exchange groups | Read-only |
| [Get-MailboxAccessReport.ps1](scripts/Get-MailboxAccessReport.ps1) | Report who can access a mailbox (folder permissions, full access, send-as) | Read-only |
| [Invoke-LeaverSignOut.ps1](scripts/Invoke-LeaverSignOut.ps1) | Disable the AD account and revoke Entra refresh tokens | Changes state; supports `-WhatIf` and confirmation |

## Why it matters for security

Joiner/mover/leaver control is identity security: stale access, over-permissioned accounts and active sessions after an exit are common causes of incidents. These scripts support three habits: audit before you change, make changes reversible and confirmable, and revoke sessions as well as disabling accounts.

## Notes

- Written for the AzureAD and ExchangeOnlineManagement modules. The AzureAD module is being retired by Microsoft, so a Microsoft Graph PowerShell version is a planned improvement.
- Test in a non-production tenant, or with `-WhatIf`, before use.

## Licence

MIT