$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$size = 320
$pngFormat = [System.Drawing.Imaging.ImageFormat]::Png
$P = [System.Drawing.PointF]
$R = [System.Drawing.RectangleF]

function C([string]$hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }
function Pt([single]$x, [single]$y) { [System.Drawing.PointF]::new($x, $y) }
function New-Gradient([System.Drawing.RectangleF]$rect, [string]$top, [string]$bottom) {
    [System.Drawing.Drawing2D.LinearGradientBrush]::new($rect, (C $top), (C $bottom), 90.0)
}
function New-RoundPath([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $d = 2 * $r
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    $path
}
function Fill-Path([System.Drawing.Graphics]$g, [System.Drawing.Drawing2D.GraphicsPath]$path, [System.Drawing.RectangleF]$rect, [string]$top, [string]$bottom, [string]$edge, [single]$edgeWidth = 4) {
    $brush = New-Gradient $rect $top $bottom
    $pen = [System.Drawing.Pen]::new((C $edge), $edgeWidth)
    try { $g.FillPath($brush, $path); $g.DrawPath($pen, $path) } finally { $brush.Dispose(); $pen.Dispose() }
}
function Fill-Round([System.Drawing.Graphics]$g, [single]$x, [single]$y, [single]$w, [single]$h, [single]$radius, [string]$top, [string]$bottom, [string]$edge, [single]$edgeWidth = 4) {
    $path = New-RoundPath $x $y $w $h $radius
    try { Fill-Path $g $path ([System.Drawing.RectangleF]::new($x, $y, $w, $h)) $top $bottom $edge $edgeWidth } finally { $path.Dispose() }
}
function Fill-Ellipse([System.Drawing.Graphics]$g, [single]$x, [single]$y, [single]$w, [single]$h, [string]$top, [string]$bottom, [string]$edge, [single]$edgeWidth = 3) {
    $rect = [System.Drawing.RectangleF]::new($x, $y, $w, $h)
    $brush = New-Gradient $rect $top $bottom
    $pen = [System.Drawing.Pen]::new((C $edge), $edgeWidth)
    try { $g.FillEllipse($brush, $rect); $g.DrawEllipse($pen, $rect) } finally { $brush.Dispose(); $pen.Dispose() }
}
function Draw-Shadow([System.Drawing.Graphics]$g, [single]$x, [single]$y, [single]$w, [single]$h) {
    for ($i = 12; $i -ge 1; $i--) {
        $alpha = [int](2 + (12 - $i) * 1.7)
        $brush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb($alpha, 83, 47, 28))
        try { $g.FillEllipse($brush, $x - $i, $y - $i * 0.45, $w + 2 * $i, $h + $i * 0.9) } finally { $brush.Dispose() }
    }
}
function Draw-Coin([System.Drawing.Graphics]$g, [single]$x, [single]$y, [single]$w, [single]$h, [single]$depth = 8) {
    $side = [System.Drawing.SolidBrush]::new((C '#9A5A1D'))
    $sidePen = [System.Drawing.Pen]::new((C '#704018'), 3)
    try { $g.FillEllipse($side, $x, $y + $depth, $w, $h); $g.DrawEllipse($sidePen, $x, $y + $depth, $w, $h) } finally { $side.Dispose(); $sidePen.Dispose() }
    Fill-Ellipse $g $x $y $w $h '#FFE78B' '#D99125' '#784317' 3
    $ringPen = [System.Drawing.Pen]::new((C '#F6C552'), [single]2)
    $shine = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(210, 255, 246, 183), [single]3)
    try {
        $g.DrawEllipse($ringPen, $x + 6, $y + 4, $w - 12, $h - 8)
        $g.DrawArc($shine, $x + 8, $y + 5, $w - 18, $h - 12, 198, 95)
        $g.DrawEllipse([System.Drawing.Pens]::Goldenrod, $x + $w * 0.43, $y + $h * 0.34, $w * 0.15, $h * 0.28)
    } finally { $ringPen.Dispose(); $shine.Dispose() }
}
function Add-Bezier([System.Drawing.Drawing2D.GraphicsPath]$path, [System.Drawing.PointF]$a, [System.Drawing.PointF]$b, [System.Drawing.PointF]$c, [System.Drawing.PointF]$d) { $path.AddBezier($a, $b, $c, $d) }
function Fill-Polygon([System.Drawing.Graphics]$g, [System.Drawing.PointF[]]$points, [System.Drawing.RectangleF]$rect, [string]$top, [string]$bottom, [string]$edge, [single]$width = 4) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddPolygon($points)
    try { Fill-Path $g $path $rect $top $bottom $edge $width } finally { $path.Dispose() }
}
function Draw-Stack([System.Drawing.Graphics]$g) {
    Draw-Shadow $g 85 245 150 25
    for ($i = 0; $i -lt 5; $i++) { Draw-Coin $g (94 + ($i % 2) * 3) (202 - $i * 19) 132 48 9 }
}
function Draw-Purse([System.Drawing.Graphics]$g) {
    Draw-Shadow $g 80 253 160 24
    Draw-Coin $g 119 121 51 30 7
    Draw-Coin $g 151 111 53 31 7
    Draw-Coin $g 166 130 47 28 7
    $p = [System.Drawing.Drawing2D.GraphicsPath]::new()
    Add-Bezier $p (Pt 125 142) (Pt 101 151) (Pt 91 175) (Pt 88 204)
    Add-Bezier $p (Pt 88 204) (Pt 82 239) (Pt 112 257) (Pt 158 258)
    Add-Bezier $p (Pt 158 258) (Pt 202 260) (Pt 235 241) (Pt 232 207)
    Add-Bezier $p (Pt 232 207) (Pt 230 176) (Pt 215 151) (Pt 190 141)
    Add-Bezier $p (Pt 190 141) (Pt 173 151) (Pt 145 151) (Pt 125 142)
    $p.CloseFigure()
    try { Fill-Path $g $p ([System.Drawing.RectangleF]::new(85, 140, 150, 120)) '#D49551' '#8A4C27' '#63351F' 5 } finally { $p.Dispose() }
    Fill-Ellipse $g 120 132 78 28 '#63351F' '#472719' '#6B3B20' 3
    Draw-Coin $g 110 112 46 28 6
    Draw-Coin $g 132 95 48 29 6
    Draw-Coin $g 158 93 48 29 6
    Draw-Coin $g 183 110 46 28 6
    Draw-Coin $g 125 124 48 29 6
    Draw-Coin $g 151 121 48 29 6
    Draw-Coin $g 175 126 43 27 6
    $cord = [System.Drawing.Pen]::new((C '#F3C274'), 4)
    $seam = [System.Drawing.Pen]::new((C '#E0AE6E'), 2)
    try {
        $g.DrawLine($cord, 116, 145, 128, 158); $g.DrawLine($cord, 202, 145, 190, 158)
        $g.DrawBezier($seam, 113, 175, 129, 188, 131, 215, 125, 238)
        $g.DrawBezier($seam, 205, 175, 190, 190, 188, 218, 196, 239)
    } finally { $cord.Dispose(); $seam.Dispose() }
}
function Draw-Bag([System.Drawing.Graphics]$g) {
    Draw-Shadow $g 65 263 190 26
    $p = [System.Drawing.Drawing2D.GraphicsPath]::new()
    Add-Bezier $p (Pt 145 112) (Pt 128 122) (Pt 101 133) (Pt 83 159)
    Add-Bezier $p (Pt 83 159) (Pt 63 188) (Pt 75 235) (Pt 104 252)
    Add-Bezier $p (Pt 104 252) (Pt 131 270) (Pt 188 269) (Pt 218 250)
    Add-Bezier $p (Pt 218 250) (Pt 247 231) (Pt 257 185) (Pt 237 157)
    Add-Bezier $p (Pt 237 157) (Pt 219 132) (Pt 190 121) (Pt 175 110)
    Add-Bezier $p (Pt 175 110) (Pt 166 121) (Pt 154 121) (Pt 145 112)
    $p.CloseFigure()
    try { Fill-Path $g $p ([System.Drawing.RectangleF]::new(65, 108, 190, 162)) '#D19A5C' '#754128' '#56301E' 5 } finally { $p.Dispose() }
    $fold = [System.Drawing.Pen]::new((C '#E4B478'), 3)
    $stitch = [System.Drawing.Pen]::new((C '#603821'), 2)
    try {
        $g.DrawBezier($fold, 113, 143, 132, 174, 123, 212, 111, 240)
        $g.DrawBezier($fold, 208, 142, 189, 176, 199, 215, 213, 239)
        $g.DrawBezier($stitch, 119, 158, 150, 177, 174, 177, 201, 157)
    } finally { $fold.Dispose(); $stitch.Dispose() }
    Fill-Round $g 142 99 40 30 10 '#E3B66F' '#9A572C' '#64371E' 3
    Fill-Ellipse $g 149 88 35 27 '#EFC982' '#A76534' '#62371F' 3
    Draw-Coin $g 74 230 48 31 7
    Draw-Coin $g 104 242 52 31 7
    Draw-Coin $g 151 245 49 30 7
    Draw-Coin $g 194 232 52 31 7
    Draw-Coin $g 221 214 43 28 7
    Draw-Coin $g 89 210 42 27 7
    Draw-Coin $g 193 211 44 28 7
    Draw-Coin $g 131 219 46 28 7
    Draw-Coin $g 164 221 46 28 7
}
function Draw-Chest([System.Drawing.Graphics]$g) {
    Draw-Shadow $g 62 258 200 27
    $lidPoints = [System.Drawing.PointF[]]@((Pt 84 145), (Pt 99 97), (Pt 221 97), (Pt 238 145), (Pt 222 167), (Pt 98 167))
    Fill-Polygon $g $lidPoints ([System.Drawing.RectangleF]::new(83, 96, 156, 72)) '#D79A4D' '#754122' '#59301B' 5
    Fill-Polygon $g ([System.Drawing.PointF[]]@((Pt 100 143), (Pt 111 113), (Pt 209 113), (Pt 221 143), (Pt 210 166), (Pt 110 166))) ([System.Drawing.RectangleF]::new(99, 112, 123, 55)) '#60341D' '#3C2418' '#693C20' 3
    Draw-Coin $g 104 122 48 29 7
    Draw-Coin $g 139 112 50 30 7
    Draw-Coin $g 174 124 48 29 7
    Draw-Coin $g 124 137 48 29 7
    Draw-Coin $g 159 137 48 29 7
    Draw-Coin $g 190 117 43 27 7
    Draw-Coin $g 91 127 43 27 7
    Draw-Coin $g 145 129 45 28 7
    Fill-Round $g 73 156 174 89 20 '#C17C38' '#754020' '#512D1B' 5
    Fill-Round $g 73 151 174 31 12 '#F0BF64' '#A6642D' '#60371F' 4
    $wood = [System.Drawing.Pen]::new((C '#E4AA5C'), 3)
    $iron = [System.Drawing.Pen]::new((C '#634024'), 7)
    $bolt = [System.Drawing.SolidBrush]::new((C '#F3CD7B'))
    try {
        $g.DrawLine($wood, 91, 190, 229, 190); $g.DrawLine($wood, 91, 224, 229, 224)
        $g.DrawLine($iron, 112, 169, 112, 237); $g.DrawLine($iron, 208, 169, 208, 237)
        foreach ($xy in @(@(103, 200), @(217, 200))) { $g.FillEllipse($bolt, $xy[0], $xy[1], 9, 9) }
        $g.DrawLine([System.Drawing.Pens]::Goldenrod, 161, 180, 161, 231)
    } finally { $wood.Dispose(); $iron.Dispose(); $bolt.Dispose() }
    Draw-Coin $g 79 230 44 27 7
    Draw-Coin $g 105 239 48 29 7
    Draw-Coin $g 151 242 48 29 7
    Draw-Coin $g 196 234 47 29 7
}
function Draw-Vault([System.Drawing.Graphics]$g) {
    Draw-Shadow $g 48 266 225 28
    Fill-Round $g 106 71 153 174 22 '#C08B4B' '#633B25' '#4A2D1E' 6
    Fill-Round $g 157 93 86 136 12 '#50311F' '#2E2119' '#C08B4B' 7
    Fill-Round $g 166 104 68 112 8 '#3D281B' '#251D17' '#80512D' 3
    Draw-Coin $g 174 117 44 28 7
    Draw-Coin $g 188 137 42 27 7
    Draw-Coin $g 170 157 48 29 7
    Fill-Ellipse $g 48 99 125 126 '#D59A4C' '#774321' '#4A2D1E' 7
    Fill-Ellipse $g 59 110 103 104 '#F0BF64' '#995724' '#6D3D20' 5
    $ring = [System.Drawing.Pen]::new((C '#FFE29A'), 3)
    $spoke = [System.Drawing.Pen]::new((C '#71401E'), 7)
    $hub = [System.Drawing.SolidBrush]::new((C '#B8752E'))
    try {
        $g.DrawEllipse($ring, 70, 121, 81, 82)
        $g.DrawLine($spoke, 111, 124, 111, 200); $g.DrawLine($spoke, 74, 162, 147, 162)
        $g.DrawLine($spoke, 84, 134, 138, 190); $g.DrawLine($spoke, 138, 134, 84, 190)
        $g.FillEllipse($hub, 98, 149, 27, 27)
        $g.DrawEllipse([System.Drawing.Pens]::SaddleBrown, 98, 149, 27, 27)
    } finally { $ring.Dispose(); $spoke.Dispose(); $hub.Dispose() }
    Fill-Round $g 141 215 103 23 10 '#D58B31' '#87501F' '#5E371D' 3
    Draw-Coin $g 116 228 49 30 8
    Draw-Coin $g 151 235 51 31 8
    Draw-Coin $g 190 225 51 31 8
    Draw-Coin $g 133 205 48 30 8
    Draw-Coin $g 170 208 51 31 8
    Draw-Coin $g 203 201 43 28 8
    Draw-Coin $g 149 184 47 29 8
    Draw-Coin $g 185 183 49 30 8
    Draw-Coin $g 213 177 40 26 8
    Draw-Coin $g 105 223 47 29 8
    Draw-Coin $g 218 233 44 28 8
    Draw-Coin $g 162 169 44 28 8
}

