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

function Write-Result([string]$text) {
  if ($ResultFile -ne "") {
    try { Set-Content -LiteralPath $ResultFile -Value $text -Encoding ASCII -Force } catch { }
  }
}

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
Write-Result ("ok " + $Tag)

# 3) Start the new version and make sure it stays alive for a few seconds.
$dir = Split-Path -Parent $TargetExe
$proc = $null
try {
  $proc = Start-Process -FilePath $TargetExe -WorkingDirectory $dir -PassThru
} catch {
  $msg = $_.Exception.Message
  try { Remove-Item -LiteralPath $TargetExe -Force -ErrorAction SilentlyContinue } catch { }
  try { Move-Item -LiteralPath $old -Destination $TargetExe -Force } catch { }
  Write-Result ("fail:start " + $msg)
  exit 3
}
Start-Sleep -Seconds 3
$alive = $false
if ($proc -ne $null) {
  try { $proc.Refresh(); $alive = -not $proc.HasExited } catch { $alive = $true }
}
if (-not $alive) {
  try { Remove-Item -LiteralPath $TargetExe -Force -ErrorAction SilentlyContinue } catch { }
  try { Move-Item -LiteralPath $old -Destination $TargetExe -Force } catch { }
  Write-Result ("fail:crash " + $Tag)
  exit 4
}

# 4) Clean up backup and the downloaded package.
try { Remove-Item -LiteralPath $old -Force -ErrorAction SilentlyContinue } catch { }
try { if ($NewExe -ne $TargetExe) { Remove-Item -LiteralPath $NewExe -Force -ErrorAction SilentlyContinue } } catch { }
exit 0
