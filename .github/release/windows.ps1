$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (-not $vs) { throw 'MSVC x64 tools not found' }
Import-Module "$vs\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath $vs -Arch amd64 -HostArch amd64 -SkipAutomaticLocation | Out-Null
$env:BLOOD_CC = "$env:ProgramFiles\LLVM\bin\clang.exe"
& $env:BLOOD_CC --version
blood pkg fetch
blood check --frozen
blood test --frozen --engine native --release
New-Item -ItemType Directory -Force build\windows\licenses, dist | Out-Null
blood build --release --frozen -o build\windows\Artery.exe
$binary = Get-Item build\windows\Artery.exe
if ($binary.VersionInfo.ProductName -ne 'Artery') { throw 'Missing Artery version information' }
foreach ($name in 'LICENSE', 'THIRD-PARTY-NOTICES.md', 'UNICODE-LICENSE.txt') {
    Copy-Item "$env:BLOOD_SDK\$name" "build\windows\licenses\blood-$name"
}
Compress-Archive -Path build\windows\* -DestinationPath dist\Artery-Windows-x64.zip
& "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" "/DAppVersion=$env:VERSION" packaging\artery.iss
# Install into an isolated runner directory and verify both download formats.
$target = Join-Path $env:RUNNER_TEMP 'artery-installed'
$setup = Start-Process -FilePath dist\Artery-Windows-x64-Setup.exe -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', "/DIR=`"$target`"" -Wait -PassThru
if ($setup.ExitCode -ne 0) { throw "Setup failed with exit code $($setup.ExitCode)" }
Expand-Archive dist\Artery-Windows-x64.zip -DestinationPath build\portable
foreach ($file in "$target\Artery.exe", 'build\portable\Artery.exe') {
    if ((Get-FileHash $file).Hash -ne (Get-FileHash $binary.FullName).Hash) {
        throw "Unexpected binary in $file"
    }
}
