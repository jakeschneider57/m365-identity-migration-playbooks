<#
.SYNOPSIS
    Hard-matches a cloud-only Entra user to its on-prem AD user by stamping the ImmutableID.

.DESCRIPTION
    ImmutableID = base64 of the AD ObjectGUID (the default sourceAnchor for Entra Connect when
    ms-DS-ConsistencyGuid is empty or equal to ObjectGUID). Uses Microsoft Graph PowerShell.
    Requires: ActiveDirectory module, Microsoft.Graph.Users, scope User.ReadWrite.All.
    Supports -WhatIf. Run a delta sync afterwards.

.EXAMPLE
    .\Set-ImmutableIdHardMatch.ps1 -SamAccountName jdoe -CloudUpn jdoe@contoso.com -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)][string]$SamAccountName,
    [Parameter(Mandatory)][string]$CloudUpn
)

Import-Module ActiveDirectory -ErrorAction Stop

$ad = Get-ADUser -Identity $SamAccountName -Properties 'mS-DS-ConsistencyGuid', proxyAddresses
$immutableId = [Convert]::ToBase64String($ad.ObjectGUID.ToByteArray())

if ($ad.'mS-DS-ConsistencyGuid') {
    $cg = [Convert]::ToBase64String([byte[]]$ad.'mS-DS-ConsistencyGuid')
    if ($cg -ne $immutableId) {
        Write-Warning "mS-DS-ConsistencyGuid differs from ObjectGUID. Your sync may use it as the anchor; using it instead."
        $immutableId = $cg
    }
}

# Malformed proxyAddresses (e.g. 'SMTP: user@x' with whitespace) block matching
$bad = @($ad.proxyAddresses | Where-Object { $_ -match '^\s|\s$|:\s' })
if ($bad) { Write-Warning ("Malformed proxyAddresses on {0}: {1}" -f $SamAccountName, ($bad -join '; ')) }

if (-not (Get-MgContext)) { Connect-MgGraph -Scopes 'User.ReadWrite.All' -NoWelcome }
$cloud = Get-MgUser -UserId $CloudUpn -Property Id, UserPrincipalName, OnPremisesImmutableId, OnPremisesSyncEnabled

if ($cloud.OnPremisesSyncEnabled) {
    Write-Warning "$CloudUpn is already synced. Hard-match is not needed (or the wrong object is linked)."
    return
}

Write-Host ("AD user      : {0}`nCloud user   : {1}`nCurrent ID   : {2}`nNew ID       : {3}" -f `
    $ad.UserPrincipalName, $cloud.UserPrincipalName, $cloud.OnPremisesImmutableId, $immutableId)

if ($PSCmdlet.ShouldProcess($CloudUpn, "Set OnPremisesImmutableId = $immutableId")) {
    Update-MgUser -UserId $cloud.Id -OnPremisesImmutableId $immutableId
    Write-Host "Stamped. Now run on the sync server: Start-ADSyncSyncCycle -PolicyType Delta" -ForegroundColor Green
}
