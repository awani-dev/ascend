# Makes every file of the app icons: four shapes, each in six colours. Change a shape or a colour here and in
# lib/features/settings/domain/app_icon.dart, which a test compares with these files, then run:
#   powershell -File tool/build_icons.ps1
# The images for the stores are made for the default icon. For another one:
#   powershell -File tool/build_icons.ps1 -Store star_cobalt
param([string]$Store = 'dome_black')
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent
$utf8 = New-Object Text.UTF8Encoding $false
$invariant = [Globalization.CultureInfo]::InvariantCulture

# On a canvas of 1024 units. Paths have only absolute M, L, C and Z, so that this file, Dart, Android and SVG read
# them alike. A part is filled, or drawn as a line where it has a width. The first shape and colour are the default.
$shapes = @(
    @{ id = 'dome'; parts = @(
        @{ path = 'M 284 646 C 260.2 646 242 622.2 242 560 C 242 430 336 320 512 250 C 688 320 782 430 782 560 C 782 622.2 763.8 646 740 646 Z' }
        @{ path = 'M 264 692 L 760 692 C 772.2 692 782 701.8 782 714 L 782 744 C 782 756.2 772.2 766 760 766 L 264 766 C 251.8 766 242 756.2 242 744 L 242 714 C 242 701.8 251.8 692 264 692 Z'; accent = $true }) }
    @{ id = 'crescent'; parts = @(
        @{ path = 'M 560 226 C 441.3 203.6 320.9 255.6 255.8 357.4 C 190.7 459.2 194 590.3 264.1 688.6 C 334.2 787 457.1 832.9 574.5 804.6 C 691.9 776.3 780.4 679.5 798 560 C 750 663.6 634.7 718 524.2 689.1 C 413.7 660.3 339.8 556.5 348.6 442.6 C 357.4 328.8 446.4 237.5 560 226 Z' }
        @{ path = 'M 764 372 C 764 425 721 468 668 468 C 615 468 572 425 572 372 C 572 319 615 276 668 276 C 721 276 764 319 764 372 Z'; accent = $true }) }
    @{ id = 'gateway'; parts = @(
        @{ path = 'M 276 744 L 276 528 C 276 404 384 320 512 252 C 640 320 748 404 748 528 L 748 744'; width = 88 }
        @{ path = 'M 404 788 L 404 568 C 404 496 456 448 512 412 C 568 448 620 496 620 568 L 620 788 Z'; accent = $true }) }
    @{ id = 'star'; parts = @(
        # The arch is a hole, so that it stays open on every background.
        @{ path = 'M 502.1 162.1 C 507.5 156.7 516.5 156.7 521.9 162.1 L 617.4 257.6 L 752.4 257.6 C 760.1 257.6 766.4 263.9 766.4 271.6 L 766.4 406.6 L 861.9 502.1 C 867.3 507.5 867.3 516.5 861.9 521.9 L 766.4 617.4 L 766.4 752.4 C 766.4 760.1 760.1 766.4 752.4 766.4 L 617.4 766.4 L 521.9 861.9 C 516.5 867.3 507.5 867.3 502.1 861.9 L 406.6 766.4 L 271.6 766.4 C 263.9 766.4 257.6 760.1 257.6 752.4 L 257.6 617.4 L 162.1 521.9 C 156.7 516.5 156.7 507.5 162.1 502.1 L 257.6 406.6 L 257.6 271.6 C 257.6 263.9 263.9 257.6 271.6 257.6 L 406.6 257.6 Z M 388 690 L 388 524 C 388 436 444 376 512 330 C 580 376 636 436 636 524 L 636 690 Z' }) }
)
# darkMain and darkAccent are for the dark background that iOS supplies.
$colors = @(
    @{ id = 'black'; back = '#000000'; main = '#FFFFFF'; accent = '#FFFFFF' }
    @{ id = 'graphite'; back = '#16181D'; main = '#FFFFFF'; accent = '#7FB0FF' }
    @{ id = 'cobalt'; back = '#1D4ED8'; main = '#FFFFFF'; accent = '#BFD4FF' }
    @{ id = 'navy'; back = '#14213D'; main = '#FFFFFF'; accent = '#7FB0FF' }
    @{ id = 'emerald'; back = '#065F46'; main = '#FFFFFF'; accent = '#A7F3D0' }
    @{ id = 'white'; back = '#FFFFFF'; main = '#14213D'; accent = '#2563EB'; darkMain = '#FFFFFF'; darkAccent = '#5B93FF' }
)

function Save-Text([string]$path, [string]$text) {
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllText($path, $text.Replace("`r`n", "`n"), $utf8)
}
function Get-Color([string]$hex) { [Drawing.ColorTranslator]::FromHtml($hex) }