$targets = 1..6 | ForEach-Object { Join-Path $PSScriptRoot "coin-s$_.png" }
$alreadyThere = @($targets | Where-Object { Test-Path -LiteralPath $_ })
if ($alreadyThere.Count -gt 0) { throw "Refusing to overwrite existing currency art: $($alreadyThere -join ', ')" }
$sourceCoin = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\coin.png'))
if (-not (Test-Path -LiteralPath $sourceCoin)) { throw "Existing Size-1 Coin icon not found: $sourceCoin" }
$existing = [System.Drawing.Image]::FromFile($sourceCoin)
try {
    if ($existing.Width -ne $size -or $existing.Height -ne $size) { throw 'Existing Coin icon is not 320 x 320.' }
    $sourceBitmap = [System.Drawing.Bitmap]::new($existing)
    try { if ($sourceBitmap.GetPixel(0, 0).A -ne 0) { throw 'Existing Coin icon is not transparent at its corner.' } } finally { $sourceBitmap.Dispose() }
} finally { $existing.Dispose() }
[System.IO.File]::Copy($sourceCoin, $targets[0])

for ($variant = 2; $variant -le 6; $variant++) {
    $bitmap = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.Clear([System.Drawing.Color]::Transparent)
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        switch ($variant) {
            2 { Draw-Stack $graphics }
            3 { Draw-Purse $graphics }
            4 { Draw-Bag $graphics }
            5 { Draw-Chest $graphics }
            6 { Draw-Vault $graphics }
        }
        $bitmap.Save($targets[$variant - 1], $pngFormat)
    } finally { $graphics.Dispose(); $bitmap.Dispose() }
}

