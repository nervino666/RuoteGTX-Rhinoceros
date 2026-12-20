@echo off
title Installazione Ruote GTX
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText('%~f0',[Text.Encoding]::UTF8); $i=$t.IndexOf('::PS'+'BEGIN'); & ([scriptblock]::Create($t.Substring($i+9))) -Cartella '%~dp0' -Forza '%~1'"
echo.
pause
exit /b
::PSBEGIN
param([string]$Cartella, [string]$Forza)
$ErrorActionPreference = 'Continue'
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host '  Installazione automatica Ruote GTX per Rhino 8 e 9' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor Cyan
Write-Host ''

# ---- 1) pacchetto .yak piu' recente accanto al file bat
$cartella = $Cartella.TrimEnd('\')
$yaks = @(Get-ChildItem -LiteralPath $cartella -Filter 'ruote-gtx-*.yak' -ErrorAction SilentlyContinue)
if ($yaks.Count -eq 0) {
    Write-Host "[ERRORE] Nessun file ruote-gtx-*.yak in: $cartella" -ForegroundColor Red
    Write-Host 'Metti questo file .bat nella stessa cartella del pacchetto .yak.'
    return
}
$rx = '^ruote-gtx-(\d+(\.\d+)*)-.*$'
$yak = $yaks | Sort-Object { [version]($_.Name -replace $rx, '$1') } -Descending | Select-Object -First 1
$ver = $yak.Name -replace $rx, '$1'
if ($yaks.Count -gt 1) { Write-Host ("Trovati {0} pacchetti: uso il piu' recente." -f $yaks.Count) }
Write-Host "Pacchetto : $($yak.FullName)"
Write-Host "Versione  : $ver"
Write-Host ''

# ---- 2) cerca TUTTE le installazioni di Rhino (registro + cartelle abituali)
$dirs = New-Object System.Collections.Generic.List[string]
if ($Forza) { $dirs.Add($Forza) }
foreach ($r in 'HKLM:\SOFTWARE\McNeel', 'HKLM:\SOFTWARE\WOW6432Node\McNeel', 'HKCU:\SOFTWARE\McNeel') {
    if (Test-Path $r) {
        Get-ChildItem $r -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
            $k = $_
            foreach ($n in $k.GetValueNames()) {
                $v = $k.GetValue($n)
                if (($v -is [string]) -and ($v -match '^[A-Za-z]:\\')) { $dirs.Add($v) }
            }
        }
    }
}
$exes = @{}
function Aggiungi($p) {
    if ($p -and (Test-Path -LiteralPath $p -PathType Leaf)) { $exes[$p.ToLower()] = $p }
}
foreach ($d in $dirs) {
    $b = $d.TrimEnd('\')
    if ($b -match 'Rhino\.exe$') { Aggiungi $b; continue }
    Aggiungi (Join-Path $b 'Rhino.exe')
    Aggiungi (Join-Path $b 'System\Rhino.exe')
}
foreach ($drv in (Get-PSDrive -PSProvider FileSystem)) {
    foreach ($m in 'Program Files\Rhino*\System\Rhino.exe', 'Rhino*\System\Rhino.exe', 'Rhino\*\System\Rhino.exe') {
        Get-ChildItem -Path ($drv.Root + $m) -ErrorAction SilentlyContinue | ForEach-Object { Aggiungi $_.FullName }
    }
}
$trovati = @()
foreach ($p in $exes.Values) {
    $fi = [Diagnostics.FileVersionInfo]::GetVersionInfo($p)
    $trovati += [pscustomobject]@{
        Exe = $p; Dir = (Split-Path $p -Parent); Major = $fi.FileMajorPart
        Versione = $fi.ProductVersion; Yak = (Join-Path (Split-Path $p -Parent) 'Yak.exe')
    }
}
$trovati = @($trovati | Sort-Object Major, Exe)
if ($trovati.Count -eq 0) {
    Write-Host '[ERRORE] Nessuna installazione di Rhino trovata.' -ForegroundColor Red
    Write-Host 'Riesegui indicando la cartella System, ad esempio:'
    Write-Host '   Installa_Ruote_GTX.bat "D:\Rhino\RHINO 8\System"'
    return
}
Write-Host ("Installazioni di Rhino trovate: {0}" -f $trovati.Count)
$i = 0
foreach ($t in $trovati) {
    $i++
    $nota = if ($t.Major -ge 8) { 'compatibile' } else { 'NON compatibile: serve Rhino 8 o successivo' }
    Write-Host ("  {0}) Rhino {1} ({2})  {3}  [{4}]" -f $i, $t.Major, $t.Versione, $t.Dir, $nota)
}
Write-Host ''
$scelta = $null
while (-not $scelta) {
    if ($trovati.Count -eq 1) {
        $scelta = $trovati[0]
        Read-Host 'Trovata una sola installazione. Premi Invio per continuare'
        break
    }
    $n = Read-Host ("Su quale installazione vuoi installare il plug-in? [1-{0}]" -f $trovati.Count)
    if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $trovati.Count) {
        $scelta = $trovati[[int]$n - 1]
    } else {
        Write-Host 'Scelta non valida, riprova.' -ForegroundColor Yellow
    }
}
if ($scelta.Major -lt 8) {
    Write-Host ("[ATTENZIONE] Il pacchetto serve Rhino 8 o successivo, hai scelto Rhino {0}: Yak potrebbe rifiutarlo." -f $scelta.Major) -ForegroundColor Yellow
    $c = Read-Host 'Continuare comunque? [S/N]'
    if ($c -notmatch '^[sSyY]') { Write-Host 'Annullato.'; return }
}
if (-not (Test-Path -LiteralPath $scelta.Yak)) {
    Write-Host "[ERRORE] Yak.exe non trovato in: $($scelta.Dir)" -ForegroundColor Red
    return
}
Write-Host "Uso Rhino : $($scelta.Dir)"
Write-Host ''

