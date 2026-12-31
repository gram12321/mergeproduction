[CmdletBinding()]
param(
    [switch]$Overwrite
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$outputDirectory = $PSScriptRoot
$sourceDiamond = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\diamond.png'))
if (-not (Test-Path -LiteralPath $sourceDiamond -PathType Leaf)) {
    throw "The reusable Size-1 Diamond sprite was not found: $sourceDiamond"
}

$outputPaths = 1..6 | ForEach-Object {
    Join-Path $outputDirectory ("diamond-s{0}.png" -f $_)
}
$existingOutputs = @($outputPaths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf })
if ($existingOutputs.Count -gt 0 -and -not $Overwrite) {
    throw "Output already exists. Use -Overwrite only when intentionally regenerating: $($existingOutputs -join ', ')"
}

function Get-Color {
    param(
        [Parameter(Mandatory)][string]$Hex,
        [int]$Alpha = 255
    )

    $value = [Convert]::ToInt32($Hex.TrimStart('#'), 16)
    return [System.Drawing.Color]::FromArgb(
        $Alpha,
        (($value -shr 16) -band 255),
        (($value -shr 8) -band 255),
        ($value -band 255)
    )
}

function Get-PointArray {
    param(
        [Parameter(Mandatory)][string]$Coordinates,
        [float]$CenterX = 0,
        [float]$CenterY = 0,
        [float]$Scale = 1,
        [switch]$Local
    )

    $points = [System.Collections.Generic.List[System.Drawing.PointF]]::new()
    foreach ($pair in $Coordinates.Split(';')) {
        $xy = $pair.Split(',')
        $x = [single]$xy[0]
        $y = [single]$xy[1]
        if ($Local) {
            $x = $CenterX + (($x - 160) * $Scale)
            $y = $CenterY + (($y - 160) * $Scale)
        }
        $points.Add([System.Drawing.PointF]::new($x, $y))
    }

    return ,([System.Drawing.PointF[]]$points.ToArray())
}

function Draw-Shape {
    param(
        [Parameter(Mandatory)][System.Drawing.Graphics]$Graphics,
        [Parameter(Mandatory)][string]$Coordinates,
        [Parameter(Mandatory)][System.Drawing.Color]$Fill,
        [Parameter(Mandatory)][System.Drawing.Color]$Edge,
        [float]$Width = 2,
        [float]$CenterX = 0,
        [float]$CenterY = 0,
        [float]$Scale = 1,
        [switch]$Local
    )

    $points = Get-PointArray -Coordinates $Coordinates -CenterX $CenterX -CenterY $CenterY -Scale $Scale -Local:$Local
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddPolygon($points)
    $brush = [System.Drawing.SolidBrush]::new($Fill)
    $pen = [System.Drawing.Pen]::new($Edge, [single]$Width)
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    try {
        $Graphics.FillPath($brush, $path)
        $Graphics.DrawPath($pen, $path)
    }
    finally {
        $pen.Dispose()
        $brush.Dispose()
        $path.Dispose()
    }
}

function Draw-Outline {
    param(
        [Parameter(Mandatory)][System.Drawing.Graphics]$Graphics,
        [Parameter(Mandatory)][string]$Coordinates,
        [Parameter(Mandatory)][System.Drawing.Color]$Edge,
        [float]$Width = 2,
        [float]$CenterX = 0,
        [float]$CenterY = 0,
        [float]$Scale = 1,
        [switch]$Local
    )

    $points = Get-PointArray -Coordinates $Coordinates -CenterX $CenterX -CenterY $CenterY -Scale $Scale -Local:$Local
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddPolygon($points)
    $pen = [System.Drawing.Pen]::new($Edge, [single]$Width)
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    try {
        $Graphics.DrawPath($pen, $path)
    }
    finally {
        $pen.Dispose()
        $path.Dispose()
    }
}

function Draw-Line {
    param(
        [System.Drawing.Graphics]$Graphics,
        [float]$X1,
        [float]$Y1,
        [float]$X2,
        [float]$Y2,
        [System.Drawing.Color]$Color,
        [float]$Width = 2
    )

    $pen = [System.Drawing.Pen]::new($Color, [single]$Width)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    try {
        $Graphics.DrawLine($pen, [single]$X1, [single]$Y1, [single]$X2, [single]$Y2)
    }
    finally {
        $pen.Dispose()
    }
}

