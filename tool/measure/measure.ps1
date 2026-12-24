# Measures the app on the connected phone, which must be unlocked and stay so.
# The build has an app ID of its own: the real app and its data are not touched.
#   tool\measure\measure.ps1                 builds, measures, removes the copy
#   tool\measure\measure.ps1 -Apk a.apk,b.apk   compares builds made earlier
param([string[]]$Apk, [int]$Starts = 8)
$id = 'app.ascend.measure'
$activity = "$id/app.ascend.ascend.AscendActivity"
if (-not $Apk) {
    flutter build apk --profile --split-per-abi --target-platform android-arm64 -t tool/measure/main.dart
    if (-not $?) { exit 1 }
    $Apk = 'build\app\outputs\flutter-apk\app-arm64-v8a-profile.apk'
}
function Start-Mode([string]$Route, [int]$Seconds) {
    adb shell am force-stop $id
    adb logcat -c
    if ($Route) { adb shell "am start -n $activity --es route '$Route'" | Out-Null }
    else { adb shell "am start -n $activity" | Out-Null }
    for ($i = 0; $i -lt $Seconds * 2; $i++) {
        Start-Sleep -Milliseconds 500
        $log = @(adb logcat -d -s flutter:I ActivityTaskManager:I)
        if ($log -match 'MEASURE\|done') { break }
    }
    Start-Sleep -Milliseconds 700
    @(adb logcat -d -s flutter:I ActivityTaskManager:I)
}
foreach ($file in $Apk) {
    "== $file"
    adb install -r $file | Select-Object -Last 1
    Start-Mode 'seed' 20 | Out-Null
    Start-Mode '' 20 | Out-Null
    $drawn = @(); $dart = @()
    for ($n = 0; $n -lt $Starts; $n++) {
        $log = Start-Mode '' 20
        foreach ($line in $log) {
            if ($line -match "Fully drawn $id.*: \+(?:(\d+)s)?(\d+)ms") { $drawn += 1000 * [int]$Matches[1] + [int]$Matches[2] }
            if ($line -match 'main to first frame ([\d.]+) ms') { $dart += [double]$Matches[1] }
        }
    }
    "start, from the tap to the first frame (ms): $(($drawn | Sort-Object) -join ' ')"
    "start, from main() to the first frame (ms): $(($dart | Sort-Object) -join ' ')"
    foreach ($mode in 'steps', 'work', '/?pages') {
        Start-Mode $mode 180 | ForEach-Object { if ($_ -match 'MEASURE\|\w+\|(.*)') { $Matches[1] } }
    }
    adb uninstall $id | Out-Null
}
