<#
.SYNOPSIS
    Adds secondary-domain aliases (smtp:local@secondary) to AD users, derived from their primary address.

.DESCRIPTION
    For hybrid environments where recipient attributes are mastered on-prem. For each user in the
    OU whose primary SMTP is on -PrimaryDomain, adds a lowercase 'smtp:' alias on -SecondaryDomain.
    Pre-checks: whitespace in existing values, and whether the alias already exists anywhere in AD.
    Supports -WhatIf. Run a delta sync afterwards and confirm the tenant routing address remains.

    Note: if an on-prem Exchange server applies email address policies, use Set-RemoteMailbox
    instead of editing proxyAddresses directly.

.EXAMPLE
    .\Add-SecondaryDomainProxyAddresses.ps1 -SearchBase "OU=Staff,DC=corp,DC=local" `
        -PrimaryDomain contoso.com -SecondaryDomain contoso.io -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$SearchBase,
    [Parameter(Mandatory)][string]$PrimaryDomain,
    [Parameter(Mandatory)][string]$SecondaryDomain
)

Import-Module ActiveDirectory -ErrorAction Stop

$users = Get-ADUser -SearchBase $SearchBase -Filter * -Properties proxyAddresses
$added = 0; $skipped = 0

foreach ($u in $users) {
    $primary = @($u.proxyAddresses) | Where-Object { $_ -clike 'SMTP:*' } | Select-Object -First 1
    if (-not $primary) { continue }

    $ws = @($u.proxyAddresses | Where-Object { $_ -ne $_.Trim() -or $_ -match ':\s' })
    if ($ws) { Write-Warning "$($u.SamAccountName): whitespace in proxyAddresses, fix first: $($ws -join '; ')"; $skipped++; continue }

    $address = $primary.Substring(5)
    if ($address.Split('@')[-1] -ne $PrimaryDomain) { continue }

    $alias = "smtp:{0}@{1}" -f $address.Split('@')[0].ToLower(), $SecondaryDomain
    if (@($u.proxyAddresses) -contains $alias) { continue }

    $owner = Get-ADObject -Filter "proxyAddresses -eq '$alias'" -ErrorAction SilentlyContinue
    if ($owner) { Write-Warning "$($u.SamAccountName): $alias already on $($owner.DistinguishedName)"; $skipped++; continue }

    if ($PSCmdlet.ShouldProcess($u.SamAccountName, "Add $alias")) {
        Set-ADUser -Identity $u -Add @{ proxyAddresses = $alias }
        $added++
    }
}

Write-Host "Added: $added  Skipped: $skipped" -ForegroundColor Cyan
Write-Host "Next: Start-ADSyncSyncCycle -PolicyType Delta, then confirm @<tenant>.mail.onmicrosoft.com is still present." -ForegroundColor Yellow
