<#
.SYNOPSIS
    Determines the next release and packages the extension VSIX for it.

.DESCRIPTION
    Runs semantic-release in dry-run mode, without any credentials, to compute the next version and release
    notes from the commits since the last release tag. semantic-release checks for push access even in
    dry-run mode, so its git commands are redirected to a temporary local mirror of the checkout.

    Always writes release.json to the output directory. When there is a new version, also packages the VSIX
    for that version into the output directory.

.PARAMETER OutputDirectory
    Directory to write release.json and the VSIX to.

.PARAMETER Branch
    Branch being released. Defaults to the branch that triggered the pipeline.

.PARAMETER RepositoryUrl
    Repository URL used for release note links.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $OutputDirectory,

    [string] $Branch = ($env:BUILD_SOURCEBRANCH -replace '^refs/heads/', ''),

    [string] $RepositoryUrl = 'https://github.com/Mojang/minecraft-debugger.git'
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

if (-not $Branch) {
    throw 'Branch is required when not running in a pipeline.'
}

New-Item -ItemType Directory -Force $OutputDirectory | Out-Null
$releaseFile = Join-Path $OutputDirectory 'release.json'

$mirror = Join-Path ([IO.Path]::GetTempPath()) "release-mirror-$([guid]::NewGuid())"
try {
    git init --quiet --bare $mirror
    git push --quiet $mirror "HEAD:refs/heads/$Branch" 'refs/tags/*:refs/tags/*'

    $env:GIT_CONFIG_COUNT = '1'
    # [Uri] casts treat Unix paths as relative, so request an absolute file URI explicitly.
    $env:GIT_CONFIG_KEY_0 = "url.$([Uri]::new($mirror, [UriKind]::Absolute).AbsoluteUri).insteadOf"
    $env:GIT_CONFIG_VALUE_0 = $RepositoryUrl

    node (Join-Path $PSScriptRoot 'Get-NextRelease.mjs') $releaseFile $RepositoryUrl
}
finally {
    Remove-Item Env:GIT_CONFIG_COUNT, Env:GIT_CONFIG_KEY_0, Env:GIT_CONFIG_VALUE_0 -ErrorAction SilentlyContinue
    Remove-Item $mirror -Recurse -Force -ErrorAction SilentlyContinue
}

$release = Get-Content $releaseFile -Raw | ConvertFrom-Json
if (-not $release.version) {
    Write-Host 'No releasable changes since the last release.'
    return
}

$packageName = (Get-Content package.json -Raw | ConvertFrom-Json).name
$vsixPath = Join-Path $OutputDirectory "$packageName-$($release.version).vsix"

npm version $release.version --no-git-tag-version
npx vsce package --out $vsixPath

Write-Host "Packaged $($release.gitTag) at $vsixPath"
