$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if (!(Test-Path 'output/portable/NovaStream.exe')) { throw 'Build the portable version first.' }
$nsis = Join-Path "${env:ProgramFiles(x86)}" 'NSIS/makensis.exe'
if (!(Test-Path $nsis)) {
  choco install nsis --yes --no-progress
  if ($LASTEXITCODE -ne 0) { throw 'Failed to install NSIS on the CI runner.' }
}
if (!(Test-Path $nsis)) {
  $command = Get-Command makensis.exe -ErrorAction SilentlyContinue
  if ($command) { $nsis = $command.Source }
}
if (!(Test-Path $nsis)) { throw 'NSIS not found.' }
# NSIS resolves relative paths against the script folder by default.
& $nsis 'windows/installer.nsi'
if ($LASTEXITCODE -ne 0) { throw 'NSIS failed.' }
if (!(Test-Path 'output/NovaStream-Windows-Setup.exe')) { throw 'Installer not found.' }
Get-FileHash 'output/NovaStream-Windows-Setup.exe' -Algorithm SHA256
