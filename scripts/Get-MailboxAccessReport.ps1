<#
.SYNOPSIS
    Read-only report of who has access to a mailbox: folder permissions, full access and send-as.
.DESCRIPTION
    Requires ExchangeOnlineManagement (Connect-ExchangeOnline).
    Folder names are localised; change -Folders if the mailbox uses another language.
.EXAMPLE
    .\Get-MailboxAccessReport.ps1 -Mailbox shared.mailbox@contoso.com
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Mailbox,
    [string[]]$Folders = @('Calendar', 'Inbox'),
    [string]$OutputPath = ".\mailbox-access-report.csv"
)

$ErrorActionPreference = 'Stop'
$report = New-Object System.Collections.Generic.List[object]

foreach ($f in $Folders) {
    Get-MailboxFolderPermission -Identity "${Mailbox}:\$f" | ForEach-Object {
        $report.Add([pscustomobject]@{
            Type = "FolderPermission:$f"; User = $_.User.DisplayName; Rights = ($_.AccessRights -join ', ') })
    }
}

Get-MailboxPermission -Identity $Mailbox | Where-Object { -not $_.IsInherited -and $_.User -ne 'NT AUTHORITY\SELF' } | ForEach-Object {
    $report.Add([pscustomobject]@{ Type = 'FullAccess'; User = $_.User; Rights = ($_.AccessRights -join ', ') })
}

Get-RecipientPermission -Identity $Mailbox | Where-Object { $_.Trustee -ne 'NT AUTHORITY\SELF' } | ForEach-Object {
    $report.Add([pscustomobject]@{ Type = 'SendAs'; User = $_.Trustee; Rights = ($_.AccessRights -join ', ') })
}

$report | Export-Csv -Path $OutputPath -NoTypeInformation -Encoding UTF8
Write-Host "$($report.Count) entries written to $OutputPath"