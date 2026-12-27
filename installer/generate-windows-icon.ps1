param(
  [Parameter(Mandatory = $true)]
  [string]$OutputPath
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$directory = Split-Path -Parent $OutputPath
New-Item -ItemType Directory -Force -Path $directory | Out-Null

$bitmap = [System.Drawing.Bitmap]::new(256, 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

$bounds = [System.Drawing.Rectangle]::new(0, 0, 256, 256)
$background = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
  $bounds,
  [System.Drawing.Color]::FromArgb(23, 36, 57),
  [System.Drawing.Color]::FromArgb(7, 12, 22),
  45
)
$graphics.FillRectangle($background, $bounds)

$shield = [System.Drawing.Drawing2D.GraphicsPath]::new()
$points = [System.Drawing.PointF[]]@(
  [System.Drawing.PointF]::new(128, 24),
  [System.Drawing.PointF]::new(207, 54),
  [System.Drawing.PointF]::new(201, 139),
  [System.Drawing.PointF]::new(182, 183),
  [System.Drawing.PointF]::new(128, 226),
  [System.Drawing.PointF]::new(74, 183),
  [System.Drawing.PointF]::new(55, 139),
  [System.Drawing.PointF]::new(49, 54)
)
$shield.AddPolygon($points)

$gold = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(226, 190, 112))
$graphics.FillPath($gold, $shield)

$inner = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(11, 18, 31))
$font = [System.Drawing.Font]::new("Segoe UI", 118, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$format = [System.Drawing.StringFormat]::new()
$format.Alignment = [System.Drawing.StringAlignment]::Center
$format.LineAlignment = [System.Drawing.StringAlignment]::Center
$graphics.DrawString("L", $font, $inner, [System.Drawing.RectangleF]::new(57, 48, 142, 150), $format)

$accent = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(255, 239, 195), 5)
$graphics.DrawArc($accent, 92, 178, 72, 22, 12, 156)

$pngStream = [System.IO.MemoryStream]::new()
$bitmap.Save($pngStream, [System.Drawing.Imaging.ImageFormat]::Png)
$pngBytes = $pngStream.ToArray()

$icoStream = [System.IO.MemoryStream]::new()
$writer = [System.IO.BinaryWriter]::new($icoStream)
$writer.Write([UInt16]0)
$writer.Write([UInt16]1)
$writer.Write([UInt16]1)
$writer.Write([Byte]0)
$writer.Write([Byte]0)
$writer.Write([Byte]0)
$writer.Write([Byte]0)
$writer.Write([UInt16]1)
$writer.Write([UInt16]32)
$writer.Write([UInt32]$pngBytes.Length)
$writer.Write([UInt32]22)
$writer.Write($pngBytes)
[System.IO.File]::WriteAllBytes($OutputPath, $icoStream.ToArray())

$writer.Dispose()
$icoStream.Dispose()
$pngStream.Dispose()
$format.Dispose()
$font.Dispose()
$accent.Dispose()
$inner.Dispose()
$gold.Dispose()
$shield.Dispose()
$background.Dispose()
$graphics.Dispose()
$bitmap.Dispose()

if (!(Test-Path $OutputPath) -or (Get-Item $OutputPath).Length -lt 1000) {
  throw "Failed to create the LinoVPN Windows icon."
}
Write-Host "Created LinoVPN icon: $OutputPath"
