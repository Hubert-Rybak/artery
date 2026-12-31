$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (-not $vs) { throw 'MSVC x64 tools not found' }
Import-Module "$vs\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath $vs -Arch amd64 -HostArch amd64 -SkipAutomaticLocation | Out-Null
.\scripts\build-windows.ps1 -Test
New-Item -ItemType Directory -Force build\windows\licenses, dist | Out-Null
Copy-Item build\Artery.exe build\windows\Artery.exe
$binary = Get-Item build\windows\Artery.exe
if ($binary.VersionInfo.ProductName -ne 'Artery') { throw 'Missing Artery version information' }
foreach ($name in 'LICENSE', 'THIRD-PARTY-NOTICES.md', 'UNICODE-LICENSE.txt') {
    Copy-Item "$env:BLOOD_SDK\$name" "build\windows\licenses\blood-$name"
}
# Ship the one non-system import beside the app, even on a clean Windows PC.
$runtime = Get-Item "$env:VCToolsRedistDir\x64\Microsoft.VC*.CRT\vcruntime140.dll"
if (@($runtime).Count -ne 1) { throw 'Expected the x64 Visual C++ redistributable' }
$signature = Get-AuthenticodeSignature -FilePath $runtime.FullName
if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notlike '*Microsoft Corporation*') {
    throw 'Unexpected Visual C++ runtime signature'
}
Copy-Item $runtime.FullName build\windows\vcruntime140.dll
Copy-Item packaging\VC-runtime.txt build\windows\licenses
Compress-Archive -Path build\windows\* -DestinationPath dist\Artery-Windows-x64.zip
& "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" "/DAppVersion=$env:VERSION" packaging\artery.iss
# Install into an isolated runner directory and verify both download formats.
$target = Join-Path $env:RUNNER_TEMP 'artery-installed'
$setup = Start-Process -FilePath dist\Artery-Windows-x64-Setup.exe -ArgumentList '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', "/DIR=`"$target`"" -Wait -PassThru
if ($setup.ExitCode -ne 0) { throw "Setup failed with exit code $($setup.ExitCode)" }
Expand-Archive dist\Artery-Windows-x64.zip -DestinationPath build\portable
foreach ($file in Get-ChildItem build\windows -Recurse -File) {
    $relative = [IO.Path]::GetRelativePath($binary.DirectoryName, $file.FullName)
    $expected = (Get-FileHash $file.FullName).Hash
    foreach ($root in $target, 'build\portable') {
        if ((Get-FileHash (Join-Path $root $relative)).Hash -ne $expected) {
            throw "Unexpected contents for $relative in $root"
        }
    }
}
# Render the installed build with Direct3D's software adapter on the hosted VM.
dumpbin.exe /dependents "$target\Artery.exe"
$env:BLOOD_UI_FORCE_WARP = '1'
foreach ($view in 'scan', 'chooser') {
    $imagePath = "build/$view.png"
    $arguments = @('--headless-render', $imagePath, '--frames', '12')
    if ($view -eq 'scan') { $arguments = @('assets') + $arguments }
    $app = Start-Process -FilePath "$target\Artery.exe" -ArgumentList $arguments -WorkingDirectory $PWD -PassThru
    if (-not $app.WaitForExit(45000)) {
        $app.Kill()
        throw "Timed out rendering $view in the installed app"
    }
    if ($app.ExitCode -ne 0 -or (Get-Item $imagePath).Length -eq 0) {
        throw "Artery failed to render $view (exit $($app.ExitCode))"
    }
}
