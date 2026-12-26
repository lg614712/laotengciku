Add-Type -AssemblyName System.Drawing

function New-IconBitmap([int]$size, [bool]$drawGlyph) {
  $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'AntiAliasGridFit'
  $g.Clear([System.Drawing.Color]::Transparent)

  $pad = [double]$size * 0.02
  $rect = New-Object System.Drawing.RectangleF($pad, $pad, ($size - 2*$pad), ($size - 2*$pad))
  $r = [double]$size * 0.24
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddArc($rect.X, $rect.Y, 2*$r, 2*$r, 180, 90)
  $path.AddArc($rect.Right - 2*$r, $rect.Y, 2*$r, 2*$r, 270, 90)
  $path.AddArc($rect.Right - 2*$r, $rect.Bottom - 2*$r, 2*$r, 2*$r, 0, 90)
  $path.AddArc($rect.X, $rect.Bottom - 2*$r, 2*$r, 2*$r, 90, 90)
  $path.CloseFigure()

  # 日出橙渐变，呼应「现在就出发」
  $c1 = [System.Drawing.Color]::FromArgb(255, 255, 168, 92)
  $c2 = [System.Drawing.Color]::FromArgb(255, 214, 76, 27)
  $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $c1, $c2, 55.0)
  $g.FillPath($brush, $path)

  if ($size -ge 48) {
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(70, 255, 255, 255), ([double]$size * 0.012))
    $g.DrawPath($pen, $path)
    $pen.Dispose()
  }

  if ($drawGlyph) {
    # 右上角一颗旅行星点
    $dot = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(150, 255, 255, 255))
    $sr = [double]$size * 0.05
    $g.FillEllipse($dot, ($size * 0.74 - $sr), ($size * 0.20 - $sr), 2*$sr, 2*$sr)
    $dot.Dispose()

    $txt = "腾"
    $fsz = [double]$size * 0.54
    $font = New-Object System.Drawing.Font("Microsoft YaHei", $fsz, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $tb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $tRect = New-Object System.Drawing.RectangleF(0, ($size * 0.02), $size, $size)
    $g.DrawString($txt, $font, $tb, $tRect, $sf)
    $font.Dispose(); $tb.Dispose(); $sf.Dispose()
  }

  $brush.Dispose(); $path.Dispose(); $g.Dispose()
  return $bmp
}

$out = Join-Path $env:TEMP 'sg\app.ico'
$sizes = @(256, 64, 48, 32, 16)
$pngs = @()
foreach ($s in $sizes) {
  $bmp = New-IconBitmap -size $s -drawGlyph ($s -ge 32)
  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  $pngs += ,@($s, $ms.ToArray())
  $bmp.Dispose(); $ms.Dispose()
}

$fs = [System.IO.File]::Create($out)
$bw = New-Object System.IO.BinaryWriter($fs)
$bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
foreach ($p in $pngs) {
  $sz = $p[0]; $data = $p[1]
  $b = if ($sz -ge 256) { 0 } else { $sz }
  $bw.Write([Byte]$b); $bw.Write([Byte]$b)
  $bw.Write([Byte]0); $bw.Write([Byte]0)
  $bw.Write([UInt16]1); $bw.Write([UInt16]32)
  $bw.Write([UInt32]$data.Length); $bw.Write([UInt32]$offset)
  $offset += $data.Length
}
foreach ($p in $pngs) { $bw.Write($p[1]) }
$bw.Flush(); $bw.Close(); $fs.Close()
"ico written: $out (" + (Get-Item $out).Length + " bytes)"