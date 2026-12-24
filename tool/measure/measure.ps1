# Measures the app on the connected phone, which must be unlocked and stay so.
# The build has an app ID of its own: the real app and its data are not touched.
#   tool\measure\measure.ps1                 builds, measures, removes the copy
#   tool\measure\measure.ps1 -Apk a.apk,b.apk   compares builds made earlier
param([string[]]$Apk, [int]$Starts = 8, [string[]]$Modes = @('steps', 'work', 'pages'))
$id = 'app.ascend.measure'
$activity = "$id/app.ascend.ascend.AscendActivity"
$folder = "/sdcard/Android/data/$id/files"
if (-not $Apk) {
    flutter build apk --release --split-per-abi --target-platform android-arm64 --android-project-arg measure=true -t tool/measure/main.dart
    if (-not $?) { exit 1 }
    $Apk = 'build\app\outputs\flutter-apk\app-arm64-v8a-release.apk'
}
# Starts the app from nothing and returns what it wrote and how long Android
# waited for its first frame.
function Start-Mode([string]$Mode, [int]$Seconds) {
    adb shell "am force-stop $id; rm -f $folder/*.txt"
    if ($Mode) { adb shell "echo $Mode > $folder/mode.txt" }
    Start-Sleep -Milliseconds 500
    $started = @(adb shell "am start -W -n $activity")
    $lines = @()
    for ($i = 0; $i -lt $Seconds * 2; $i++) {
        Start-Sleep -Milliseconds 500
        $lines = @(adb shell "cat $folder/result.txt 2>/dev/null")
        if ($lines) { break }
    }
    $time = if ("$started" -match 'TotalTime: (\d+)') { [int]$Matches[1] }
    @{ Lines = $lines; Time = $time }
}
foreach ($file in $Apk) {
    "== $(Split-Path $file -Leaf)"
    if (-not (Test-Path $file)) { "There is no $file"; exit 1 }
    $installed = @(adb install -r $file)
    if ("$installed" -notmatch "Success") { $installed; exit 1 }
    '', 'seed', '' | ForEach-Object { Start-Mode $_ 10 | Out-Null }
    $drawn = @(); $dart = @(); $run = @()
    for ($n = 0; $n -lt $Starts; $n++) {
        $start = Start-Mode '' 10
        $drawn += $start.Time
        if ("$($start.Lines)" -match 'main to first frame ([\d.]+)') { $dart += [double]$Matches[1] }
        if ("$($start.Lines)" -match 'main to runApp ([\d.]+)') { $run += [double]$Matches[1] }
    }
    "cold start, tap to first frame (ms):    $(($drawn | Sort-Object) -join ' ')"
    "cold start, main() to first frame (ms): $(($dart | Sort-Object) -join ' ')"
    "cold start, main() to runApp (ms):      $(($run | Sort-Object) -join ' ')"
    foreach ($mode in $Modes) { (Start-Mode $mode 150).Lines }
    adb uninstall $id | Out-Null
}
