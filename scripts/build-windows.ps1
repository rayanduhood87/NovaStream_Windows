$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
New-Item -ItemType Directory -Force output | Out-Null
flutter --version
flutter doctor -v
flutter build windows --release 2>&1 | Tee-Object -FilePath output/build.log
if ($LASTEXITCODE -ne 0) { throw "Flutter Windows compilation failed: $LASTEXITCODE" }
$release = 'build/windows/x64/runner/Release'
if (!(Test-Path "$release/NovaStream.exe")) { throw 'NovaStream.exe not found' }
if (!(Test-Path "$release/flutter_windows.dll")) { throw 'Flutter runtime missing' }
if (!(Test-Path "$release/data/flutter_assets")) { throw 'Flutter assets missing' }
$portable = 'output/portable'
if (Test-Path $portable) { Remove-Item $portable -Recurse -Force }
New-Item -ItemType Directory -Force $portable | Out-Null
Get-ChildItem -LiteralPath $release -Force | Where-Object { $_.Extension -ne '.pdb' } | Copy-Item -Destination $portable -Recurse -Force
Get-ChildItem $portable -Recurse -Filter *.pdb | Remove-Item -Force
Copy-Item LICENSE "$portable/LICENSE.txt"
Copy-Item NOTICE.md "$portable/NOTICE.txt"
Copy-Item scripts/LISEZ-MOI.txt "$portable/LISEZ-MOI.txt"
# App-local Microsoft CRT, where the redistributable files are available.
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $vswhere) {
  $vs = & $vswhere -latest -products '*' -property installationPath | Select-Object -First 1
  if ($vs) {
    $redist = Join-Path $vs 'VC/Redist/MSVC'
    if (Test-Path $redist) {
      $crt = Get-ChildItem $redist -Directory | Sort-Object Name -Descending | ForEach-Object {
        Get-ChildItem (Join-Path $_.FullName 'x64') -Directory -ErrorAction SilentlyContinue | Where-Object Name -like 'Microsoft.VC*.CRT'
      } | Select-Object -First 1
      if ($crt) {
        Get-ChildItem $crt.FullName -Filter '*.dll' | ForEach-Object {
          if (!(Test-Path (Join-Path $portable $_.Name))) { Copy-Item $_.FullName $portable }
        }
      }
    }
  }
}
Get-ChildItem $portable
Get-FileHash "$portable/NovaStream.exe" -Algorithm SHA256
