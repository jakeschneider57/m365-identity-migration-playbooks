<#
.SYNOPSIS
    Exchange mailbox inventory (size, item count, last logon, type) for migration planning. Read-only.

.DESCRIPTION
    Run in the Exchange Management Shell (on-prem) or an Exchange Online session.
    Collects mailboxes FIRST, then queries statistics one by one by DistinguishedName inside
    try/catch. Piping Get-Mailbox straight into Get-MailboxStatistics can drop the remote session
    part-way, and never-used mailboxes return a null TotalItemSize, which breaks naive math.

.EXAMPLE
    .\Get-MailboxInventory.ps1 -OutCsv .\mailbox-inventory.csv
#>
[CmdletBinding()]
param(
    [string]$OutCsv = ".\mailbox-inventory.csv",
    [int]$LargeGB = 50,
    [int]$CeilingGB = 100
)

function ConvertTo-GB($size) {
    if ($null -eq $size) { return 0 }
    # "1.23 GB (1,320,702,976 bytes)" -> bytes, works for both deserialized and live values
    $text = $size.ToString()
    if ($text -match '\(([\d,]+) bytes\)') { return [math]::Round(([double]($Matches[1] -replace ',', '')) / 1GB, 2) }
    return 0
}

$mailboxes = @(Get-Mailbox -ResultSize Unlimited | Select-Object DisplayName, PrimarySmtpAddress, RecipientTypeDetails, DistinguishedName)
Write-Host "Found $($mailboxes.Count) mailboxes. Collecting statistics..." -ForegroundColor Cyan

$rows = foreach ($m in $mailboxes) {
    $stats = $null
    try {
        $stats = Get-MailboxStatistics -Identity $m.DistinguishedName -ErrorAction Stop
    } catch {
        Write-Warning "No statistics for $($m.PrimarySmtpAddress) (never logged on?): $($_.Exception.Message)"
    }
    $gb = if ($stats) { ConvertTo-GB $stats.TotalItemSize } else { 0 }
    $flag = if ($gb -ge ($CeilingGB * 0.9)) { 'NEAR CEILING' } elseif ($gb -ge $LargeGB) { 'LARGE (needs 100 GB plan)' } else { '' }
    [pscustomobject]@{
        DisplayName = $m.DisplayName
        Address     = "$($m.PrimarySmtpAddress)"
        Type        = "$($m.RecipientTypeDetails)"
        SizeGB      = $gb
        Items       = if ($stats) { $stats.ItemCount } else { 0 }
        LastLogon   = if ($stats) { $stats.LastLogonTime } else { $null }
        Flag        = $flag
    }
}

$rows | Sort-Object SizeGB -Descending | Export-Csv $OutCsv -NoTypeInformation
$total = ($rows | Measure-Object SizeGB -Sum).Sum
Write-Host ("{0} mailboxes, {1:N1} GB total. Saved to {2}" -f $rows.Count, $total, $OutCsv) -ForegroundColor Green
$rows | Where-Object Flag | Format-Table DisplayName, SizeGB, Flag -AutoSize
