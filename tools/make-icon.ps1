# Draws the LlanoFanSync icon at every size natively (vector -> pixels) and packs them into assets\LlanoFanSync.ico.
# Run:  powershell -ExecutionPolicy Bypass -File tools\make-icon.ps1
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$assets = Join-Path $root 'assets'
New-Item -ItemType Directory -Force $assets | Out-Null

function Polar([double]$cx, [double]$cy, [double]$r, [double]$deg) {
    $a = $deg * [Math]::PI / 180
    return New-Object System.Drawing.PointF ([float]($cx + $r * [Math]::Cos($a))), ([float]($cy + $r * [Math]::Sin($a)))
}
function RoundRect([System.Drawing.Drawing2D.GraphicsPath]$p, [float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
}
function Draw([int]$s) {
    $bmp = New-Object System.Drawing.Bitmap $s, $s, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.CompositingQuality = 'HighQuality'
    $g.Clear([System.Drawing.Color]::Transparent)
    $small = $s -le 24
    $k = $s / 256.0
    $c = $s / 2.0

    # tile: deep navy with a soft diagonal gradient
    $m = if ($small) { 0.5 } else { 8 * $k }
    $tile = New-Object System.Drawing.Drawing2D.GraphicsPath
    RoundRect $tile $m $m ($s - 2 * $m) ($s - 2 * $m) ([float]([Math]::Max(2, 56 * $k)))
    $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF 0, 0), (New-Object System.Drawing.PointF $s, $s),
        ([System.Drawing.Color]::FromArgb(255, 18, 34, 66)), ([System.Drawing.Color]::FromArgb(255, 8, 13, 28))
    $g.FillPath($bg, $tile)
    if (-not $small) {
        $edge = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(90, 56, 189, 248)), ([float](3 * $k))
        $g.DrawPath($edge, $tile)
    }

    # airflow ring with an orange "sync" segment
    if (-not $small) {
        $rr = 98 * $k; $rw = [float](9 * $k)
        $ring = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(150, 56, 189, 248)), $rw
        $ring.StartCap = 'Round'; $ring.EndCap = 'Round'
        $g.DrawArc($ring, [float]($c - $rr), [float]($c - $rr), [float](2 * $rr), [float](2 * $rr), 200, 250)
        $sync = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 251, 146, 60)), $rw
        $sync.StartCap = 'Round'; $sync.EndCap = 'Round'
        $g.DrawArc($sync, [float]($c - $rr), [float]($c - $rr), [float](2 * $rr), [float](2 * $rr), 110, 70)
    }

    # fan blades: swept, cyan -> blue
    $blades = if ($small) { 5 } else { 7 }
    $rh = if ($small) { 26 * $k } else { 24 * $k }
    $rt = if ($small) { 118 * $k } else { 84 * $k }
    $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF ([float]($c - $rt)), ([float]($c - $rt))),
        (New-Object System.Drawing.PointF ([float]($c + $rt)), ([float]($c + $rt))),
        ([System.Drawing.Color]::FromArgb(255, 103, 232, 249)), ([System.Drawing.Color]::FromArgb(255, 59, 130, 246))
    # each blade: narrow at the hub, sweeps forward, runs along the outer edge, curves back to the hub
    $lead = 38; $span = 34; $root = 26                       # degrees: leading tip offset, outer edge length, hub width
    $outline = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 10, 18, 38)), ([float]([Math]::Max(1, 3 * $k)))
    for ($i = 0; $i -lt $blades; $i++) {
        $t = -90 + $i * 360.0 / $blades
        $p = New-Object System.Drawing.Drawing2D.GraphicsPath
        $a = Polar $c $c $rh $t
        $b = Polar $c $c $rt ($t + $lead)
        $p.AddBezier($a, (Polar $c $c ($rt * 0.55) ($t - 4)), (Polar $c $c ($rt * 0.92) ($t + $lead * 0.45)), $b)
        $p.AddArc([float]($c - $rt), [float]($c - $rt), [float](2 * $rt), [float](2 * $rt), [float]($t + $lead), [float]$span)
        $e = Polar $c $c $rt ($t + $lead + $span)
        $p.AddBezier($e, (Polar $c $c ($rt * 0.78) ($t + $lead + $span - 4)), (Polar $c $c ($rh * 1.55) ($t + $root + 8)), (Polar $c $c $rh ($t + $root)))
        $p.CloseFigure()
        $g.FillPath($grad, $p)
        if (-not $small) { $g.DrawPath($outline, $p) }
    }

    # hub
    $hr = if ($small) { 20 * $k } else { 24 * $k }
    $hub = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 226, 246, 255))
    $g.FillEllipse($hub, [float]($c - $hr), [float]($c - $hr), [float](2 * $hr), [float](2 * $hr))
    if (-not $small) {
        $ir = 10 * $k
        $core = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 14, 26, 52))
        $g.FillEllipse($core, [float]($c - $ir), [float]($c - $ir), [float](2 * $ir), [float](2 * $ir))
    }
    $g.Dispose()
    return $bmp
}

$sizes = 16, 20, 24, 32, 40, 48, 64, 96, 128, 256
$pngs = @()
foreach ($s in $sizes) {
    $b = Draw $s
    if ($s -eq 256) {                                        # 256 px: PNG frame
        $ms = New-Object System.IO.MemoryStream
        $b.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
        $b.Save((Join-Path $assets 'icon-256.png'), [System.Drawing.Imaging.ImageFormat]::Png)
        $pngs += , $ms.ToArray()
    } else {                                                 # smaller: classic 32-bit DIB frame (most compatible)
        $ms = New-Object System.IO.MemoryStream
        $bw = New-Object System.IO.BinaryWriter $ms
        $bw.Write([UInt32]40); $bw.Write([Int32]$s); $bw.Write([Int32]($s * 2)); $bw.Write([UInt16]1); $bw.Write([UInt16]32)
        $bw.Write([UInt32]0); $bw.Write([UInt32]($s * $s * 4)); $bw.Write([Int32]0); $bw.Write([Int32]0); $bw.Write([UInt32]0); $bw.Write([UInt32]0)
        for ($y = $s - 1; $y -ge 0; $y--) {                  # bottom-up BGRA
            for ($x = 0; $x -lt $s; $x++) { $px = $b.GetPixel($x, $y); $bw.Write([byte]$px.B); $bw.Write([byte]$px.G); $bw.Write([byte]$px.R); $bw.Write([byte]$px.A) }
        }
        $maskRow = [int]([Math]::Ceiling($s / 32.0) * 4)    # AND mask: all 0 (alpha channel does the work)
        $bw.Write((New-Object byte[] ($maskRow * $s)))
        $bw.Flush()
        $pngs += , $ms.ToArray()
    }
    $b.Dispose()
}
# ICO container: header, one directory entry per size, then the images
$out = New-Object System.IO.MemoryStream
$w = New-Object System.IO.BinaryWriter $out
$w.Write([UInt16]0); $w.Write([UInt16]1); $w.Write([UInt16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $s = $sizes[$i]; $dim = if ($s -ge 256) { 0 } else { $s }
    $w.Write([byte]$dim); $w.Write([byte]$dim); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([UInt16]1); $w.Write([UInt16]32); $w.Write([UInt32]$pngs[$i].Length); $w.Write([UInt32]$offset)
    $offset += $pngs[$i].Length
}
foreach ($p in $pngs) { $w.Write($p) }
$w.Flush()
[System.IO.File]::WriteAllBytes((Join-Path $assets 'LlanoFanSync.ico'), $out.ToArray())
"wrote assets\LlanoFanSync.ico ($($sizes -join ', ') px) and assets\icon-256.png"
