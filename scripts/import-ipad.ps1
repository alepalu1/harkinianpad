# scripts/import-ipad.ps1 [-Zip percorso.zip] [-Game cartella_di_soh.exe]
#
# Porta salvataggi, mod, impostazioni e dati di gioco dallo ZIP fatto sull'iPad (app File > Comprimi)
# nella cartella di soh.exe. Trova da solo lo ZIP e la cartella giusta al suo interno.
# Prima di sostituire Save e shipofharkinian.json ne fa una copia in dist\backup-DATA.
# Non cancella niente. Tutto resta sul PC: niente viene caricato o inviato.
param([string]$Zip = '', [string]$Game = '')

$ErrorActionPreference = 'Stop'
$ROOT = Split-Path -Parent $PSScriptRoot
if (-not $Game) { $Game = Join-Path (Join-Path $ROOT 'dist') 'HarkinianPad' }
$DIST = Split-Path -Parent $Game
$STAMP = Get-Date -Format 'yyyyMMdd-HHmmss'
$TMP = Join-Path ([IO.Path]::GetTempPath()) "harkinianpad-import-$STAMP-$PID"
$BACKUP = Join-Path $DIST "backup-$STAMP"
$FILES = @('shipofharkinian.json', 'oot.o2r', 'oot-mq.o2r')
$DIRS = @('Save', 'mods')

function Say($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Die($m) { Write-Host "`nERRORE: $m" -ForegroundColor Red; exit 1 }
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

if (-not (Test-Path -LiteralPath (Join-Path $Game 'soh.exe'))) { Die "soh.exe non trovato in $Game" }
if (Get-Process -Name soh -ErrorAction SilentlyContinue) {
    Die "il gioco e' aperto. Chiudilo e rilancia (quando si chiude riscrive le impostazioni)."
}

# Vero se lo ZIP contiene dati di gioco dell'iPad.
function HasGameData($path) {
    try { $z = [IO.Compression.ZipFile]::OpenRead($path) } catch { return $false }
    try {
        foreach ($e in $z.Entries) {
            $n = $e.FullName -replace '\\', '/'
            if ($n -match '^__MACOSX/') { continue }
            if ($n -match '(^|/)(shipofharkinian\.json|oot\.o2r|oot-mq\.o2r)$' -or $n -match '(^|/)Save/[^/]+\.sav$') { return $true }
        }
    } finally { $z.Dispose() }
    return $false
}

Say "1/4 Cerco lo ZIP dell'iPad"
if ($Zip) {
    if (-not (Test-Path -LiteralPath $Zip)) { Die "ZIP non trovato: $Zip" }
    $Zip = (Resolve-Path -LiteralPath $Zip).ProviderPath
} else {
    $places = @((Join-Path $HOME 'Downloads'), (Join-Path $HOME 'iCloudDrive'), $DIST, $Game)
    foreach ($k in 'Desktop', 'MyDocuments') { $places += [Environment]::GetFolderPath($k) }
    $places = @($places | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique)
    $found = Get-ChildItem -LiteralPath $places -Filter *.zip -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Where-Object { HasGameData $_.FullName } | Select-Object -First 1
    if (-not $found) {
        Die ("nessuno ZIP con i dati dell'iPad in Download, Desktop o Documenti.`n" +
             "Se e' altrove aggiungi in fondo al comando: -Zip ""PERCORSO""")
    }
    $Zip = $found.FullName
}
Write-Host $Zip

Say '2/4 Estraggo'
New-Item -ItemType Directory -Path $TMP | Out-Null
try { [IO.Compression.ZipFile]::ExtractToDirectory($Zip, $TMP) }
catch { Die "lo ZIP non si estrae, forse e' arrivato incompleto: riscaricalo.`n$($_.Exception.Message)" }

# I dati possono stare in una o piu' sottocartelle: prendo quella con piu' elementi noti.
$best = $null; $bestScore = 0
$all = @(Get-Item -LiteralPath $TMP) + @(Get-ChildItem -LiteralPath $TMP -Recurse -Directory |
    Where-Object { $_.FullName -notmatch '__MACOSX' })
foreach ($d in $all) {
    $score = 0
    foreach ($n in $FILES + $DIRS) { if (Test-Path -LiteralPath (Join-Path $d.FullName $n)) { $score++ } }
    if ($score -gt $bestScore) { $best = $d.FullName; $bestScore = $score }
}
if (-not $best) { Die 'nello ZIP non ci sono Save, mods o shipofharkinian.json' }

Say '3/4 Copio nella cartella del gioco'
foreach ($n in 'Save', 'shipofharkinian.json') {
    $old = Join-Path $Game $n
    if ((Test-Path -LiteralPath $old) -and (Test-Path -LiteralPath (Join-Path $best $n))) {
        New-Item -ItemType Directory -Force -Path $BACKUP | Out-Null
        Copy-Item -LiteralPath $old -Destination $BACKUP -Recurse -Force
    }
}
$missing = @()
foreach ($n in $FILES + $DIRS) {
    $src = Join-Path $best $n
    if (-not (Test-Path -LiteralPath $src)) { if ($n -ne 'oot-mq.o2r') { $missing += $n }; continue }
    if ($DIRS -contains $n) {
        $dst = Join-Path $Game $n
        New-Item -ItemType Directory -Force -Path $dst | Out-Null
        foreach ($i in Get-ChildItem -LiteralPath $src -Force) {
            Copy-Item -LiteralPath $i.FullName -Destination $dst -Recurse -Force
        }
    } else { Copy-Item -LiteralPath $src -Destination $Game -Force }
    Write-Host "  $n"
}

Say '4/4 Controllo'
$modsDir = Join-Path $Game 'mods'
$mods = @()
if (Test-Path -LiteralPath $modsDir) {
    $mods = @(Get-ChildItem -LiteralPath $modsDir -Recurse -File | Where-Object { '.o2r', '.otr', '.ootrs' -contains $_.Extension })
}
$saveDir = Join-Path $Game 'Save'
$saves = @()
if (Test-Path -LiteralPath $saveDir) { $saves = @(Get-ChildItem -LiteralPath $saveDir -Filter *.sav -File) }
Write-Host "Salvataggi (.sav): $($saves.Count)"
Write-Host "Mod e texture:     $($mods.Count)"
$cfg = Join-Path $Game 'shipofharkinian.json'
if (Test-Path -LiteralPath $cfg) {
    try {
        $j = Get-Content -LiteralPath $cfg -Raw -Encoding UTF8 | ConvertFrom-Json
        $raw = $j.CVars.gSettings.Mods.EnabledPaths
        $on = @()
        if ($raw) { $on = @($raw | ConvertFrom-Json | ForEach-Object { $_ }) }
        Write-Host "Mod accese:        $($on.Count)"
    } catch { Write-Host 'Impostazioni: file presente ma non leggibile' -ForegroundColor Yellow }
}
if (Test-Path -LiteralPath $BACKUP) { Write-Host "Copia di prima:    $BACKUP" }
if ($missing) { Write-Host "Nello ZIP mancano: $($missing -join ', ')" -ForegroundColor Yellow }
Write-Host "File temporanei (puoi cancellarli): $TMP"
Write-Host "`nFatto! Apri HarkinianPad." -ForegroundColor Green
