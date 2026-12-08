<#
.SYNOPSIS
    Disables the on-prem AD account and/or revokes Entra ID refresh tokens for a leaver.
.DESCRIPTION
    Each part is a separate switch because on-prem AD and Entra are often managed from different machines.
    Supports -WhatIf and asks for confirmation before each change.
    Requires: ActiveDirectory module for -OnPrem, AzureAD module (Connect-AzureAD) for -Cloud.
    Note: revoking refresh tokens ends existing sessions but does not disable the account by itself.
.EXAMPLE
    .\Invoke-LeaverSignOut.ps1 -SamAccountName jsmith -OnPrem -WhatIf
.EXAMPLE
    .\Invoke-LeaverSignOut.ps1 -UserPrincipalName jsmith@contoso.com -Cloud
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [string]$SamAccountName,
    [string]$UserPrincipalName,
    [switch]$OnPrem,
    [switch]$Cloud
)

$ErrorActionPreference = 'Stop'

if (-not ($OnPrem -or $Cloud)) { throw 'Specify -OnPrem, -Cloud or both.' }

if ($OnPrem) {
    if (-not $SamAccountName) { throw '-SamAccountName is required with -OnPrem.' }
    if ($PSCmdlet.ShouldProcess($SamAccountName, 'Disable AD account')) {
        Disable-ADAccount -Identity $SamAccountName
        Write-Host "Disabled AD account: $SamAccountName"
    }
}

if ($Cloud) {
    if (-not $UserPrincipalName) { throw '-UserPrincipalName is required with -Cloud.' }
    $user = Get-AzureADUser -ObjectId $UserPrincipalName
    if ($PSCmdlet.ShouldProcess($UserPrincipalName, 'Revoke all Entra ID refresh tokens')) {
        Revoke-AzureADUserAllRefreshToken -ObjectId $user.ObjectId | Out-Null
        Write-Host "Revoked refresh tokens: $UserPrincipalName"
    }
}