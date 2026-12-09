<#
.SYNOPSIS
    Exposes the GitHub token persisted by checkout as a secret pipeline variable.

.DESCRIPTION
    A checkout step with persistCredentials stores the GitHub service connection credentials as a git
    http.<url>.extraheader. This script extracts the token from that header so tools that call the GitHub
    API (such as @semantic-release/github) can use it.

.PARAMETER VariableName
    Name of the secret pipeline variable to set.
#>
[CmdletBinding()]
param(
    [string] $VariableName = 'GitHubToken'
)

$ErrorActionPreference = 'Stop'

$url = git remote get-url origin
$header = git config --get "http.$url.extraheader"
if ($LASTEXITCODE -ne 0 -or -not $header) {
    throw "No persisted GitHub credentials found for $url. Is persistCredentials set on checkout?"
}

$authorization = ($header -ireplace '^AUTHORIZATION:\s*', '').Trim()
$scheme, $value = $authorization -split '\s+', 2
switch ($scheme) {
    'basic' {
        # "basic base64(<user>:<token>)"
        $token = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($value)).Split(':', 2)[1]
    }
    { $_ -in 'bearer', 'token' } { $token = $value }
    default { throw "Unsupported authorization scheme in persisted GitHub credentials: $scheme" }
}

if (-not $token) {
    throw 'Could not read a token from the persisted GitHub credentials.'
}

Write-Host "##vso[task.setvariable variable=$VariableName;issecret=true]$token"
Write-Host "Set secret variable $VariableName from the persisted GitHub credentials."
