# Draws the app icon: the sun rising in an arch, before a dawn sky. Coordinates match the Android vectors in
# res/drawable, which use a 108-unit canvas whose middle 72 units are visible.
#   powershell -File tool/build_icons.ps1
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent

function New-Color([string]$hex) { [Drawing.ColorTranslator]::FromHtml($hex) }

# light:  opaque square, the iOS default. The system rounds the corners.
# legacy: rounded square with clear corners, for Android before 8.
# dark:   arch on clear, so iOS can put its own dark background behind it.
# tinted: greyscale on black, which iOS colours.
function Save-Icon([string]$path, [int]$size, [string]$style) {
    # Draw large and scale down, for clean edges at small sizes.
    $big = 1024
    $canvas = New-Object Drawing.Bitmap $big, $big, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($canvas)
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
    $all = New-Object Drawing.Rectangle 0, 0, $big, $big
    # The gradient spans the whole 108 units, of which the middle 72 show.
    $sky = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.PointF 0, (-0.26 * $big)), (New-Object Drawing.PointF 0, (1.26 * $big)), (New-Color '#10183A'), (New-Color '#FFA36B')
    $blend = New-Object Drawing.Drawing2D.ColorBlend 3
    $blend.Colors = @((New-Color '#10183A'), (New-Color '#47398A'), (New-Color '#FFA36B'))
    $blend.Positions = [single[]]@(0, 0.5, 1)
    $sky.InterpolationColors = $blend
    switch ($style) {
        'light' { $g.FillRectangle($sky, $all) }
        'tinted' { $g.Clear((New-Color '#000000')) }
        'legacy' {
            $corner = New-Object Drawing.Drawing2D.GraphicsPath
            $d = 400; $m = 40; $far = $big - $m - $d
            $corner.AddArc($m, $m, $d, $d, 180, 90); $corner.AddArc($far, $m, $d, $d, 270, 90)
            $corner.AddArc($far, $far, $d, $d, 0, 90); $corner.AddArc($m, $far, $d, $d, 90, 90)
            $corner.CloseFigure()
            $g.FillPath($sky, $corner)
        }
    }
    $unit = $big / 72
    function At([double]$x, [double]$y) { New-Object Drawing.PointF ([single](($x - 18) * $unit)), ([single](($y - 18) * $unit)) }
    # The arch of a mihrab.
    $arch = New-Object Drawing.Drawing2D.GraphicsPath
    $arch.AddLine((At 37.5 73), (At 37.5 55.33))
    $arch.AddBezier((At 37.5 55.33), (At 37.5 44.84), (At 44.11 35.5), (At 54 32))
    $arch.AddBezier((At 54 32), (At 63.89 35.5), (At 70.5 44.84), (At 70.5 55.33))
    $arch.AddLine((At 70.5 55.33), (At 70.5 73))
    $pen = New-Object Drawing.Pen (New-Color '#FFFFFF'), ([single](5.5 * $unit))
    $pen.LineJoin = 'Round'; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    $g.DrawPath($pen, $arch)
    # The sun rising in it.
    $gold = if ($style -eq 'tinted') { '#C8C8C8' } else { '#FFC857' }
    $corner = At 45.5 66.5
    $g.FillPie((New-Object Drawing.SolidBrush (New-Color $gold)), $corner.X, $corner.Y, [single](17 * $unit), [single](17 * $unit), 180, 180)
    $g.Dispose()

    # The App Store rejects a default icon with an alpha channel.
    $format = if ($style -eq 'light') { 'Format24bppRgb' } else { 'Format32bppArgb' }
    $icon = New-Object Drawing.Bitmap $size, $size, ([Drawing.Imaging.PixelFormat]::$format)
    $s = [Drawing.Graphics]::FromImage($icon)
    $s.InterpolationMode = 'HighQualityBicubic'; $s.PixelOffsetMode = 'HighQuality'
    $edge = New-Object Drawing.Imaging.ImageAttributes
    $edge.SetWrapMode([Drawing.Drawing2D.WrapMode]::TileFlipXY)
    $whole = New-Object Drawing.Rectangle 0, 0, $size, $size
    $s.DrawImage($canvas, $whole, 0, 0, $big, $big, [Drawing.GraphicsUnit]::Pixel, $edge)
    $s.Dispose()
    $icon.Save($path, [Drawing.Imaging.ImageFormat]::Png)
    $icon.Dispose(); $canvas.Dispose()
}

$res = Join-Path $root 'android\app\src\main\res'
foreach ($e in @(@('mdpi', 48), @('hdpi', 72), @('xhdpi', 96), @('xxhdpi', 144), @('xxxhdpi', 192))) {
    Save-Icon (Join-Path $res "mipmap-$($e[0])\ic_launcher.png") $e[1] 'legacy'
}
# Xcode makes every other size from these.
$set = Join-Path $root 'ios\Runner\Assets.xcassets\AppIcon.appiconset'
foreach ($style in 'light', 'dark', 'tinted') {
    Save-Icon (Join-Path $set "AppIcon-$style.png") 1024 $style
}
