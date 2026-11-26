# Range Card - Build Script
# Packs addons\range_card into a signed PBO and assembles the finished mod
# folder (addons\, keys\, mod.cpp, mod.paa) in "My Arma Mods\Finished\Range_Card".
#
# Usage (from this folder):
#   .\build.ps1                 # signed build into Finished\Range_Card
#   .\build.ps1 -Unsigned       # skip signing (quick local test)
#   .\build.ps1 -OutDir "D:\Arma\@Range_Card"
#
# If PowerShell refuses to run scripts:
#   powershell -ExecutionPolicy Bypass -File .\build.ps1

param(
    [string]$OutDir = (Join-Path $PSScriptRoot "..\Finished\Range_Card"),
    [string]$KeyName = "Range_Card",
    [switch]$Unsigned
)

$ErrorActionPreference = "Stop"

$AddonName = "range_card"                     # PBO name and $PBOPREFIX$
$SourceDir = Join-Path $PSScriptRoot "addons\$AddonName"
$KeysDir   = Join-Path $PSScriptRoot "..\My bikeys"
$TempDir   = Join-Path $env:TEMP "range_card_build"

# Files packed as-is instead of binarized. .hpp must stay raw: the SQF
# files #include script_component.hpp at runtime.
$IncludeMask = "*.sqf;*.hpp;*.paa;*.xml;*.txt"

function Write-Step($text) { Write-Host $text -ForegroundColor Yellow }
function Fail($text) { Write-Host "ERROR: $text" -ForegroundColor Red; exit 1 }

Write-Host ""
Write-Host "=== Range Card Build ===" -ForegroundColor Cyan

# --- Locate Arma 3 Tools ------------------------------------------------------
$toolsDir = $null
try {
    $toolsDir = (Get-ItemProperty "HKCU:\Software\Bohemia Interactive\Arma 3 Tools" -ErrorAction Stop).path
} catch {}
if (-not $toolsDir -or -not (Test-Path $toolsDir)) {
    $toolsDir = "F:\Games\Steam\steamapps\common\Arma 3 Tools"
}
$addonBuilder = Join-Path $toolsDir "AddonBuilder\AddonBuilder.exe"
$checkSigs    = Join-Path $toolsDir "DSSignFile\DSCheckSignatures.exe"
if (-not (Test-Path $addonBuilder)) { Fail "AddonBuilder not found at '$addonBuilder'. Install Arma 3 Tools from Steam." }

# --- Validate inputs ------------------------------------------------------------
if (-not (Test-Path (Join-Path $SourceDir "config.cpp"))) { Fail "Source not found: $SourceDir" }

$prefixFile = Join-Path $SourceDir '$PBOPREFIX$'
$prefix = (Get-Content -LiteralPath $prefixFile -Raw).Trim()
if ($prefix -ne $AddonName) {
    Fail "`$PBOPREFIX`$ is '$prefix' but the code uses '\$AddonName\' paths. They must match."
}

$privateKey = Join-Path $KeysDir "$KeyName.biprivatekey"
$publicKey  = Join-Path $KeysDir "$KeyName.bikey"
if (-not $Unsigned) {
    if (-not (Test-Path $privateKey)) { Fail "Private key not found: $privateKey (or run with -Unsigned)" }
    if (-not (Test-Path $publicKey))  { Fail "Public key not found: $publicKey" }
}

# --- Prepare output -------------------------------------------------------------
$OutDir = [System.IO.Path]::GetFullPath($OutDir)
$addonsOut = Join-Path $OutDir "addons"
$keysOut   = Join-Path $OutDir "keys"
Write-Step "[1/4] Preparing $OutDir"
New-Item -ItemType Directory -Force $addonsOut, $TempDir | Out-Null
# Remove only this addon's previous PBO and signatures, nothing else.
Get-ChildItem $addonsOut -Filter "$AddonName.pbo*" -ErrorAction SilentlyContinue | Remove-Item -Force

$includeFile = Join-Path $TempDir "include.txt"
$IncludeMask | Out-File -Encoding ascii $includeFile

# --- Build ------------------------------------------------------------------------
Write-Step "[2/4] Packing $AddonName.pbo"
$abArgs = @($SourceDir, $addonsOut, "-clear", "-prefix=$AddonName", "-include=$includeFile", "-temp=$TempDir")
if (-not $Unsigned) { $abArgs += "-sign=$privateKey" }

# Native tools write banners to stderr; under "Stop" PowerShell 5.1 would
# turn that into a terminating error, so relax it for the call only.
$ErrorActionPreference = "Continue"
$log = & $addonBuilder @abArgs 2>&1 | Out-String
$abExit = $LASTEXITCODE
$ErrorActionPreference = "Stop"
$logFile = Join-Path $TempDir "addonbuilder.log"
$log | Out-File -Encoding utf8 $logFile

if ($abExit -ne 0 -or $log -notmatch "Build Successful") {
    $log -split "`n" | Where-Object { $_ -match "ERROR|WARN|error" } | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    Fail "AddonBuilder failed. Full log: $logFile"
}

# --- Assemble mod folder -----------------------------------------------------------
Write-Step "[3/4] Copying keys, mod.cpp, mod.paa"
foreach ($f in "mod.cpp", "mod.paa") {
    $p = Join-Path $PSScriptRoot $f
    if (Test-Path $p) { Copy-Item $p $OutDir -Force } else { Write-Host "  (no $f in project root, skipped)" -ForegroundColor DarkGray }
}
if (-not $Unsigned) {
    New-Item -ItemType Directory -Force $keysOut | Out-Null
    Copy-Item $publicKey $keysOut -Force
}

# --- Verify -------------------------------------------------------------------------
Write-Step "[4/4] Verifying"
if (-not $Unsigned) {
    $ErrorActionPreference = "Continue"
    $sigOut = & $checkSigs $addonsOut $keysOut 2>&1 | Out-String
    $sigExit = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    if ($sigExit -ne 0 -or $sigOut -match "(?i)not signed|wrong|invalid|fail") {
        Write-Host $sigOut
        Fail "Signature check failed."
    }
    Write-Host "  Signature OK" -ForegroundColor DarkGray
} else {
    Write-Host "  Unsigned build: signature check skipped" -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "=== Build Complete ===" -ForegroundColor Green
Get-ChildItem $OutDir -Recurse -File | ForEach-Object {
    "  {0,-45} {1,10:N0} bytes" -f $_.FullName.Substring($OutDir.Length + 1), $_.Length
}
Write-Host ""
