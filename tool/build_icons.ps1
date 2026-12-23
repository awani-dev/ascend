# Makes every file of the four app icons: a peak that is also the A of Ascend, with the sun rising below it.
# Change a shape or a colour here only, then run:
#   powershell -File tool/build_icons.ps1
# The icons in the settings are drawn by lib/features/settings/presentation/app_icon_picker.dart, which a test
# compares with these.
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$utf8 = New-Object Text.UTF8Encoding $false

# On a canvas of 1024 units. darkSun is the sun on the dark background that iOS supplies.
$icons = @(
    @{ id = 'graphite'; back = '#16181D'; peak = '#FFFFFF'; sun = '#FFFFFF'; darkSun = '#FFFFFF' }
    @{ id = 'cobalt'; back = '#1D4ED8'; peak = '#FFFFFF'; sun = '#BFD4FF'; darkSun = '#BFD4FF' }
    @{ id = 'navy'; back = '#14213D'; peak = '#FFFFFF'; sun = '#7FB0FF'; darkSun = '#7FB0FF' }
    @{ id = 'white'; back = '#FFFFFF'; peak = '#14213D'; sun = '#2563EB'; darkSun = '#5B93FF' }
)
$left = 262; $right = 762; $top = 292; $foot = 728; $line = 116
$sunY = 700; $sunRadius = 86

function Save-Text([string]$path, [string]$text) {
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllText($path, $text.Replace("`r`n", "`n"), $utf8)
}

# light:  opaque square, for iOS and the stores, which round the corners themselves.
# legacy: rounded square with clear corners, for Android before 8.
# dark:   the symbol on clear, so iOS can put its own dark background behind it.
# tinted: greyscale on black, which iOS colours.
function Save-Icon([string]$path, [int]$size, $icon, [string]$style, [switch]$alpha) {
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    # Draw large and scale down, for clean edges at small sizes.
    $big = 1024
    $canvas = New-Object Drawing.Bitmap $big, $big, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($canvas)
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
    $color = { param($hex) [Drawing.ColorTranslator]::FromHtml($hex) }
    $peak = $icon.peak; $sun = $icon.sun
    switch ($style) {
        'light' { $g.Clear((& $color $icon.back)) }
        'dark' { $peak = '#FFFFFF'; $sun = $icon.darkSun }
        'tinted' { $g.Clear((& $color '#000000')); $peak = '#FFFFFF'; $sun = '#C8C8C8' }
        'legacy' {
            $corner = New-Object Drawing.Drawing2D.GraphicsPath
            $d = 400; $m = 40; $far = $big - $m - $d
            $corner.AddArc($m, $m, $d, $d, 180, 90); $corner.AddArc($far, $m, $d, $d, 270, 90)
            $corner.AddArc($far, $far, $d, $d, 0, 90); $corner.AddArc($m, $far, $d, $d, 90, 90)
            $corner.CloseFigure()
            $g.FillPath((New-Object Drawing.SolidBrush (& $color $icon.back)), $corner)
        }
    }
    $path2d = New-Object Drawing.Drawing2D.GraphicsPath
    $path2d.AddLine($left, $foot, 512, $top); $path2d.AddLine(512, $top, $right, $foot)
    $pen = New-Object Drawing.Pen (& $color $peak), $line
    $pen.LineJoin = 'Round'; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    $g.DrawPath($pen, $path2d)
    $g.FillEllipse((New-Object Drawing.SolidBrush (& $color $sun)), 512 - $sunRadius, $sunY - $sunRadius, 2 * $sunRadius, 2 * $sunRadius)
    $g.Dispose()

    # The App Store rejects an icon with an alpha channel. Google Play asks for one.
    $format = if ($style -eq 'light' -and -not $alpha) { 'Format24bppRgb' } else { 'Format32bppArgb' }
    $image = New-Object Drawing.Bitmap $size, $size, ([Drawing.Imaging.PixelFormat]::$format)
    $s = [Drawing.Graphics]::FromImage($image)
    $s.InterpolationMode = 'HighQualityBicubic'; $s.PixelOffsetMode = 'HighQuality'
    $edge = New-Object Drawing.Imaging.ImageAttributes
    $edge.SetWrapMode([Drawing.Drawing2D.WrapMode]::TileFlipXY)
    $whole = New-Object Drawing.Rectangle 0, 0, $size, $size
    $s.DrawImage($canvas, $whole, 0, 0, $big, $big, [Drawing.GraphicsUnit]::Pixel, $edge)
    $s.Dispose()
    $image.Save($path, [Drawing.Imaging.ImageFormat]::Png)
    $image.Dispose(); $canvas.Dispose()
}

