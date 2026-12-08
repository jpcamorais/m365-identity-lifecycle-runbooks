<#
.SYNOPSIS
    Read-only report of a user's AD groups, Entra ID memberships and Exchange group memberships.
.DESCRIPTION
    Useful before a leaver or role change, or when comparing a new starter against a colleague.
    Sections can be skipped if the modules or rights are not available on the machine you are on.
    Requires, per section: ActiveDirectory (RSAT), AzureAD (Connect-AzureAD), ExchangeOnlineManagement (Connect-ExchangeOnline).
    The Exchange membership lookup can be slow in large tenants.
.EXAMPLE
    .\Get-UserAccessReport.ps1 -SamAccountName jsmith -UserPrincipalName jsmith@contoso.com
.EXAMPLE
    .\Get-UserAccessReport.ps1 -SamAccountName jsmith -UserPrincipalName jsmith@contoso.com -SkipAD
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$SamAccountName,
    [Parameter(Mandatory)][string]$UserPrincipalName,
    [switch]$SkipAD,
    [switch]$SkipEntra,
    [switch]$SkipExchange,
    [string]$OutputPath = ".\access-report-$SamAccountName.csv"
)

$ErrorActionPreference = 'Stop'
$report = New-Object System.Collections.Generic.List[object]

if (-not $SkipAD) {
    Get-ADPrincipalGroupMembership -Identity $SamAccountName | ForEach-Object {
        $report.Add([pscustomobject]@{ Source = 'AD'; Type = 'Group'; Name = $_.Name })
    }
}

if (-not $SkipEntra) {
    $aadUser = Get-AzureADUser -ObjectId $UserPrincipalName
    Get-AzureADUserMembership -ObjectId $aadUser.ObjectId -All $true | ForEach-Object {
        $report.Add([pscustomobject]@{ Source = 'Entra'; Type = $_.ObjectType; Name = $_.DisplayName })
    }
}

if (-not $SkipExchange) {
    $dn = (Get-Recipient -Identity $UserPrincipalName).DistinguishedName
    Get-Recipient -RecipientTypeDetails MailUniversalDistributionGroup, MailUniversalSecurityGroup `
        -Filter "Members -eq '$dn'" -ResultSize Unlimited | ForEach-Object {
        $report.Add([pscustomobject]@{ Source = 'Exchange'; Type = $_.RecipientTypeDetails; Name = $_.DisplayName })
    }
}

$report | Sort-Object Source, Name | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
Write-Host "$($report.Count) memberships written to $OutputPath"