$aperti = @(Get-Process -Name Rhino -ErrorAction SilentlyContinue)
if ($aperti.Count -gt 0) {
    Write-Host '[ATTENZIONE] Rhino e'' aperto: lo chiudo prima dell''installazione.' -ForegroundColor Yellow
    Write-Host 'Se ci sono file non salvati, Rhino chiedera'' se salvarli: rispondi nella sua finestra.'
    foreach ($p in $aperti) { try { [void]$p.CloseMainWindow() } catch {} }
    $limite = (Get-Date).AddSeconds(90)
    while ((Get-Process -Name Rhino -ErrorAction SilentlyContinue) -and ((Get-Date) -lt $limite)) {
        Start-Sleep -Seconds 1
    }
    if (Get-Process -Name Rhino -ErrorAction SilentlyContinue) {
        $f = Read-Host 'Rhino non si e'' chiuso. Forzare la chiusura (i dati non salvati si perdono)? [S/N]'
        if ($f -match '^[sSyY]') {
            Get-Process -Name Rhino -ErrorAction SilentlyContinue | Stop-Process -Force
            Start-Sleep -Seconds 2
        }
    }
    if (Get-Process -Name Rhino -ErrorAction SilentlyContinue) {
        Write-Host '[ERRORE] Rhino e'' ancora aperto: installazione annullata.' -ForegroundColor Red
        return
    }
    Write-Host '[OK] Rhino chiuso.' -ForegroundColor Green
    Write-Host ''
}

# ---- 3) rimuove la versione vecchia e installa la nuova
Write-Host 'Rimozione delle versioni precedenti...'
$yakexe = $scelta.Yak
& $yakexe uninstall ruote-gtx 2>&1 | Out-Null
Write-Host "Installazione di $($yak.Name) ..."
& $yakexe install $yak.FullName
if ($LASTEXITCODE -ne 0) {
    Write-Host '[ERRORE] Yak ha restituito un errore (vedi sopra).' -ForegroundColor Red
    return
}