# Android shows the middle 72 of 108 units.
function Get-Unit([double]$at) { [math]::Round(18 + $at * 72 / 1024, 2).ToString([Globalization.CultureInfo]::InvariantCulture) }
function Get-Length([double]$length) { [math]::Round($length * 72 / 1024, 2).ToString([Globalization.CultureInfo]::InvariantCulture) }
function Get-Vector([string]$comment, [string]$peak, [string]$sun) {
    $r = Get-Length $sunRadius; $d = Get-Length (2 * $sunRadius)
    @"
<?xml version="1.0" encoding="utf-8"?>
<!-- $comment Made by tool/build_icons.ps1. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:pathData="M$(Get-Unit $left),$(Get-Unit $foot)L$(Get-Unit 512),$(Get-Unit $top)L$(Get-Unit $right),$(Get-Unit $foot)"
        android:strokeColor="$peak"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:strokeWidth="$(Get-Length $line)" />
    <path
        android:fillColor="$sun"
        android:pathData="M$(Get-Unit (512 - $sunRadius)),$(Get-Unit $sunY)a$r,$r 0,1 1,$d 0a$r,$r 0,1 1,-$d 0z" />
</vector>

"@
}

$res = Join-Path $root 'android\app\src\main\res'
$assets = Join-Path $root 'ios\Runner\Assets.xcassets'
$design = Join-Path $root 'design\icon'
$contents = [IO.File]::ReadAllText((Join-Path $assets 'AppIcon.appiconset\Contents.json'))
$colors = ''
foreach ($icon in $icons) {
    $isFirst = $icon.id -eq $icons[0].id
    $name = if ($isFirst) { 'ic_launcher' } else { "ic_launcher_$($icon.id)" }
    $colors += "    <color name=`"${name}_background`">$($icon.back)</color>`n"
    Save-Text "$res\drawable\${name}_foreground.xml" (Get-Vector 'Inside the 66dp circle that every launcher shape keeps.' $icon.peak $icon.sun)
    Save-Text "$res\mipmap-anydpi-v26\$name.xml" @"
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/${name}_background" />
    <foreground android:drawable="@drawable/${name}_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>

"@
    foreach ($e in @(@('mdpi', 48), @('hdpi', 72), @('xhdpi', 96), @('xxhdpi', 144), @('xxxhdpi', 192))) {
        Save-Icon "$res\mipmap-$($e[0])\$name.png" $e[1] $icon 'legacy'
    }

    # Xcode makes every other size from these.
    $title = $icon.id.Substring(0, 1).ToUpper() + $icon.id.Substring(1)
    $set = if ($isFirst) { 'AppIcon' } else { "AppIcon$title" }
    foreach ($style in 'light', 'dark', 'tinted') {
        Save-Icon "$assets\$set.appiconset\AppIcon-$style.png" 1024 $icon $style
    }
    if (-not $isFirst) { Save-Text "$assets\$set.appiconset\Contents.json" $contents }

    # The masters, whole and in layers.
    $peakSvg = "<path id=`"peak`" fill=`"none`" stroke=`"$($icon.peak)`" stroke-width=`"$line`" stroke-linecap=`"round`" stroke-linejoin=`"round`" d=`"M$left ${foot}L512 ${top}L$right $foot`"/>"
    $sunSvg = "<circle id=`"sun`" cx=`"512`" cy=`"$sunY`" r=`"$sunRadius`" fill=`"$($icon.sun)`"/>"
    $backSvg = "<rect id=`"background`" width=`"1024`" height=`"1024`" fill=`"$($icon.back)`"/>"
    $svg = { param($inner) "<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"1024`" height=`"1024`" viewBox=`"0 0 1024 1024`">`n$inner`n</svg>`n" }
    Save-Text "$design\$($icon.id)\master.svg" (& $svg "<title>Ascend, $($icon.id)</title>`n$backSvg`n<g id=`"foreground`">`n$peakSvg`n$sunSvg`n</g>")
    Save-Text "$design\$($icon.id)\layer-1-background.svg" (& $svg $backSvg)
    Save-Text "$design\$($icon.id)\layer-2-peak.svg" (& $svg $peakSvg)
    Save-Text "$design\$($icon.id)\layer-3-sun.svg" (& $svg $sunSvg)
    Save-Icon "$design\$($icon.id)\app-store-1024.png" 1024 $icon 'light'
    Save-Icon "$design\$($icon.id)\google-play-512.png" 512 $icon 'light' -alpha
}
Save-Text "$res\values\ic_launcher_colors.xml" "<?xml version=`"1.0`" encoding=`"utf-8`"?>`n<!-- Made by tool/build_icons.ps1. -->`n<resources>`n$colors</resources>`n"
Save-Text "$res\drawable\ic_launcher_monochrome.xml" (Get-Vector 'One colour, which themed icons replace with the user''s own.' '#FFFFFFFF' '#FFFFFFFF')