function Draw-Ellipse {
    param(
        [System.Drawing.Graphics]$Graphics,
        [float]$X,
        [float]$Y,
        [float]$Width,
        [float]$Height,
        [System.Drawing.Color]$Fill,
        [System.Drawing.Color]$Edge,
        [float]$EdgeWidth = 1
    )

    $brush = [System.Drawing.SolidBrush]::new($Fill)
    $pen = [System.Drawing.Pen]::new($Edge, [single]$EdgeWidth)
    try {
        $Graphics.FillEllipse($brush, [single]$X, [single]$Y, [single]$Width, [single]$Height)
        $Graphics.DrawEllipse($pen, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    }
    finally {
        $pen.Dispose()
        $brush.Dispose()
    }
}

function Draw-Rectangle {
    param(
        [System.Drawing.Graphics]$Graphics,
        [float]$X,
        [float]$Y,
        [float]$Width,
        [float]$Height,
        [System.Drawing.Color]$Fill,
        [System.Drawing.Color]$Edge,
        [float]$EdgeWidth = 1
    )

    $brush = [System.Drawing.SolidBrush]::new($Fill)
    $pen = [System.Drawing.Pen]::new($Edge, [single]$EdgeWidth)
    try {
        $Graphics.FillRectangle($brush, [single]$X, [single]$Y, [single]$Width, [single]$Height)
        $Graphics.DrawRectangle($pen, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    }
    finally {
        $pen.Dispose()
        $brush.Dispose()
    }
}

function Draw-RoundedRectangle {
    param(
        [System.Drawing.Graphics]$Graphics,
        [float]$X,
        [float]$Y,
        [float]$Width,
        [float]$Height,
        [float]$Radius,
        [System.Drawing.Color]$Fill,
        [System.Drawing.Color]$Edge,
        [float]$EdgeWidth = 2
    )

    $diameter = [single]($Radius * 2)
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc(($X + $Width - $diameter), $Y, $diameter, $diameter, 270, 90)
    $path.AddArc(($X + $Width - $diameter), ($Y + $Height - $diameter), $diameter, $diameter, 0, 90)
    $path.AddArc($X, ($Y + $Height - $diameter), $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    $brush = [System.Drawing.SolidBrush]::new($Fill)
    $pen = [System.Drawing.Pen]::new($Edge, [single]$EdgeWidth)
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    try {
        $Graphics.FillPath($brush, $path)
        $Graphics.DrawPath($pen, $path)
    }
    finally {
        $pen.Dispose()
        $brush.Dispose()
        $path.Dispose()
    }
}

function Draw-SoftShadow {
    param(
        [System.Drawing.Graphics]$Graphics,
        [float]$X,
        [float]$Y,
        [float]$Width,
        [float]$Height
    )

    $rectangle = [System.Drawing.RectangleF]::new($X, $Y, $Width, $Height)
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddEllipse($rectangle)
    $brush = [System.Drawing.Drawing2D.PathGradientBrush]::new($path)
    $brush.CenterColor = Get-Color '#52321F' 82
    $brush.SurroundColors = [System.Drawing.Color[]]@((Get-Color '#52321F' 0))
    try {
        $Graphics.FillPath($brush, $path)
    }
    finally {
        $brush.Dispose()
        $path.Dispose()
    }
}

function Draw-Gem {
    param(
        [System.Drawing.Graphics]$Graphics,
        [float]$CenterX,
        [float]$CenterY,
        [float]$Scale
    )

    $outline = '160,34;219,58;267,105;247,155;160,276;73,155;53,105;101,58'
    Draw-Shape -Graphics $Graphics -Coordinates $outline -CenterX $CenterX -CenterY $CenterY -Scale $Scale -Local `
        -Fill (Get-Color '#4AAEB6') -Edge (Get-Color '#70442D') -Width ([Math]::Max(1.7, 4.2 * $Scale))

    $facetEdge = Get-Color '#9B6842' 190
    $facetWidth = [Math]::Max(0.7, 1.35 * $Scale)
    $facets = @(
        @{ Points = '101,58;160,34;160,83;95,83'; Color = '#91D6D0' },
        @{ Points = '160,34;219,58;225,83;160,83'; Color = '#70C5C6' },
        @{ Points = '95,83;225,83;239,119;195,138;125,138;81,119'; Color = '#65C2C5' },
        @{ Points = '53,105;95,83;81,119;125,138;73,132'; Color = '#4AA6B1' },
        @{ Points = '219,58;267,105;247,133;239,119;225,83'; Color = '#318F9F' },
        @{ Points = '73,132;125,138;160,276;84,155'; Color = '#48A7B0' },
        @{ Points = '125,138;160,165;160,276'; Color = '#31919F' },
        @{ Points = '160,165;195,138;236,155;160,276'; Color = '#23798D' },
        @{ Points = '195,138;247,133;236,155;'; Color = '#398F9C' }
    )
    foreach ($facet in $facets) {
        $coordinates = $facet.Points.TrimEnd(';')
        Draw-Shape -Graphics $Graphics -Coordinates $coordinates -CenterX $CenterX -CenterY $CenterY -Scale $Scale -Local `
            -Fill (Get-Color $facet.Color) -Edge $facetEdge -Width $facetWidth
    }

    Draw-Shape -Graphics $Graphics -Coordinates '93,69;112,59;132,51;117,80;94,105' -CenterX $CenterX -CenterY $CenterY -Scale $Scale -Local `
        -Fill (Get-Color '#FFE7A8' 230) -Edge (Get-Color '#FFF1C8' 180) -Width ([Math]::Max(0.45, 0.85 * $Scale))
    Draw-Line -Graphics $Graphics -X1 ($CenterX + (-48 * $Scale)) -Y1 ($CenterY + (-61 * $Scale)) `
        -X2 ($CenterX + (-31 * $Scale)) -Y2 ($CenterY + (-77 * $Scale)) -Color (Get-Color '#FFF0C4' 225) -Width ([Math]::Max(0.65, 2.4 * $Scale))
    Draw-Line -Graphics $Graphics -X1 ($CenterX + (-61 * $Scale)) -Y1 ($CenterY + (-40 * $Scale)) `
        -X2 ($CenterX + (-51 * $Scale)) -Y2 ($CenterY + (-49 * $Scale)) -Color (Get-Color '#E9A64E' 220) -Width ([Math]::Max(0.5, 1.5 * $Scale))
    Draw-Outline -Graphics $Graphics -Coordinates $outline -CenterX $CenterX -CenterY $CenterY -Scale $Scale -Local `
        -Edge (Get-Color '#70442D') -Width ([Math]::Max(1.7, 4.2 * $Scale))
}

function Draw-DiamondPair {
    param([System.Drawing.Graphics]$Graphics)

    Draw-SoftShadow $Graphics 62 230 104 25
    Draw-SoftShadow $Graphics 164 230 104 25
    Draw-Gem $Graphics 111 144 0.68
    Draw-Gem $Graphics 209 144 0.68
}

function Draw-DiamondCluster {
    param([System.Drawing.Graphics]$Graphics)

    $stones = @(
        @{ X = 107; Y = 119; S = 0.38 },
        @{ X = 213; Y = 119; S = 0.38 },
        @{ X = 111; Y = 190; S = 0.40 },
        @{ X = 209; Y = 190; S = 0.40 },
        @{ X = 160; Y = 151; S = 0.61 }
    )
    foreach ($stone in $stones) {
        Draw-SoftShadow $Graphics ($stone.X - 30) ($stone.Y + (116 * $stone.S)) (60 * $stone.S) (18 * $stone.S)
    }
    foreach ($stone in $stones) {
        Draw-Gem $Graphics $stone.X $stone.Y $stone.S
    }
}

function Draw-DiamondCrate {
    param([System.Drawing.Graphics]$Graphics)

    Draw-SoftShadow $Graphics 48 247 224 34
    Draw-Shape $Graphics '57,145;263,145;241,182;79,182' (Get-Color '#9A6038') (Get-Color '#623B28') 5
    Draw-Shape $Graphics '77,153;243,153;230,194;90,194' (Get-Color '#4B382A') (Get-Color '#70472D') 2

    $stones = @(
        @{ X = 112; Y = 160; S = 0.36 },
        @{ X = 160; Y = 145; S = 0.43 },
        @{ X = 207; Y = 160; S = 0.36 }
    )
    foreach ($stone in $stones) {
        Draw-SoftShadow $Graphics ($stone.X - 23) ($stone.Y + (116 * $stone.S)) (46 * $stone.S) (15 * $stone.S)
    }
    foreach ($stone in $stones) {
        Draw-Gem $Graphics $stone.X $stone.Y $stone.S
    }

    Draw-Shape $Graphics '49,174;271,174;254,260;66,260' (Get-Color '#A96A3D') (Get-Color '#603A27') 5
    Draw-Shape $Graphics '50,174;270,174;265,190;55,190' (Get-Color '#C0834C') (Get-Color '#70452D') 2
    Draw-Line $Graphics 70 210 250 210 (Get-Color '#74452B') 3
    Draw-Line $Graphics 67 235 253 235 (Get-Color '#74452B') 3
    Draw-Line $Graphics 125 193 111 255 (Get-Color '#875333') 3
    Draw-Line $Graphics 196 193 209 255 (Get-Color '#875333') 3
    Draw-Shape $Graphics '55,174;75,174;70,260;62,260' (Get-Color '#C18A54') (Get-Color '#71452C') 2
    Draw-Shape $Graphics '245,174;265,174;258,260;250,260' (Get-Color '#C18A54') (Get-Color '#71452C') 2
    Draw-Line $Graphics 58 193 263 193 (Get-Color '#E0A968') 3
    Draw-Line $Graphics 66 255 254 255 (Get-Color '#70432A') 3
    Draw-Ellipse $Graphics 88 199 8 8 (Get-Color '#F2C275') (Get-Color '#70432A') 1.5
    Draw-Ellipse $Graphics 232 199 8 8 (Get-Color '#F2C275') (Get-Color '#70432A') 1.5
}

function Draw-DiamondChest {
    param([System.Drawing.Graphics]$Graphics)

    Draw-SoftShadow $Graphics 48 248 224 34
    Draw-Shape $Graphics '51,153;52,117;65,91;90,72;124,63;196,63;230,72;255,91;268,117;269,153;242,176;78,176' `
        (Get-Color '#8D542F') (Get-Color '#573626') 5
    Draw-Shape $Graphics '67,145;67,119;83,96;108,82;160,76;212,82;237,96;253,119;253,145;232,161;88,161' `
        (Get-Color '#4F382A') (Get-Color '#A26D3E') 2
    Draw-Shape $Graphics '72,106;92,84;124,73;196,73;228,84;248,106;233,121;87,121' `
        (Get-Color '#B87A43') (Get-Color '#71452B') 3
    Draw-Line $Graphics 84 100 236 100 (Get-Color '#E4AD65') 4

    $stones = @(
        @{ X = 115; Y = 151; S = 0.36 },
        @{ X = 160; Y = 139; S = 0.43 },
        @{ X = 205; Y = 151; S = 0.36 }
    )
    foreach ($stone in $stones) {
        Draw-SoftShadow $Graphics ($stone.X - 23) ($stone.Y + (116 * $stone.S)) (46 * $stone.S) (14 * $stone.S)
    }
    foreach ($stone in $stones) {
        Draw-Gem $Graphics $stone.X $stone.Y $stone.S
    }

    Draw-Shape $Graphics '48,153;272,153;262,256;58,256' (Get-Color '#A3663B') (Get-Color '#583726') 5
    Draw-Shape $Graphics '49,153;271,153;269,174;51,174' (Get-Color '#C48A4F') (Get-Color '#71452B') 3
    Draw-Shape $Graphics '59,178;261,178;257,240;63,240' (Get-Color '#955A34') (Get-Color '#70432B') 2
    Draw-Line $Graphics 59 190 261 190 (Get-Color '#D69A56') 6
    Draw-Line $Graphics 60 237 260 237 (Get-Color '#5D3927') 7
    Draw-Rectangle $Graphics 80 165 17 81 (Get-Color '#D59A55') (Get-Color '#70442A') 2
    Draw-Rectangle $Graphics 223 165 17 81 (Get-Color '#D59A55') (Get-Color '#70442A') 2
    Draw-RoundedRectangle $Graphics 145 178 30 54 7 (Get-Color '#D7A14F') (Get-Color '#68412A') 3
    Draw-Shape $Graphics '160,189;168,199;160,210;152,199' (Get-Color '#70452D') (Get-Color '#F0C46E') 2
    Draw-Ellipse $Graphics 74 168 8 8 (Get-Color '#F4CB7A') (Get-Color '#71452B') 1.5
    Draw-Ellipse $Graphics 238 168 8 8 (Get-Color '#F4CB7A') (Get-Color '#71452B') 1.5
}

function Draw-DiamondVault {
    param([System.Drawing.Graphics]$Graphics)

    Draw-SoftShadow $Graphics 34 250 252 36
    Draw-RoundedRectangle $Graphics 77 48 210 211 17 (Get-Color '#65412D') (Get-Color '#412D24') 6
    Draw-RoundedRectangle $Graphics 89 61 184 184 13 (Get-Color '#98633A') (Get-Color '#D39A55') 4
    Draw-RoundedRectangle $Graphics 153 94 105 137 9 (Get-Color '#3D3027') (Get-Color '#4C3325') 3
    Draw-RoundedRectangle $Graphics 161 103 89 118 7 (Get-Color '#281F1B') (Get-Color '#A36C3D') 2

    $stones = @(
        @{ X = 189; Y = 139; S = 0.31 },
        @{ X = 223; Y = 147; S = 0.28 },
        @{ X = 204; Y = 190; S = 0.31 }
    )
    foreach ($stone in $stones) {
        Draw-SoftShadow $Graphics ($stone.X - 18) ($stone.Y + (116 * $stone.S)) (36 * $stone.S) (13 * $stone.S)
    }
    foreach ($stone in $stones) {
        Draw-Gem $Graphics $stone.X $stone.Y $stone.S
    }

    Draw-Shape $Graphics '43,88;107,69;139,91;137,222;65,249;43,225' (Get-Color '#845333') (Get-Color '#3D2B22') 6
    Draw-Shape $Graphics '53,99;105,84;123,98;121,211;68,232;53,217' (Get-Color '#A56E40') (Get-Color '#D49A52') 2
    Draw-Line $Graphics 60 108 112 93 (Get-Color '#E5B46C') 3
    Draw-Line $Graphics 67 222 117 204 (Get-Color '#70472E') 3
    Draw-Ellipse $Graphics 70 151 47 47 (Get-Color '#7D4D31') (Get-Color '#E1AA5F') 4
    Draw-Ellipse $Graphics 79 160 29 29 (Get-Color '#B67C42') (Get-Color '#68412B') 3
    Draw-Line $Graphics 93 164 93 185 (Get-Color '#F0C270') 4
    Draw-Line $Graphics 83 174 104 174 (Get-Color '#F0C270') 4
    Draw-Ellipse $Graphics 127 92 12 12 (Get-Color '#D7A15C') (Get-Color '#573825') 2
    Draw-Ellipse $Graphics 127 210 12 12 (Get-Color '#D7A15C') (Get-Color '#573825') 2

    Draw-Rectangle $Graphics 91 62 14 12 (Get-Color '#E7B86C') (Get-Color '#583A28') 2
    Draw-Rectangle $Graphics 252 62 14 12 (Get-Color '#E7B86C') (Get-Color '#583A28') 2
    Draw-Rectangle $Graphics 91 231 14 12 (Get-Color '#E7B86C') (Get-Color '#583A28') 2
    Draw-Rectangle $Graphics 252 231 14 12 (Get-Color '#E7B86C') (Get-Color '#583A28') 2
}

function New-Canvas {
    $bitmap = [System.Drawing.Bitmap]::new(320, 320, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $bitmap.SetResolution(96, 96)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.Clear([System.Drawing.Color]::Transparent)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    return @{ Bitmap = $bitmap; Graphics = $graphics }
}

Copy-Item -LiteralPath $sourceDiamond -Destination (Join-Path $outputDirectory 'diamond-s1.png') -Force:$Overwrite

foreach ($size in 2..6) {
    $canvas = New-Canvas
    try {
        switch ($size) {
            2 { Draw-DiamondPair $canvas.Graphics }
            3 { Draw-DiamondCluster $canvas.Graphics }
            4 { Draw-DiamondCrate $canvas.Graphics }
            5 { Draw-DiamondChest $canvas.Graphics }
            6 { Draw-DiamondVault $canvas.Graphics }
        }

        $destination = Join-Path $outputDirectory ("diamond-s{0}.png" -f $size)
        $canvas.Bitmap.Save($destination, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $canvas.Graphics.Dispose()
        $canvas.Bitmap.Dispose()
    }
}

Write-Output "Rendered $($outputPaths.Count) PNGs in $outputDirectory"
