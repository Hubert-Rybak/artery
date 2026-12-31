#Requires -Version 7.3
# Build from a Developer PowerShell with the x64 MSVC environment active.
[CmdletBinding()]
param([switch]$Test)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
Push-Location "$PSScriptRoot\.."
try {
    if (-not $env:BLOOD_CC) { $env:BLOOD_CC = "$env:ProgramFiles\LLVM\bin\clang.exe" }
    & $env:BLOOD_CC --version
    blood pkg fetch
    blood check --frozen

    # Blood 0.0.28 rejects even SDK header inline assembly in external C
    # packages on MSVC. Use Blood's own workspace layout for its Win32 UI.
    # Only the locked upstream revision is eligible for this local build.
    $lock = Get-Content package.lock -Raw
    $commit = 'c3b7430d145ebedb7248e0b92a86780d14c8c211'
    $repo = 'https://github.com/anomalyco/blood.git'
    $packages = @('pkg/verify') # ui's workspace test dependency
    foreach ($dep in [regex]::Matches($lock, 'LockedDep\s*\{[^}]+\}')) {
        if (-not $dep.Value.Contains("commit: `"$commit`"") -or
            -not $dep.Value.Contains("url: `"$repo`"") -or
            $dep.Value -notmatch 'path: "(pkg/[a-z0-9_/]+)"') {
            throw 'Unexpected Windows dependency. Review package.lock and the pinned Blood revision.'
        }
        $packages += $Matches[1]
    }
    $build = New-Item -ItemType Directory -Force build
    $work = New-Item -ItemType Directory (Join-Path $build.FullName ([guid]::NewGuid().ToString('N')))
    try {
        git -C $work.FullName init --quiet
        git -C $work.FullName fetch --quiet --depth=1 --no-tags $repo $commit
        git -C $work.FullName -c core.autocrlf=false checkout --quiet $commit -- @packages

        # Stage a fresh app workspace. Leave both the original manifests and
        # Blood's shared package cache untouched. Callback grants apply only
        # to external dependencies, not workspace members.
        Copy-Item src, assets, vendor -Recurse -Destination $work.FullName
        foreach ($manifest in 'package.blood', 'vendor/bdu/package.blood') {
            $package = (Get-Content $manifest -Raw) -replace ', source: \.Blood', '' -replace ', allow_callbacks: \[[^\]]+\]', ''
            Set-Content (Join-Path $work.FullName $manifest) $package -NoNewline
        }
        $members = ($packages | ForEach-Object { ', "' + $_ + '"' }) -join ''
        $workspace = (Get-Content workspace.blood -Raw).Replace(']', $members + ']')
        Set-Content (Join-Path $work.FullName 'workspace.blood') $workspace -NoNewline
        Push-Location $work.FullName
        try {
            if ($Test) { blood test src --frozen --engine native --release }
            blood build --release --frozen -o (Join-Path $build.FullName 'Artery.exe')
        } finally { Pop-Location }
    } finally { Remove-Item -Recurse -Force -LiteralPath $work.FullName }
} finally { Pop-Location }
