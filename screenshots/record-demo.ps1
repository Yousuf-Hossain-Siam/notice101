$ErrorActionPreference = 'Stop'

$adb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
$device = 'emulator-5554'
$package = 'com.example.notice_101'
$remoteVideo = '/sdcard/notice-board-demo.mp4'
$outputVideo = Join-Path $PSScriptRoot 'notice-board-demo.mp4'

if (-not (Test-Path $adb)) {
  throw "Android Debug Bridge was not found at $adb"
}

function Invoke-Device {
  param([Parameter(Mandatory = $true)][string[]]$AdbArguments)

  & $adb -s $device @AdbArguments
  if ($LASTEXITCODE -ne 0) {
    throw "adb command failed: $($AdbArguments -join ' ')"
  }
}

function Tap {
  param([int]$X, [int]$Y)

  Invoke-Device -AdbArguments @('shell', 'input', 'tap', "$X", "$Y")
  Start-Sleep -Milliseconds 250
}

Invoke-Device -AdbArguments @('shell', 'pm', 'clear', $package)
Invoke-Device -AdbArguments @('shell', 'monkey', '-p', $package, '1')
Start-Sleep -Seconds 12

$recorder = Start-Process -FilePath $adb `
  -ArgumentList "-s $device shell screenrecord --time-limit 30 $remoteVideo" `
  -PassThru -NoNewWindow

Start-Sleep -Seconds 3
Tap 320 470
Start-Sleep -Seconds 2
Tap 672 103
Tap 500 225
Tap 320 850
Start-Sleep -Seconds 3
Tap 610 1160
Start-Sleep -Seconds 2
Tap 576 103
Tap 490 225
Start-Sleep -Seconds 1
Tap 270 335
Start-Sleep -Seconds 1
Tap 100 335
Start-Sleep -Seconds 1
Tap 480 103
Start-Sleep -Seconds 1
Tap 480 103
Start-Sleep -Seconds 1
Tap 672 103
Tap 500 320
Start-Sleep -Seconds 7

Wait-Process -Id $recorder.Id -Timeout 45
Invoke-Device -AdbArguments @('pull', $remoteVideo, $outputVideo)
