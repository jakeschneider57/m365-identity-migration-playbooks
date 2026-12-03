<#
.SYNOPSIS
    Aligns on-prem AD UPNs to existing cloud UPNs so Entra soft-match merges instead of duplicating.

.DESCRIPTION
    Input CSV columns:
        SamAccountName, CloudUPN
    Validates that the UPN suffix is registered in the forest, that no other AD user already holds
    the target UPN, and optionally stamps a primary SMTP proxyAddress matching the UPN.
    Supports -WhatIf / -Confirm. Run with -WhatIf first.

.EXAMPLE
    .\Set-UpnForSoftMatch.ps1 -CsvPath .\upn-map.csv -WhatIf
.EXAMPLE
    .\Set-UpnForSoftMatch.ps1 -CsvPath .\upn-map.csv -StampPrimarySmtp
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)][string]$CsvPath,
    [switch]$StampPrimarySmtp
)

Import-Module ActiveDirectory -ErrorAction Stop

$forest   = Get-ADForest
$suffixes = @($forest.UPNSuffixes) + @($forest.RootDomain)
$map      = Import-Csv $CsvPath

foreach ($row in $map) {
    $sam    = $row.SamAccountName.Trim()
    $target = $row.CloudUPN.Trim()
    $suffix = $target.Split('@')[-1]

    if ($suffixes -notcontains $suffix) {
        Write-Warning "$sam : suffix '$suffix' is not a registered UPN suffix. Add it in Domains & Trusts first."
        continue
    }

    $user = Get-ADUser -Identity $sam -Properties proxyAddresses -ErrorAction SilentlyContinue
    if (-not $user) { Write-Warning "$sam : not found in AD"; continue }

    $holder = Get-ADUser -Filter "UserPrincipalName -eq '$target'" -ErrorAction SilentlyContinue
    if ($holder -and $holder.SamAccountName -ne $sam) {
        Write-Warning "$sam : '$target' is already used by $($holder.SamAccountName). Skipping."
        continue
    }

    if ($user.UserPrincipalName -ne $target -and $PSCmdlet.ShouldProcess($sam, "Set UPN '$($user.UserPrincipalName)' -> '$target'")) {
        Set-ADUser -Identity $user -UserPrincipalName $target
    }

    if ($StampPrimarySmtp) {
        $primary  = "SMTP:$target"
        $existing = @($user.proxyAddresses)
        if ($existing -cnotcontains $primary) {
            $dupe = Get-ADObject -Filter "proxyAddresses -eq '$primary'" -ErrorAction SilentlyContinue
            if ($dupe -and $dupe.DistinguishedName -ne $user.DistinguishedName) {
                Write-Warning "$sam : $primary already exists on $($dupe.DistinguishedName). Skipping proxy stamp."
            } elseif ($existing | Where-Object { $_ -clike 'SMTP:*' }) {
                Write-Warning "$sam : already has a different primary SMTP. Review manually."
            } elseif ($PSCmdlet.ShouldProcess($sam, "Add proxyAddress $primary")) {
                Set-ADUser -Identity $user -Add @{ proxyAddresses = $primary }
            }
        }
    }
}

Write-Host "Done. Validate with Provision on Demand before enabling the sync job." -ForegroundColor Yellow
