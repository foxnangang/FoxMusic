# FoxMusic auto-update helper (ASCII only: Windows PowerShell 5.1 reads BOM-less scripts as ANSI).
# Started hidden by the app (via launch.vbs -> wscript); waits for the running app to exit,
# replaces FoxMusic.exe with the downloaded file, restarts it, rolls back on failure.
param(
  [Parameter(Mandatory=$true)][string]$TargetExe,
  [Parameter(Mandatory=$true)][string]$NewExe,
  [string]$ResultFile = "",
  [string]$Tag = "",
  [int]$WaitMs = 30000
)
$ErrorActionPreference = "Stop"

function Write-Log([string]$text) {
  if ($ResultFile -eq "") { return }
  try {
    $lf = Join-Path (Split-Path -Parent $ResultFile) "updater.log"
    Add-Content -LiteralPath $lf -Value ((Get-Date).ToString("yyyy-MM-dd HH:mm:ss.fff") + " " + $text) -Encoding UTF8
  } catch { }
}

function Write-Result([string]$text) {
  Write-Log ("result=" + $text)
  if ($ResultFile -ne "") {
    try { Set-Content -LiteralPath $ResultFile -Value $text -Encoding ASCII -Force } catch { }
  }
}

Write-Log ("start target=" + $TargetExe + " new=" + $NewExe + " tag=" + $Tag)

# 1) Wait until the running application closes its executable file handle.
$deadline = (Get-Date).AddMilliseconds($WaitMs)
$ready = $false
while ((Get-Date) -lt $deadline) {
  try {
    $fs = [System.IO.File]::Open($TargetExe, [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
    $fs.Close()
    $fs.Dispose()
    $ready = $true
    break
  } catch {
    Start-Sleep -Milliseconds 150
  }
}
Write-Log ("lock_ready=" + $ready)
if (-not $ready) { Write-Result ("fail:busy " + $Tag); exit 1 }

# 2) Replace TargetExe with NewExe (keep TargetExe.old as a rollback copy).
$old = $TargetExe + ".old"
try {
  if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Force -ErrorAction SilentlyContinue }
  Move-Item -LiteralPath $TargetExe -Destination $old -Force
  Copy-Item -LiteralPath $NewExe -Destination $TargetExe -Force
} catch {
  $msg = $_.Exception.Message
  if (-not (Test-Path -LiteralPath $TargetExe) -and (Test-Path -LiteralPath $old)) {
    try { Move-Item -LiteralPath $old -Destination $TargetExe -Force } catch { }
  }
  Write-Result ("fail:replace " + $msg)
  exit 2
}

# Mark success before starting so the new instance can report it on first launch.
Write-Log "replaced ok"
Write-Result ("ok " + $Tag)

# 3) Start the new version and make sure it stays alive for a few seconds (one retry on quick exit).
$dir = Split-Path -Parent $TargetExe
$alive = $false
$lastExitCode = ""
$tryIndex = 0
while ($tryIndex -lt 2 -and -not $alive) {
  $tryIndex = $tryIndex + 1
  $proc = $null
  try {
    $proc = Start-Process -FilePath $TargetExe -WorkingDirectory $dir -PassThru
    Write-Log ("try=" + $tryIndex + " started pid=" + $proc.Id)
  } catch {
    $msg = $_.Exception.Message
    Write-Log ("try=" + $tryIndex + " start failed: " + $msg)
    if ($tryIndex -ge 2) {
      try { Remove-Item -LiteralPath $TargetExe -Force -ErrorAction SilentlyContinue } catch { }
      try { Move-Item -LiteralPath $old -Destination $TargetExe -Force } catch { }
      Write-Result ("fail:start " + $msg)
      exit 3
    }
    Start-Sleep -Milliseconds 800
    continue
  }
  Start-Sleep -Seconds 3
  try {
    $proc.Refresh()
    $alive = -not $proc.HasExited
    Write-Log ("try=" + $tryIndex + " alive=" + $alive + " hasExited=" + $proc.HasExited)
    if (-not $alive) { $lastExitCode = " exit=" + $proc.ExitCode }
  } catch {
    $alive = $true
    Write-Log ("try=" + $tryIndex + " refresh failed; assume alive")
  }
  if (-not $alive -and $tryIndex -lt 2) {
    Write-Log ("try=" + $tryIndex + " exited quickly;" + $lastExitCode + ", retrying once")
    Start-Sleep -Milliseconds 800
  }
}
if (-not $alive) {
  try { Remove-Item -LiteralPath $TargetExe -Force -ErrorAction SilentlyContinue } catch { }
  try { Move-Item -LiteralPath $old -Destination $TargetExe -Force } catch { }
  Write-Result ("fail:crash " + $Tag + $lastExitCode)
  exit 4
}

# 4) Clean up backup and the downloaded package.
try { Remove-Item -LiteralPath $old -Force -ErrorAction SilentlyContinue } catch { }
try { if ($NewExe -ne $TargetExe) { Remove-Item -LiteralPath $NewExe -Force -ErrorAction SilentlyContinue } } catch { }
Write-Log "done"
exit 0
