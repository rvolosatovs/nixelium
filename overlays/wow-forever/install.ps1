param(
  [string]$Wow = "C:\Program Files (x86)\World of Warcraft"
)

$ErrorActionPreference = "Stop"

$forever = Join-Path $Wow "_forever_"
if (-not (Test-Path -LiteralPath $forever -PathType Container)) {
  throw "World of Warcraft: Forever not found in $Wow, pass its folder with -Wow"
}
$source = Join-Path $PSScriptRoot "AddOns"
$sums = Join-Path $PSScriptRoot "SHA256SUMS"
$interface = Join-Path $forever "Interface"
$addons = Join-Path $interface "AddOns"
$backup = Join-Path $interface "AddOns.bak"

function Test-Sums([string]$Root) {
  foreach ($line in [IO.File]::ReadAllLines($sums)) {
    $file = Join-Path $Root $line.Substring(66)
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $line.Substring(0, 64)) {
      throw "$file does not match SHA256SUMS"
    }
  }
}

Test-Sums $PSScriptRoot

New-Item -ItemType Directory -Force -Path $addons | Out-Null
foreach ($dir in Get-ChildItem -LiteralPath $addons -Directory) {
  if (Test-Path -LiteralPath (Join-Path $dir.FullName ".nixelium")) {
    Remove-Item -LiteralPath $dir.FullName -Recurse -Force
  }
}
foreach ($addon in Get-ChildItem -LiteralPath $source -Directory) {
  $target = Join-Path $addons $addon.Name
  if (Test-Path -LiteralPath $target) {
    New-Item -ItemType Directory -Force -Path $backup | Out-Null
    $dest = Join-Path $backup "$($addon.Name).$(Get-Date -Format yyyyMMddHHmmss)"
    Write-Warning "moving existing WoW Forever addon $target to $dest"
    Move-Item -LiteralPath $target -Destination $dest
  }
  Copy-Item -LiteralPath $addon.FullName -Destination $target -Recurse -Force
}

Test-Sums $interface
$fingerprint = (Get-FileHash -LiteralPath $sums -Algorithm SHA256).Hash.ToLower()
Write-Output "WoW Forever addons verified, fingerprint $fingerprint"
