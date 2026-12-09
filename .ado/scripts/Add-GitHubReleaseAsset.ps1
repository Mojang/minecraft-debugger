[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)] [string] $Repository,
    [Parameter(Mandatory = $true)] [string] $Tag,
    [Parameter(Mandatory = $true)] [string] $AssetPath,
    [int] $TimeoutMinutes = 15
)

$ErrorActionPreference = 'Stop'

if (-not $env:GITHUB_AUTHORIZATION) {
    throw 'GITHUB_AUTHORIZATION is not set.'
}

if (-not (Test-Path $AssetPath -PathType Leaf)) {
    throw "Release asset was not found: $AssetPath"
}

# GITHUB_AUTHORIZATION is a complete Authorization header value (for example, the checkout's persisted git credentials).
$headers = @{
    Authorization          = $env:GITHUB_AUTHORIZATION
    Accept                 = 'application/vnd.github+json'
    'X-GitHub-Api-Version' = '2022-11-28'
}

# The tag-triggered GitHub workflow creates the release, so wait for it before uploading.
$deadline = (Get-Date).AddMinutes($TimeoutMinutes)
$release = $null
while (-not $release) {
    try {
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repository/releases/tags/$Tag" -Headers $headers
    }
    catch {
        if ($_.Exception.Response.StatusCode -ne [System.Net.HttpStatusCode]::NotFound) {
            throw
        }

        if ((Get-Date) -ge $deadline) {
            throw "GitHub release $Tag was not created within $TimeoutMinutes minutes."
        }

        Write-Host "Waiting for GitHub release $Tag..."
        Start-Sleep -Seconds 15
    }
}

$assetName = Split-Path $AssetPath -Leaf
if ($release.assets | Where-Object { $_.name -eq $assetName }) {
    Write-Host "$assetName is already attached to $($release.html_url)"
    return
}

$uploadUrl = $release.upload_url -replace '\{.*\}$', ''
$asset = Invoke-RestMethod `
    -Method Post `
    -Uri "${uploadUrl}?name=$([uri]::EscapeDataString($assetName))" `
    -Headers $headers `
    -ContentType 'application/octet-stream' `
    -InFile $AssetPath

Write-Host "Attached $($asset.name) to $($release.html_url)"
