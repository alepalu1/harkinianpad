# scripts/build-windows-local.ps1
#
# Compila HarkinianPad sul TUO PC Windows (x64), con le stesse patch di iPad e Mac.
# Uso (da PowerShell, nella cartella del progetto):
#   powershell -ExecutionPolicy Bypass -File scripts\build-windows-local.ps1
# Uscita: dist\HarkinianPad\soh.exe (cartella portatile). Si puo' rilanciare quante volte vuoi:
# le patch vengono tolte e rimesse, e Save / impostazioni / mods / oot.o2r in dist\HarkinianPad restano.
# Nessuna ROM viene usata o inclusa.

# 'Continue': con 'Stop' Windows PowerShell 5.1 si ferma su qualsiasi riga scritta su stderr da git/cmake.
# Gli errori veri li controlliamo noi con $LASTEXITCODE.
$ErrorActionPreference = 'Continue'
$ROOT = Split-Path -Parent $PSScriptRoot
Set-Location $ROOT

function Say($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }
function Die($m) { Write-Host "`nERRORE: $m" -ForegroundColor Red; exit 1 }
function RunGit { & git.exe @args; if ($LASTEXITCODE -ne 0) { Die "git $($args -join ' ') non riuscito" } }

# Le patch e gli hash vogliono i fine riga originali (LF): niente conversione per tutto questo script.
$env:GIT_CONFIG_COUNT = '1'
$env:GIT_CONFIG_KEY_0 = 'core.autocrlf'
$env:GIT_CONFIG_VALUE_0 = 'false'

# --- 0. Strumenti -------------------------------------------------------------------
Say '1/7 Controllo strumenti'
if (-not [Environment]::Is64BitOperatingSystem) { Die 'serve Windows a 64 bit' }
if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) { Die "manca Git: winget install --id Git.Git -e  (poi chiudi e riapri PowerShell)" }
# Python 3 serve a libultraship durante la configurazione. "python" del Microsoft Store (alias vuoto) non vale.
$py = Get-Command python.exe, py.exe -ErrorAction SilentlyContinue |
    Where-Object { $_.Source -notmatch 'WindowsApps' } | Select-Object -First 1
if (-not $py) {
    Die ("manca Python 3. Installalo con:`n  winget install --id Python.Python.3.12 -e`n" +
         "poi CHIUDI e RIAPRI PowerShell e rilancia lo script.")
}
Write-Host "Python: $($py.Source)"
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$vs = $null
if (Test-Path $vswhere) {
    $vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
}
if (-not $vs) {
    Die ("manca Visual Studio con il C++. Installa gli strumenti di compilazione (gratis) con:`n" +
         '  winget install --id Microsoft.VisualStudio.2022.BuildTools -e --override "--passive --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"' +
         "`npoi riavvia il PC e rilancia lo script.")
}
$cmake = Join-Path $vs 'Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
$cpack = Join-Path $vs 'Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cpack.exe'
if (-not (Test-Path $cmake)) {
    $c = Get-Command cmake -ErrorAction SilentlyContinue
    if (-not $c) { Die 'manca CMake: in Visual Studio Installer aggiungi "Strumenti CMake C++ per Windows"' }
    $cmake = $c.Source
    $cpack = Join-Path (Split-Path $cmake) 'cpack.exe'
}
Write-Host "Visual Studio: $vs"
Write-Host "CMake: $cmake"

# --- 1. Patch: hash fissati (gli stessi di codemagic.yaml) ----------------------------
$EXTRAS = 'extras\harkinianpad-extras.patch'
$LUS = 'extras\harkinianpad-lus.patch'
$cm = Get-Content codemagic.yaml -Raw
$EXTRAS_SHA = ([regex]::Match($cm, 'EXTRAS_SHA256:\s*([0-9a-f]{64})')).Groups[1].Value
$LUS_SHA = ([regex]::Match($cm, 'LUS_SHA256:\s*([0-9a-f]{64})')).Groups[1].Value
function PatchesOk { ((Get-FileHash $EXTRAS -Algorithm SHA256).Hash.ToLower() -eq $EXTRAS_SHA) -and
                     ((Get-FileHash $LUS -Algorithm SHA256).Hash.ToLower() -eq $LUS_SHA) }
if (-not (PatchesOk)) {
    # Il progetto e' stato scaricato con i fine riga di Windows: lo riscarichiamo dal git locale con quelli giusti.
    Say 'Sistemo i fine riga del progetto (scaricato in formato Windows)'
    RunGit config core.autocrlf false
    # Senza indice git riscrive TUTTI i file dal suo archivio interno, con i fine riga originali.
    Remove-Item -Force (Join-Path $ROOT '.git\index') -ErrorAction SilentlyContinue
    RunGit reset --hard -q
    if (-not (PatchesOk)) { Die 'le patch non corrispondono agli hash fissati: fai "git pull" e rilancia' }
}

