Add-Type -AssemblyName System.Drawing

$branding = Join-Path $PSScriptRoot "..\assets\branding"
$drawable = Join-Path $PSScriptRoot "..\android\app\src\main\res\drawable"
New-Item -ItemType Directory -Force -Path $branding | Out-Null

function New-RoundedRectPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function Draw-Sparkle($g, [float]$cx, [float]$cy, [float]$r, [System.Drawing.Color]$color) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddPolygon([System.Drawing.PointF[]]@(
        [System.Drawing.PointF]::new($cx, $cy - $r),
        [System.Drawing.PointF]::new($cx + $r * 0.28, $cy - $r * 0.28),
        [System.Drawing.PointF]::new($cx + $r, $cy),
        [System.Drawing.PointF]::new($cx + $r * 0.28, $cy + $r * 0.28),
        [System.Drawing.PointF]::new($cx, $cy + $r),
        [System.Drawing.PointF]::new($cx - $r * 0.28, $cy + $r * 0.28),
        [System.Drawing.PointF]::new($cx - $r, $cy),
        [System.Drawing.PointF]::new($cx - $r * 0.28, $cy - $r * 0.28)
    ))
    $brush = New-Object System.Drawing.SolidBrush($color)
    $g.FillPath($brush, $path)
    $brush.Dispose()
    $path.Dispose()
}

# Main app icon (1024x1024) with a violet gradient and mint sparkle.
$icon = New-Object System.Drawing.Bitmap 1024, 1024
$g = [System.Drawing.Graphics]::FromImage($icon)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$rect = [System.Drawing.Rectangle]::new(0, 0, 1024, 1024)
$gradient = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $rect,
    [System.Drawing.Color]::FromArgb(255, 139, 108, 255),
    [System.Drawing.Color]::FromArgb(255, 76, 47, 217),
    45
)
$g.FillRectangle($gradient, $rect)
$softBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(24, 255, 255, 255))
$g.FillEllipse($softBrush, 620, -160, 620, 620)
$g.FillEllipse($softBrush, -180, 620, 560, 560)
$softBrush.Dispose()

$checkPen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 94)
$checkPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$checkPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$checkPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.DrawLines($checkPen, [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new(282, 522),
    [System.Drawing.PointF]::new(436, 674),
    [System.Drawing.PointF]::new(744, 344)
))
$checkPen.Dispose()
Draw-Sparkle $g 762 258 72 ([System.Drawing.Color]::FromArgb(255, 46, 211, 161))
$icon.Save((Join-Path $branding "app_icon.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$icon.Dispose()
$gradient.Dispose()

# Adaptive icon foreground (transparent, safe-zone check).
$fg = New-Object System.Drawing.Bitmap 1024, 1024
$g = [System.Drawing.Graphics]::FromImage($fg)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$checkPen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 78)
$checkPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$checkPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$checkPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.DrawLines($checkPen, [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new(330, 520),
    [System.Drawing.PointF]::new(455, 646),
    [System.Drawing.PointF]::new(708, 374)
))
$checkPen.Dispose()
Draw-Sparkle $g 722 312 54 ([System.Drawing.Color]::FromArgb(255, 46, 211, 161))
$fg.Save((Join-Path $branding "app_icon_foreground.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$fg.Dispose()

# Notification status icon (white silhouette on transparency).
$notif = New-Object System.Drawing.Bitmap 96, 96
$g = [System.Drawing.Graphics]::FromImage($notif)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$pen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 11)
$pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.DrawLines($pen, [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new(22, 50),
    [System.Drawing.PointF]::new(40, 68),
    [System.Drawing.PointF]::new(75, 28)
))
$pen.Dispose()
$g.Dispose()
$notif.Save((Join-Path $drawable "ic_stat_taskmate.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$notif.Dispose()

# Splash logo.
$splash = New-Object System.Drawing.Bitmap 360, 360
$g = [System.Drawing.Graphics]::FromImage($splash)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$pen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 26)
$pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.DrawLines($pen, [System.Drawing.PointF[]]@(
    [System.Drawing.PointF]::new(96, 184),
    [System.Drawing.PointF]::new(152, 240),
    [System.Drawing.PointF]::new(270, 114)
))
$pen.Dispose()
Draw-Sparkle $g 274 98 23 ([System.Drawing.Color]::FromArgb(255, 46, 211, 161))
$splash.Save((Join-Path $drawable "splash_logo.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$splash.Dispose()

Write-Output "Brand assets generated."