function Get-Outline([string]$path) {
    $outline = New-Object Drawing.Drawing2D.GraphicsPath
    $outline.FillMode = 'Alternate'
    $tokens = $path.Split(' '); $at = $null
    for ($i = 0; $i -lt $tokens.Count) {
        $count = @{ M = 2; L = 2; C = 6; Z = 0 }[$tokens[$i]]
        $n = @(for ($k = 1; $k -le $count; $k++) { [single]::Parse($tokens[$i + $k], $invariant) })
        switch -CaseSensitive ($tokens[$i]) {
            'M' { $outline.StartFigure(); $at = $n }
            'L' { $outline.AddLine($at[0], $at[1], $n[0], $n[1]); $at = $n }
            'C' { $outline.AddBezier($at[0], $at[1], $n[0], $n[1], $n[2], $n[3], $n[4], $n[5]); $at = $n[4..5] }
            'Z' { $outline.CloseFigure() }
        }
        $i += $count + 1
    }
    , $outline
}

# light:  opaque square, for iOS and the stores, which round the corners themselves.
# legacy: rounded square with clear corners, for Android before 8.
# dark:   the symbol on clear, so iOS can put its own dark background behind it.
# tinted: greyscale on black, which iOS colours.
function Save-Icon([string]$path, [int]$size, $shape, $color, [string]$style, [switch]$alpha) {
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    # The App Store rejects an icon with an alpha channel. Google Play asks for one.
    $format = if ($style -in 'light', 'tinted' -and -not $alpha) { 'Format24bppRgb' } else { 'Format32bppArgb' }
    $image = New-Object Drawing.Bitmap $size, $size, ([Drawing.Imaging.PixelFormat]::$format)
    $g = [Drawing.Graphics]::FromImage($image)
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
    $g.ScaleTransform($size / 1024, $size / 1024)
    $main = $color.main; $accent = $color.accent
    switch ($style) {
        'light' { $g.Clear((Get-Color $color.back)) }
        'dark' { if ($color.darkMain) { $main = $color.darkMain; $accent = $color.darkAccent } }
        'tinted' { $g.Clear((Get-Color '#000000')); $main = '#FFFFFF'; $accent = '#C8C8C8' }
        'legacy' {
            $corner = New-Object Drawing.Drawing2D.GraphicsPath
            $d = 400; $m = 40; $far = 1024 - $m - $d
            $corner.AddArc($m, $m, $d, $d, 180, 90); $corner.AddArc($far, $m, $d, $d, 270, 90)
            $corner.AddArc($far, $far, $d, $d, 0, 90); $corner.AddArc($m, $far, $d, $d, 90, 90)
            $corner.CloseFigure()
            $g.FillPath((New-Object Drawing.SolidBrush (Get-Color $color.back)), $corner)
        }
    }
    foreach ($part in $shape.parts) {
        $paint = Get-Color $(if ($part.accent) { $accent } else { $main })
        $outline = Get-Outline $part.path
        if ($part.width) {
            $pen = New-Object Drawing.Pen $paint, $part.width
            $pen.LineJoin = 'Round'; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
            $g.DrawPath($pen, $outline)
        } else {
            $g.FillPath((New-Object Drawing.SolidBrush $paint), $outline)
        }
    }
    $g.Dispose()
    $image.Save($path, [Drawing.Imaging.ImageFormat]::Png)
    $image.Dispose()
}

# $edge is how much of the canvas is cut off on each side; below zero, how much is added.
function Get-Vector([string]$comment, [int]$size, [int]$edge, $shape, [string]$main, [string]$accent) {
    $view = 1024 - 2 * $edge
    $parts = foreach ($part in $shape.parts) {
        $paint = if ($part.accent) { $accent } else { $main }
        if ($part.width) {
            "        <path`n            android:pathData=`"$($part.path)`"`n            android:strokeColor=`"$paint`"`n            android:strokeLineCap=`"round`"`n            android:strokeLineJoin=`"round`"`n            android:strokeWidth=`"$($part.width)`" />"
        } else {
            "        <path`n            android:fillColor=`"$paint`"`n            android:fillType=`"evenOdd`"`n            android:pathData=`"$($part.path)`" />"
        }
    }
    @"
<?xml version="1.0" encoding="utf-8"?>
<!-- $comment Made by tool/build_icons.ps1. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="${size}dp"
    android:height="${size}dp"
    android:viewportWidth="$view"
    android:viewportHeight="$view">
    <group
        android:translateX="$(-$edge)"
        android:translateY="$(-$edge)">
$($parts -join "`n")
    </group>
</vector>

"@
}