# --- 2. Sorgenti originali ----------------------------------------------------------
Say '2/7 Sorgenti originali (Ship of Harkinian, libultraship, Torch)'
$SW = 'sources\Shipwright'
if (Test-Path "$SW\.git") {
    # Rilancio: riporta i sorgenti esattamente al commit fissato, senza le patch della volta prima
    # (funziona anche se nel frattempo le patch sono cambiate con "git pull").
    foreach ($d in @("$SW\libultraship", $SW)) {
        if (Test-Path "$d\.git") {
            RunGit -C $d reset --hard -q
            RunGit -C $d clean -fdq -e _packages
        }
    }
}
RunGit submodule update --init --recursive -- sources/Shipwright
$lock = Get-Content sources.lock.json -Raw | ConvertFrom-Json
foreach ($c in $lock.components) {
    $p = $c.path -replace '/', '\'
    $head = (& git.exe -C $p rev-parse HEAD).Trim()
    $dirty = (& git.exe -C $p -c core.filemode=false status --porcelain --ignore-submodules=all --untracked-files=no) -join ''
    if ($head -ne $c.commit) { Die "$($c.name): commit $head diverso da quello fissato $($c.commit)" }
    if ($dirty) { Die "$($c.name): file modificati a mano. Cancella la cartella sources\Shipwright e rilancia." }
    Write-Host "$($c.name): $head ok"
}

# --- 3. Patch HarkinianPad ----------------------------------------------------------
Say '3/7 Patch HarkinianPad'
RunGit -C $SW apply --check "$ROOT\$EXTRAS"
RunGit -C $SW apply "$ROOT\$EXTRAS"
RunGit -C "$SW\libultraship" apply --check "$ROOT\$LUS"
RunGit -C "$SW\libultraship" apply "$ROOT\$LUS"

# --- 4. Configurazione --------------------------------------------------------------
Say '4/7 Configurazione (la prima volta scarica e compila le librerie: 10-20 minuti)'
$BUILD = Join-Path $ROOT 'build-windows'
& $cmake -S $SW -B $BUILD -A x64
if ($LASTEXITCODE -ne 0) { Die 'configurazione CMake fallita (guarda le righe rosse qui sopra)' }

# --- 5. Compilazione ----------------------------------------------------------------
Say '5/7 Compilazione (la prima volta 20-60 minuti, poi molto meno)'
New-Item -ItemType Directory -Force -Path dist | Out-Null
$env:_CL_ = '/WX-'   # gli avvisi del compilatore restano avvisi
& $cmake --build $BUILD --config Release --parallel 2>&1 | Tee-Object -FilePath dist\build-windows.log
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n################ RIASSUNTO ERRORI ################" -ForegroundColor Yellow
    Select-String -Path dist\build-windows.log -Pattern ' error [A-Z]+[0-9]+', 'fatal error', 'LINK : fatal', 'unresolved external' |
        Select-Object -First 40 | ForEach-Object { $_.Line }
    Write-Host '##################################################' -ForegroundColor Yellow
    Die 'compilazione fallita (log completo: dist\build-windows.log)'
}

# --- 6. Pacchetto -------------------------------------------------------------------
Say '6/7 Pacchetto'
Remove-Item -Recurse -Force "$SW\_packages" -ErrorAction SilentlyContinue
Push-Location $BUILD
& $cpack -C Release
$rc = $LASTEXITCODE
Pop-Location
if ($rc -ne 0) { Die 'cpack non riuscito' }
$zip = Get-ChildItem "$SW\_packages", $BUILD -Filter *.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $zip) { Die 'cpack non ha prodotto lo ZIP' }
$OUT = Join-Path $ROOT 'dist\HarkinianPad'
New-Item -ItemType Directory -Force -Path $OUT | Out-Null
# Sovrascrive solo i file del programma: Save, shipofharkinian.json, mods e oot.o2r restano.
Expand-Archive -Path $zip.FullName -DestinationPath $OUT -Force
Copy-Item extras\LEGGIMI-Windows.txt (Join-Path $OUT 'LEGGIMI.txt') -Force
if (-not (Test-Path (Join-Path $OUT 'soh.exe'))) { Die 'soh.exe mancante nel pacchetto' }

# --- 7. Collegamento sul Desktop ----------------------------------------------------
Say '7/7 Collegamento sul Desktop'
try {
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'HarkinianPad.lnk'
    $sh = New-Object -ComObject WScript.Shell
    $s = $sh.CreateShortcut($lnk)
    $s.TargetPath = Join-Path $OUT 'soh.exe'
    $s.WorkingDirectory = $OUT
    $s.Save()
    Write-Host "Collegamento: $lnk"
} catch { Write-Host 'Collegamento non creato (non importa): apri soh.exe dalla cartella.' }

Write-Host "`nFatto! Il gioco e' in: $OUT" -ForegroundColor Green
Write-Host 'Per salvataggi e oot.o2r dal Mac leggi LEGGIMI.txt in quella cartella.'
