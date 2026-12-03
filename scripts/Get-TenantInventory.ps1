<#
.SYNOPSIS
Exports a small read-only Microsoft Entra inventory for lab documentation.
.DESCRIPTION
Uses Microsoft Graph delegated read scopes only. Output files can contain
personal data; keep them local and do not commit them to the repository.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter()]
    [string] $OutputDirectory = (Join-Path (Get-Location) "inventory")
)

$ErrorActionPreference = "Stop"
$requiredModules = @(
    "Microsoft.Graph.Authentication",
    "Microsoft.Graph.Users",
    "Microsoft.Graph.Groups"
)
foreach ($moduleName in $requiredModules) {
    if (-not (Get-Module -ListAvailable -Name $moduleName)) {
        throw "Missing $moduleName. Install Microsoft.Graph first."
    }
    Import-Module $moduleName -ErrorAction Stop
}

$scopes = @("User.Read.All", "Group.Read.All")
$connectedBefore = $null -ne (Get-MgContext)
if (-not $connectedBefore) {
    Connect-MgGraph -Scopes $scopes -NoWelcome
}

try {
    $users = Get-MgUser -All -Property Id,DisplayName,UserPrincipalName,AccountEnabled,Department,JobTitle |
        Select-Object Id,DisplayName,UserPrincipalName,AccountEnabled,Department,JobTitle
    $groups = Get-MgGroup -All -Property Id,DisplayName,GroupTypes,SecurityEnabled,MailEnabled |
        Select-Object Id,DisplayName,GroupTypes,SecurityEnabled,MailEnabled

    if ($PSCmdlet.ShouldProcess($OutputDirectory, "Export directory inventory CSV files")) {
        New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null
        $users | Export-Csv -Path (Join-Path $OutputDirectory "users.csv") -NoTypeInformation -Encoding utf8
        $groups | Export-Csv -Path (Join-Path $OutputDirectory "groups.csv") -NoTypeInformation -Encoding utf8
        Write-Output "Exported $($users.Count) users and $($groups.Count) groups to $OutputDirectory"
    }
}
finally {
    if (-not $connectedBefore) {
        Disconnect-MgGraph | Out-Null
    }
}