# ---- 4) elimina cartelle di versioni vecchie rimaste
$pkg = Join-Path $env:APPDATA ("McNeel\Rhinoceros\packages\{0}.0\ruote-gtx" -f $scelta.Major)
if (Test-Path $pkg) {
    Get-ChildItem -LiteralPath $pkg -Directory | Where-Object { $_.Name -ne $ver } | ForEach-Object {
        Write-Host "Elimino vecchia versione: $($_.Name)"
        Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
}
$scriptPy = Join-Path $pkg "$ver\ruota_dentata_gtx.py"
$ruiSrc = Join-Path $pkg "$ver\RuoteGTX.rui"
if (-not (Test-Path -LiteralPath $scriptPy)) {
    Write-Host "[ERRORE] File non trovato dopo l'installazione: $scriptPy" -ForegroundColor Red
    return
}
Write-Host "[OK] Installato in: $pkg\$ver" -ForegroundColor Green

# ---- 5) menu .rui, icona e avviatore (non dipendono dal primo avvio)
$utf8 = New-Object Text.UTF8Encoding($false)
$ui = Join-Path $env:APPDATA ("McNeel\Rhinoceros\{0}.0\RuoteGTX" -f $scelta.Major)
New-Item -ItemType Directory -Force -Path $ui | Out-Null
$avv = Join-Path $ui 'avvia_gtx.py'
$launcher = @'
# -*- coding: utf-8 -*-
# Avviatore Ruote GTX: usa sempre la versione piu' recente del pacchetto.
import io, os, sys
import Rhino

def _ver(n):
    try:
        return tuple(int(x) for x in n.split("."))
    except Exception:
        return (0,)

if os.name == "nt":
    base = os.environ.get("APPDATA") or os.path.expanduser("~")
else:
    base = os.path.join(os.path.expanduser("~"), "Library", "Application Support")
radice = os.path.join(base, "McNeel", "Rhinoceros", "packages")
try:
    rv = "%d.0" % int(Rhino.RhinoApp.ExeVersion)
except Exception:
    rv = "8.0"
script = None
for cartella in [rv] + sorted(os.listdir(radice) if os.path.isdir(radice) else [], reverse=True):
    pkg = os.path.join(radice, cartella, "ruote-gtx")
    if os.path.isdir(pkg):
        for v in sorted(os.listdir(pkg), key=_ver, reverse=True):
            cand = os.path.join(pkg, v, "ruota_dentata_gtx.py")
            if os.path.isfile(cand):
                script = cand
                break
    if script:
        break
if not script:
    print("Ruote GTX: pacchetto non trovato in " + radice)
else:
    data = io.open(script, encoding="utf-8").read()
    if sys.version_info[0] < 3:
        data = data.encode("utf-8")
    exec(compile(data, script, "exec"), {"__name__": "__main__", "__file__": script})
'@
[IO.File]::WriteAllText($avv, $launcher, $utf8)
$icona = Join-Path $pkg "$ver\icon.png"
if (Test-Path -LiteralPath $icona) { Copy-Item -LiteralPath $icona -Destination (Join-Path $ui 'icon.png') -Force }
$rui = Join-Path $ui "RuoteGTX_$ver.rui"
if (Test-Path -LiteralPath $ruiSrc) {
    $txt = [IO.File]::ReadAllText($ruiSrc)
    $old = '<script>! _RuotaGTX</script>'
    if ($txt.Contains($old)) {
        $macro = '! -_RunPythonScript "' + [Security.SecurityElement]::Escape($avv) + '"'
        $mappa = @{}
        foreach ($m in [regex]::Matches($txt, '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}')) {
            if (-not $mappa.ContainsKey($m.Value)) { $mappa[$m.Value] = [guid]::NewGuid().ToString() }
        }
        foreach ($k in @($mappa.Keys)) { $txt = $txt.Replace($k, $mappa[$k]) }
        $txt = $txt.Replace('<script>! _RuotaGTX_MENU</script>', '<script>! GTX</script>')
        $txt = $txt.Replace($old, '<script>' + $macro + '</script>')
        try {
            [IO.File]::WriteAllText($rui, $txt, $utf8)
            Write-Host "[OK] Menu e barra copiati: $rui" -ForegroundColor Green
        } catch {
            Write-Host "[!!] File menu non scritto (Rhino lo tiene aperto?): $($_.Exception.Message)" -ForegroundColor Yellow
        }
    } else {
        Write-Host '[!!] Macro del menu non trovata nel file .rui' -ForegroundColor Yellow
    }
} else {
    Write-Host "[!!] RuoteGTX.rui non trovato nel pacchetto: $ruiSrc" -ForegroundColor Yellow
}
Write-Host "[OK] Avviatore: $avv" -ForegroundColor Green
Write-Host ''

# ---- 6) primo avvio: carica il menu e registra gli alias
Write-Host 'Per caricare menu e barra e creare gli alias GTX / RuotaGTX serve un primo avvio di Rhino.'
$r = Read-Host 'Avviare ora Rhino ed eseguire il primo avvio? [S/N]'
if ($r -match '^[sSyY]') {
    $arg = '/runscript="-_RunPythonScript ""{0}"""' -f $scriptPy
    Start-Process -FilePath $scelta.Exe -ArgumentList $arg
    Write-Host "Rhino in avvio: compariranno il menu 'Ruote GTX' e il popup di controllo con la versione $ver."
} else {
    Write-Host ''
    Write-Host 'Primo avvio manuale: in Rhino scrivi  _RunPythonScript  e scegli il file:'
    Write-Host "   $scriptPy"
    Write-Host "Lo script carica da solo il menu: $rui"
}