function Get-Svg([string]$inner) { "<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"1024`" height=`"1024`" viewBox=`"0 0 1024 1024`">`n$inner`n</svg>`n" }
function Get-SvgPart($part, $color) {
    $paint = if ($part.accent) { $color.accent } else { $color.main }
    $id = if ($part.accent) { 'accent' } else { 'main' }
    if ($part.width) {
        "<path id=`"$id`" fill=`"none`" stroke=`"$paint`" stroke-width=`"$($part.width)`" stroke-linecap=`"round`" stroke-linejoin=`"round`" d=`"$($part.path)`"/>"
    } else { "<path id=`"$id`" fill=`"$paint`" fill-rule=`"evenodd`" d=`"$($part.path)`"/>" }
}

$res = Join-Path $root 'android\app\src\main\res'
$symbols = Join-Path $root 'packages\ascend_native\android\src\main\res\drawable'
$assets = Join-Path $root 'ios\Runner\Assets.xcassets'
$design = Join-Path $root 'design\icon'
$contents = [IO.File]::ReadAllText((Join-Path $assets 'AppIcon.appiconset\Contents.json'))
$values = ''; $aliases = ''
foreach ($color in $colors) { $values += "    <color name=`"ic_launcher_$($color.id)`">$($color.back)</color>`n" }
foreach ($shape in $shapes) {
    # Android shows the middle 72 of 108 units.
    Save-Text "$res\drawable\ic_launcher_$($shape.id)_monochrome.xml" (Get-Vector 'One colour, which themed icons replace with the user''s own.' 108 -256 $shape '#FFFFFFFF' '#FFFFFFFF')
    Save-Text "$symbols\ascend_ic_symbol_$($shape.id).xml" (Get-Vector 'The app icon in one colour, for notifications.' 24 148 $shape '#FFFFFFFF' '#FFFFFFFF')
    foreach ($color in $colors) {
        $id = "$($shape.id)_$($color.id)"
        $isFirst = $shape -eq $shapes[0] -and $color -eq $colors[0]
        $name = "ic_launcher_$id"
        Save-Text "$res\drawable\${name}_foreground.xml" (Get-Vector 'Inside the 66dp circle that every launcher shape keeps.' 108 -256 $shape $color.main $color.accent)
        Save-Text "$res\mipmap-anydpi-v26\$name.xml" @"
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_$($color.id)" />
    <foreground android:drawable="@drawable/${name}_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_$($shape.id)_monochrome" />
</adaptive-icon>

"@
        # Android 7 alone uses this, and scales it.
        Save-Icon "$res\mipmap-xxhdpi\$name.png" 144 $shape $color 'legacy'

        $title = ($id.Split('_') | ForEach-Object { $_.Substring(0, 1).ToUpper() + $_.Substring(1) }) -join ''
        $alias = if ($isFirst) { 'MainActivity' } else { "Icon$title" }
        $aliases += @"
        <activity-alias
            android:name=".$alias"
            android:enabled="$("$isFirst".ToLower())"
            android:exported="true"
            android:icon="@mipmap/$name"
            android:targetActivity=".AscendActivity">
            <meta-data android:name="app.ascend.icon" android:value="$id" />
            <meta-data android:name="io.flutter.embedding.android.NormalTheme" android:resource="@style/NormalTheme" />
            <meta-data android:name="android.app.shortcuts" android:resource="@xml/shortcuts" />
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity-alias>

"@
        # Xcode makes every other size from these.
        $set = if ($isFirst) { 'AppIcon' } else { $id }
        foreach ($style in 'light', 'dark', 'tinted') { Save-Icon "$assets\$set.appiconset\AppIcon-$style.png" 1024 $shape $color $style }
        if (-not $isFirst) { Save-Text "$assets\$set.appiconset\Contents.json" $contents }

        # The master, with the background and the symbol apart.
        $back = "<rect id=`"background`" width=`"1024`" height=`"1024`" fill=`"$($color.back)`"/>"
        $drawn = @($shape.parts | ForEach-Object { Get-SvgPart $_ $color })
        Save-Text "$design\$id.svg" (Get-Svg "<title>Ascend, $($shape.id), $($color.id)</title>`n$back`n<g id=`"foreground`">`n$($drawn -join "`n")`n</g>")
        if ($id -eq $Store) {
            Save-Text "$design\store\layer-1-background.svg" (Get-Svg $back)
            for ($i = 0; $i -lt $drawn.Count; $i++) { Save-Text "$design\store\layer-$($i + 2)-symbol.svg" (Get-Svg $drawn[$i]) }
            Save-Icon "$design\store\app-store-1024.png" 1024 $shape $color 'light'
            Save-Icon "$design\store\google-play-512.png" 512 $shape $color 'light' -alpha
        }
    }
}
Save-Text "$res\values\ic_launcher_colors.xml" "<?xml version=`"1.0`" encoding=`"utf-8`"?>`n<!-- Made by tool/build_icons.ps1. -->`n<resources>`n$values</resources>`n"
$manifest = Join-Path $root 'android\app\src\main\AndroidManifest.xml'
$old = [IO.File]::ReadAllText($manifest)
$new = [regex]::Replace($old, '(?s)( *<activity-alias.*</activity-alias>\r?\n)', { param($m) $aliases.Replace("`r`n", "`n") })
Save-Text $manifest $new
