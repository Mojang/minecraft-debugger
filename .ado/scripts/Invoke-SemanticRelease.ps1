<#
.SYNOPSIS
    Runs semantic-release and reports the release it published.

.DESCRIPTION
    Runs semantic-release (configured in release.config.js) against the checked out repository. If a new
    version is released, sets the ReleaseTag and VsixPath pipeline variables for later steps.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$existingTags = @(git tag --points-at HEAD --list 'v*')
$repositoryUrl = git remote get-url origin

npx semantic-release --repository-url $repositoryUrl
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

$releaseTag = @(git tag --points-at HEAD --list 'v*') |
    Where-Object { $existingTags -notcontains $_ } |
    Select-Object -First 1

if (-not $releaseTag) {
    Write-Host 'No release was published.'
    exit 0
}

$packageName = (Get-Content package.json -Raw | ConvertFrom-Json).name
$vsixPath = Join-Path (Get-Location) "$packageName-$($releaseTag.TrimStart('v')).vsix"
if (-not (Test-Path $vsixPath)) {
    throw "Expected VSIX was not found: $vsixPath"
}

Write-Host "Published $releaseTag from $vsixPath"
Write-Host "##vso[task.setvariable variable=ReleaseTag]$releaseTag"
Write-Host "##vso[task.setvariable variable=VsixPath]$vsixPath"
