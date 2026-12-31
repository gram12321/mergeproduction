param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$script:CanvasGraphics = $null

function Get-Color {
    param(
        [Parameter(Mandatory = $true)][string]$Hex,
        [int]$Alpha = 255
    )
    $base = [System.Drawing.ColorTranslator]::FromHtml($Hex)
    return [System.Drawing.Color]::FromArgb($Alpha, $base.R, $base.G, $base.B)
}

function Draw-Line {
    param(
        [single]$X1,
        [single]$Y1,
        [single]$X2,
        [single]$Y2,
        [string]$Color = '#E7A65F',
        [single]$Width = 3,
        [int]$Alpha = 255
    )
    $pen = [System.Drawing.Pen]::new((Get-Color $Color $Alpha), $Width)
    try {
        $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
        $script:CanvasGraphics.DrawLine($pen, $X1, $Y1, $X2, $Y2)
    }
    finally {
        $pen.Dispose()
    }
}

function Fill-Path {
    param(
        [System.Drawing.Drawing2D.GraphicsPath]$Path,
        [string]$Light,
        [string]$Shade,
        [single]$Angle = 130
    )
    $bounds = $Path.GetBounds()
    if ($bounds.Width -lt 1 -or $bounds.Height -lt 1) {
        return
    }
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        $bounds,
        (Get-Color $Light),
        (Get-Color $Shade),
        $Angle
    )
    try {
        $script:CanvasGraphics.FillPath($brush, $Path)
    }
    finally {
        $brush.Dispose()
    }
}

function Draw-Poly {
    param(
        [Parameter(Mandatory = $true)][object[]]$Points,
        [string]$Light = '#B9C1C7',
        [string]$Shade = '#4C555D',
        [string]$Outline = '#443126',
        [single]$OutlineWidth = 3,
        [switch]$Rim,
        [string]$RimColor = '#FFD18F',
        [single]$RimWidth = 2.5
    )
    $pointArray = [System.Drawing.PointF[]]::new($Points.Count)
    for ($i = 0; $i -lt $Points.Count; $i++) {
        $pointArray[$i] = [System.Drawing.PointF]::new(
            [single]$Points[$i][0],
            [single]$Points[$i][1]
        )
    }
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    try {
        $path.AddPolygon($pointArray)
        Fill-Path $path $Light $Shade
        if ($OutlineWidth -gt 0) {
            $pen = [System.Drawing.Pen]::new((Get-Color $Outline), $OutlineWidth)
            try {
                $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
                $script:CanvasGraphics.DrawPath($pen, $path)
            }
            finally {
                $pen.Dispose()
            }
        }
        if ($Rim) {
            Draw-Line $pointArray[0].X $pointArray[0].Y $pointArray[1].X $pointArray[1].Y $RimColor $RimWidth 235
        }
    }
    finally {
        $path.Dispose()
    }
}

function New-RoundedPath {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [single]$Radius
    )
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $diameter = [single]([Math]::Min($Radius * 2, [Math]::Min($Width, $Height)))
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc(($X + $Width - $diameter), $Y, $diameter, $diameter, 270, 90)
    $path.AddArc(($X + $Width - $diameter), ($Y + $Height - $diameter), $diameter, $diameter, 0, 90)
    $path.AddArc($X, ($Y + $Height - $diameter), $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function Draw-RoundedRect {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [single]$Radius = 12,
        [string]$Light = '#B9C1C7',
        [string]$Shade = '#4C555D',
        [string]$Outline = '#443126',
        [single]$OutlineWidth = 3
    )
    $path = New-RoundedPath $X $Y $Width $Height $Radius
    try {
        Fill-Path $path $Light $Shade
        if ($OutlineWidth -gt 0) {
            $pen = [System.Drawing.Pen]::new((Get-Color $Outline), $OutlineWidth)
            try {
                $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
                $script:CanvasGraphics.DrawPath($pen, $path)
            }
            finally {
                $pen.Dispose()
            }
        }
        Draw-Line ($X + $Radius) ($Y + 1) ($X + $Width - $Radius) ($Y + 1) '#FFE1B0' 2 210
    }
    finally {
        $path.Dispose()
    }
}

function Draw-Ellipse {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [string]$Light = '#B9C1C7',
        [string]$Shade = '#4C555D',
        [string]$Outline = '#443126',
        [single]$OutlineWidth = 3
    )
    $rect = [System.Drawing.RectangleF]::new($X, $Y, $Width, $Height)
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        $rect,
        (Get-Color $Light),
        (Get-Color $Shade),
        [single]130
    )
    try {
        $script:CanvasGraphics.FillEllipse($brush, $rect)
    }
    finally {
        $brush.Dispose()
    }
    if ($OutlineWidth -gt 0) {
        $pen = [System.Drawing.Pen]::new((Get-Color $Outline), $OutlineWidth)
        try {
            $script:CanvasGraphics.DrawEllipse($pen, $rect)
        }
        finally {
            $pen.Dispose()
        }
    }
}

function Draw-SoftShadow {
    param(
        [single]$CenterX = 160,
        [single]$CenterY = 270,
        [single]$Width = 225,
        [single]$Height = 38
    )
    for ($i = 8; $i -ge 0; $i--) {
        $scale = [single](0.76 + (0.045 * $i))
        $alpha = [int](3 + ((8 - $i) * 1.65))
        $w = $Width * $scale
        $h = $Height * $scale
        $rect = [System.Drawing.RectangleF]::new(
            ($CenterX - ($w / 2) + 2),
            ($CenterY - ($h / 2) + 4),
            $w,
            $h
        )
        $brush = [System.Drawing.SolidBrush]::new((Get-Color '#57351F' $alpha))
        try {
            $script:CanvasGraphics.FillEllipse($brush, $rect)
        }
        finally {
            $brush.Dispose()
        }
    }
}

function Draw-Rock {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [int]$Variant = 0
    )
    $p = @(
        @(($X + (0.06 * $Width)), ($Y + (0.58 * $Height))),
        @(($X + (0.19 * $Width)), ($Y + (0.20 * $Height))),
        @(($X + (0.43 * $Width)), ($Y + (0.04 * $Height))),
        @(($X + (0.72 * $Width)), ($Y + (0.12 * $Height))),
        @(($X + (0.96 * $Width)), ($Y + (0.43 * $Height))),
        @(($X + (0.85 * $Width)), ($Y + (0.79 * $Height))),
        @(($X + (0.54 * $Width)), ($Y + (0.98 * $Height))),
        @(($X + (0.20 * $Width)), ($Y + (0.88 * $Height)))
    )
    Draw-Poly $p '#7F8588' '#262B30' '#39271E' 3 -Rim -RimWidth 2
    $facet = @(
        @(($X + (0.19 * $Width)), ($Y + (0.22 * $Height))),
        @(($X + (0.43 * $Width)), ($Y + (0.06 * $Height))),
        @(($X + (0.59 * $Width)), ($Y + (0.30 * $Height))),
        @(($X + (0.39 * $Width)), ($Y + (0.52 * $Height))),
        @(($X + (0.09 * $Width)), ($Y + (0.58 * $Height)))
    )
    Draw-Poly $facet '#A9ADB0' '#60666B' '#55504A' 1.5
    $darkFacet = @(
        @(($X + (0.59 * $Width)), ($Y + (0.30 * $Height))),
        @(($X + (0.73 * $Width)), ($Y + (0.13 * $Height))),
        @(($X + (0.95 * $Width)), ($Y + (0.43 * $Height))),
        @(($X + (0.83 * $Width)), ($Y + (0.76 * $Height))),
        @(($X + (0.59 * $Width)), ($Y + (0.69 * $Height)))
    )
    Draw-Poly $darkFacet '#555B60' '#252A2E' '#37302B' 1.2
    $veinY = $Y + (0.55 * $Height)
    Draw-Line ($X + 0.18 * $Width) ($veinY + 0.10 * $Height) ($X + 0.43 * $Width) ($veinY - 0.10 * $Height) '#9CA3A7' 7 230
    Draw-Line ($X + 0.43 * $Width) ($veinY - 0.10 * $Height) ($X + 0.68 * $Width) ($veinY - 0.18 * $Height) '#DEE1E1' 9 250
    Draw-Line ($X + 0.68 * $Width) ($veinY - 0.18 * $Height) ($X + 0.83 * $Width) ($veinY - 0.02 * $Height) '#B8BEC0' 6 245
    Draw-Line ($X + 0.28 * $Width) ($Y + 0.74 * $Height) ($X + 0.45 * $Width) ($Y + 0.61 * $Height) '#DB7D3F' 3 220
    if ($Variant -eq 1) {
        Draw-Line ($X + 0.47 * $Width) ($Y + 0.42 * $Height) ($X + 0.56 * $Width) ($Y + 0.32 * $Height) '#F7E5CB' 2 225
    }
}

function Draw-MetalBar {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [string]$Kind = 'ingot'
    )
    if ($Kind -eq 'steel') {
        $light = '#D8E0E2'
        $shade = '#55616A'
        $outline = '#38332D'
    }
    else {
        $light = '#F0E7D7'
        $shade = '#68727C'
        $outline = '#453329'
    }
    $shape = @(
        @(($X + (0.08 * $Width)), ($Y + (0.25 * $Height))),
        @(($X + (0.27 * $Width)), ($Y + (0.04 * $Height))),
        @(($X + (0.94 * $Width)), ($Y + (0.12 * $Height))),
        @(($X + $Width), ($Y + (0.35 * $Height))),
        @(($X + (0.87 * $Width)), ($Y + (0.88 * $Height))),
        @(($X + (0.18 * $Width)), ($Y + $Height)),
        @($X, ($Y + (0.75 * $Height)))
    )
    Draw-Poly $shape $light $shade $outline 3 -Rim -RimWidth 3
    $face = @(
        @(($X + (0.18 * $Width)), ($Y + (0.34 * $Height))),
        @(($X + (0.91 * $Width)), ($Y + (0.22 * $Height))),
        @(($X + (0.84 * $Width)), ($Y + (0.79 * $Height))),
        @(($X + (0.20 * $Width)), ($Y + (0.89 * $Height)))
    )
    Draw-Poly $face '#CFD6D8' '#737E87' $outline 1.4
    Draw-Line ($X + 0.24 * $Width) ($Y + 0.34 * $Height) ($X + 0.73 * $Width) ($Y + 0.28 * $Height) '#FFF4D9' 3 230
    Draw-Line ($X + 0.24 * $Width) ($Y + 0.70 * $Height) ($X + 0.66 * $Width) ($Y + 0.64 * $Height) '#F8E7C7' 2 125
}

function Draw-SteelBeam {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [int]$Flutes = 2
    )
    $shape = @(
        @(($X + (0.02 * $Width)), ($Y + (0.22 * $Height))),
        @(($X + (0.13 * $Width)), ($Y + (0.06 * $Height))),
        @(($X + (0.88 * $Width)), ($Y + (0.06 * $Height))),
        @(($X + $Width), ($Y + (0.24 * $Height))),
        @(($X + (0.94 * $Width)), ($Y + (0.83 * $Height))),
        @(($X + (0.83 * $Width)), ($Y + (0.98 * $Height))),
        @(($X + (0.07 * $Width)), ($Y + (0.92 * $Height))),
        @($X, ($Y + (0.72 * $Height)))
    )
    Draw-Poly $shape '#CBD4D7' '#46535C' '#38312B' 3 -Rim -RimWidth 3
    Draw-Poly @(
        @(($X + (0.16 * $Width)), ($Y + (0.23 * $Height))),
        @(($X + (0.85 * $Width)), ($Y + (0.23 * $Height))),
        @(($X + (0.83 * $Width)), ($Y + (0.70 * $Height))),
        @(($X + (0.16 * $Width)), ($Y + (0.69 * $Height)))
    ) '#AEBBC0' '#5E6A71' '#4A4A46' 1.5
    for ($i = 0; $i -lt $Flutes; $i++) {
        $px = $X + ((0.29 + (0.23 * $i)) * $Width)
        Draw-Line $px ($Y + 0.28 * $Height) ($px - (0.02 * $Width)) ($Y + 0.66 * $Height) '#E9DABF' 2 150
    }
}

function Draw-Wheel {
    param(
        [single]$X,
        [single]$Y,
        [single]$Size
    )
    Draw-Ellipse $X $Y $Size $Size '#77716A' '#24282C' '#35261E' 4
    Draw-Ellipse ($X + 0.19 * $Size) ($Y + 0.19 * $Size) (0.62 * $Size) (0.62 * $Size) '#AEB5B7' '#4A555B' '#B87B45' 3
    Draw-Ellipse ($X + 0.39 * $Size) ($Y + 0.39 * $Size) (0.22 * $Size) (0.22 * $Size) '#EAC58D' '#795235' '#443127' 2
    Draw-Line ($X + 0.25 * $Size) ($Y + 0.25 * $Size) ($X + 0.39 * $Size) ($Y + 0.18 * $Size) '#FFE0A6' 2 220
}

function Draw-Gear {
    param(
        [single]$CenterX,
        [single]$CenterY,
        [single]$Radius,
        [single]$HoleRadius = 0.24
    )
    $points = [System.Collections.Generic.List[object]]::new()
    $teeth = 12
    for ($i = 0; $i -lt ($teeth * 4); $i++) {
        $angle = ((2 * [Math]::PI * $i) / ($teeth * 4)) - ([Math]::PI / 2)
        $step = $i % 4
        if ($step -eq 1 -or $step -eq 2) {
            $r = $Radius
        }
        else {
            $r = $Radius * 0.82
        }
        $points.Add(@(
            ($CenterX + ([Math]::Cos($angle) * $r)),
            ($CenterY + ([Math]::Sin($angle) * $r))
        ))
    }
    Draw-Poly $points.ToArray() '#E3D0A9' '#59636A' '#3C3028' 4 -Rim -RimWidth 3
    Draw-Ellipse ($CenterX - ($Radius * 0.56)) ($CenterY - ($Radius * 0.56)) ($Radius * 1.12) ($Radius * 1.12) '#B9C3C4' '#455159' '#D18B4E' 3
    Draw-Ellipse ($CenterX - ($Radius * $HoleRadius)) ($CenterY - ($Radius * $HoleRadius)) ($Radius * 2 * $HoleRadius) ($Radius * 2 * $HoleRadius) '#45413B' '#25292C' '#342921' 3
    Draw-Ellipse ($CenterX - ($Radius * 0.12)) ($CenterY - ($Radius * 0.12)) ($Radius * 0.24) ($Radius * 0.24) '#E8C994' '#84613E' '#403127' 1.5
}

function Draw-Crate {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [single]$Depth = 42,
        [switch]$Metal,
        [switch]$Open
    )
    $a = @($X, ($Y + (0.35 * $Depth)))
    $b = @(($X + (0.68 * $Width)), $Y)
    $c = @(($X + $Width), ($Y + (0.34 * $Depth)))
    $d = @(($X + (0.30 * $Width)), ($Y + (0.73 * $Depth)))
    $a2 = @($a[0], ($a[1] + $Height))
    $b2 = @($b[0], ($b[1] + $Height))
    $c2 = @($c[0], ($c[1] + $Height))
    $d2 = @($d[0], ($d[1] + $Height))
    if ($Metal) {
        $frontLight = '#8F9DA2'
        $frontShade = '#465159'
        $sideLight = '#707B7F'
        $sideShade = '#343B40'
        $topLight = '#D0D9D9'
        $topShade = '#66747A'
    }
    else {
        $frontLight = '#B68A5C'
        $frontShade = '#60402B'
        $sideLight = '#8B6040'
        $sideShade = '#422D21'
        $topLight = '#D2A46B'
        $topShade = '#855A39'
    }
    Draw-Poly @($a, $d, $d2, $a2) $sideLight $sideShade '#483126' 3
    Draw-Poly @($d, $c, $c2, $d2) $frontLight $frontShade '#483126' 3
    if ($Open) {
        Draw-Poly @(
            @(($a[0] + (0.12 * $Width)), ($a[1] + (0.16 * $Depth))),
            @(($b[0] + (0.04 * $Width)), ($b[1] + (0.08 * $Depth))),
            @(($c[0] - (0.08 * $Width)), ($c[1] + (0.15 * $Depth))),
            @(($d[0] - (0.04 * $Width)), ($d[1] - (0.06 * $Depth)))
        ) '#4A4540' '#22282C' '#403128' 2
    }
    else {
        Draw-Poly @($a, $b, $c, $d) $topLight $topShade '#483126' 3 -Rim -RimWidth 3
    }
    if ($Metal) {
        Draw-Line ($d[0] + 0.40 * ($c[0] - $d[0])) ($d[1] + 0.40 * ($c[1] - $d[1])) ($d2[0] + 0.40 * ($c2[0] - $d2[0])) ($d2[1] + 0.40 * ($c2[1] - $d2[1])) '#D8B27B' 7 225
        Draw-Line ($d[0] + 0.76 * ($c[0] - $d[0])) ($d[1] + 0.76 * ($c[1] - $d[1])) ($d2[0] + 0.76 * ($c2[0] - $d2[0])) ($d2[1] + 0.76 * ($c2[1] - $d2[1])) '#D8B27B' 6 210
        Draw-Line $a[0] $a[1] $d[0] $d[1] '#E6C28E' 4 200
    }
    else {
        Draw-Line ($d[0] + 0.34 * ($c[0] - $d[0])) ($d[1] + 0.34 * ($c[1] - $d[1])) ($d2[0] + 0.34 * ($c2[0] - $d2[0])) ($d2[1] + 0.34 * ($c2[1] - $d2[1])) '#D4A56E' 6 230
        Draw-Line ($d[0] + 0.75 * ($c[0] - $d[0])) ($d[1] + 0.75 * ($c[1] - $d[1])) ($d2[0] + 0.75 * ($c2[0] - $d2[0])) ($d2[1] + 0.75 * ($c2[1] - $d2[1])) '#D4A56E' 6 220
        Draw-Line $a[0] $a[1] $d[0] $d[1] '#E7B777' 4 230
    }
    Draw-Line ($d[0] + 0.08 * $Width) ($d[1] + 0.58 * $Height) ($c[0] - 0.08 * $Width) ($c[1] + 0.58 * $Height) '#332820' 3 140
    foreach ($t in @(0.34, 0.75)) {
        $px = $d[0] + ($t * ($c[0] - $d[0]))
        $py = $d[1] + ($t * ($c[1] - $d[1])) + (0.20 * $Height)
        Draw-Ellipse ($px - 3) ($py - 3) 6 6 '#F0CC94' '#885B39' '#382A22' 1
    }
}

function Draw-Pallet {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Depth = 32
    )
    Draw-Poly @(
        @($X, ($Y + (0.38 * $Depth))),
        @(($X + (0.68 * $Width)), $Y),
        @(($X + $Width), ($Y + (0.34 * $Depth))),
        @(($X + (0.30 * $Width)), ($Y + (0.78 * $Depth)))
    ) '#D2A36A' '#744A2E' '#493126' 3 -Rim -RimWidth 2.5
    Draw-Poly @(
        @(($X + (0.30 * $Width)), ($Y + (0.78 * $Depth))),
        @(($X + $Width), ($Y + (0.34 * $Depth))),
        @(($X + $Width), ($Y + (0.64 * $Depth))),
        @(($X + (0.30 * $Width)), ($Y + $Depth))
    ) '#A57448' '#503722' '#493126' 3
    foreach ($t in @(0.18, 0.48, 0.78)) {
        $sx = $X + ($t * $Width)
        Draw-Poly @(
            @($sx, ($Y + (0.39 * $Depth))),
            @(($sx + (0.12 * $Width)), ($Y + (0.34 * $Depth))),
            @(($sx + (0.12 * $Width)), ($Y + (0.67 * $Depth))),
            @($sx, ($Y + (0.72 * $Depth)))
        ) '#B98958' '#64432B' '#493126' 2
    }
    Draw-Line ($X + 0.11 * $Width) ($Y + 0.44 * $Depth) ($X + 0.71 * $Width) ($Y + 0.10 * $Depth) '#F4CB8D' 2 200
}

function Draw-Cart {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height,
        [int]$WheelCount = 2
    )
    Draw-Line ($X + 8) ($Y + $Height + 35) ($X + $Width - 10) ($Y + $Height + 35) '#46352A' 7
    Draw-Line ($X + 30) ($Y + $Height + 20) ($X + $Width - 32) ($Y + $Height + 50) '#9A704A' 5
    Draw-Line ($X + $Width - 25) ($Y + $Height + 20) ($X + 42) ($Y + $Height + 50) '#9A704A' 5
    $wheelY = $Y + $Height - 4
    if ($WheelCount -eq 4) {
        Draw-Wheel ($X + 25) $wheelY 43
        Draw-Wheel ($X + 87) $wheelY 43
        Draw-Wheel ($X + $Width - 130) $wheelY 43
        Draw-Wheel ($X + $Width - 68) $wheelY 43
    }
    else {
        Draw-Wheel ($X + 35) $wheelY 47
        Draw-Wheel ($X + $Width - 83) $wheelY 47
    }
    $topLeft = @(($X + 8), ($Y + 18))
    $topRight = @(($X + $Width - 18), ($Y + 4))
    $bottomRight = @(($X + $Width - 4), ($Y + $Height - 10))
    $bottomLeft = @(($X + 35), ($Y + $Height + 2))
    Draw-Poly @($topLeft, $topRight, $bottomRight, $bottomLeft) '#A77B52' '#573C2A' '#3B2A20' 4 -Rim -RimWidth 3
    Draw-Line $topLeft[0] $topLeft[1] $bottomLeft[0] $bottomLeft[1] '#E7B777' 5
    Draw-Line $topRight[0] $topRight[1] $bottomRight[0] $bottomRight[1] '#D89B60' 5
    Draw-Line ($X + 26) ($Y + 39) ($X + $Width - 22) ($Y + 27) '#E0B179' 4 220
    Draw-Line ($X + 39) ($Y + $Height - 3) ($X + $Width - 16) ($Y + $Height - 14) '#382920' 3 160
}

function Draw-SteelCoil {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Height
    )
    Draw-Ellipse $X $Y $Width $Height '#DCE3E1' '#68757B' '#3F342B' 3
    Draw-Ellipse ($X + 0.22 * $Width) ($Y + 0.18 * $Height) (0.57 * $Width) (0.62 * $Height) '#6A7378' '#30373A' '#D1A06A' 3
    Draw-Ellipse ($X + 0.34 * $Width) ($Y + 0.28 * $Height) (0.33 * $Width) (0.40 * $Height) '#BFC9C9' '#566168' '#55402E' 2
    Draw-Line ($X + 0.16 * $Width) ($Y + 0.20 * $Height) ($X + 0.41 * $Width) ($Y + 0.09 * $Height) '#FFF0D1' 3 225
}

function Draw-MachineUnit {
    param(
        [single]$X,
        [single]$Y,
        [single]$Scale = 1
    )
    $w = 154 * $Scale
    $h = 117 * $Scale
    Draw-RoundedRect ($X + 10 * $Scale) ($Y + 24 * $Scale) $w $h (13 * $Scale) '#9CAAAF' '#3E4B53' '#382C25' (3 * $Scale)
    Draw-Poly @(
        @(($X + (23 * $Scale)), ($Y + (35 * $Scale))),
        @(($X + (76 * $Scale)), ($Y + (15 * $Scale))),
        @(($X + (156 * $Scale)), ($Y + (37 * $Scale))),
        @(($X + (122 * $Scale)), ($Y + (61 * $Scale)))
    ) '#D0D9D8' '#66757B' '#47352A' (2.5 * $Scale) -Rim -RimWidth (2 * $Scale)
    Draw-Ellipse ($X + 91 * $Scale) ($Y + 56 * $Scale) (54 * $Scale) (54 * $Scale) '#D7D1BF' '#546169' '#463328' (3 * $Scale)
    Draw-Gear ($X + 118 * $Scale) ($Y + 83 * $Scale) (20 * $Scale) 0.23
    Draw-RoundedRect ($X + 27 * $Scale) ($Y + 56 * $Scale) (53 * $Scale) (47 * $Scale) (8 * $Scale) '#75858A' '#39464B' '#413228' (2 * $Scale)
    foreach ($i in 0..3) {
        $vx = $X + (36 + (10 * $i)) * $Scale
        Draw-Line $vx ($Y + 63 * $Scale) $vx ($Y + 94 * $Scale) '#D5C39F' (2 * $Scale) 205
    }
    Draw-RoundedRect ($X + 35 * $Scale) ($Y + 3 * $Scale) (80 * $Scale) (20 * $Scale) (7 * $Scale) '#BCC7C7' '#5A666B' '#45352B' (2 * $Scale)
    Draw-Ellipse ($X + 48 * $Scale) ($Y + 7 * $Scale) (13 * $Scale) (13 * $Scale) '#F2C880' '#A56338' '#473229' (1.5 * $Scale)
    Draw-Poly @(
        @(($X + (16 * $Scale)), ($Y + (132 * $Scale))),
        @(($X + (169 * $Scale)), ($Y + (132 * $Scale))),
        @(($X + (157 * $Scale)), ($Y + (148 * $Scale))),
        @(($X + (26 * $Scale)), ($Y + (148 * $Scale)))
    ) '#A5AFB0' '#353F44' '#382C25' (3 * $Scale) -Rim -RimWidth (2 * $Scale)
    Draw-Line ($X + 37 * $Scale) ($Y + 142 * $Scale) ($X + 145 * $Scale) ($Y + 142 * $Scale) '#E8B774' (2 * $Scale) 210
}

function Draw-RailCar {
    param(
        [single]$X,
        [single]$Y,
        [single]$Width,
        [single]$Scale = 1
    )
    Draw-Wheel ($X + 12 * $Scale) ($Y + 56 * $Scale) (30 * $Scale)
    Draw-Wheel ($X + $Width - 42 * $Scale) ($Y + 56 * $Scale) (30 * $Scale)
    Draw-Poly @(
        @($X, ($Y + (8 * $Scale))),
        @(($X + $Width - (8 * $Scale)), $Y),
        @(($X + $Width), ($Y + (45 * $Scale))),
        @(($X + (12 * $Scale)), ($Y + (53 * $Scale)))
    ) '#A77B52' '#533A29' '#392A21' (3 * $Scale) -Rim -RimWidth (2 * $Scale)
    Draw-Line ($X + 13 * $Scale) ($Y + 21 * $Scale) ($X + $Width - 10 * $Scale) ($Y + 13 * $Scale) '#E7BA7D' (3 * $Scale)
    Draw-Line ($X + 24 * $Scale) ($Y + 33 * $Scale) ($X + $Width - 17 * $Scale) ($Y + 25 * $Scale) '#382820' (2 * $Scale) 180
}

function Draw-Train {
    Draw-Line 18 257 300 257 '#493328' 7
    Draw-Line 30 270 293 270 '#946B48' 5
    Draw-RailCar 114 155 80 0.88
    Draw-Rock 126 116 38 44 1
    Draw-Rock 153 125 35 38 0
    Draw-RailCar 204 155 80 0.88
    Draw-Rock 213 117 38 44 0
    Draw-Rock 242 126 33 37 1
    Draw-Wheel 38 204 42
    Draw-Wheel 76 204 42
    Draw-RoundedRect 24 147 74 61 12 '#9EA9AA' '#3C474C' '#382A22' 4
    Draw-Poly @(@(32, 152), @(61, 130), @(88, 136), @(96, 153)) '#D4DAD6' '#637077' '#453229' 3 -Rim
    Draw-RoundedRect 44 115 24 38 8 '#C5CFCE' '#657278' '#403027' 3
    Draw-RoundedRect 52 100 15 18 6 '#C87941' '#7D3C27' '#413028' 2
    Draw-Line 26 171 96 166 '#E5B171' 4
    Draw-Ellipse 76 160 15 15 '#F0C87C' '#A35331' '#493328' 2
    Draw-Line 99 195 115 195 '#D2A05F' 5
    Draw-Line 184 194 204 194 '#D2A05F' 5
}

function Draw-Truck {
    param(
        [single]$X = 24,
        [single]$Y = 173,
        [single]$Width = 272
    )
    Draw-Wheel ($X + 33) ($Y + 58) 44
    Draw-Wheel ($X + $Width - 61) ($Y + 58) 44
    Draw-RoundedRect ($X + 2) ($Y + 4) ($Width * 0.73) 62 12 '#87949A' '#3B484F' '#382A22' 4
    Draw-Poly @(
        @(($X + 5), ($Y + 11)),
        @(($X + ($Width * 0.66)), ($Y + 8)),
        @(($X + ($Width * 0.66)), ($Y + 52)),
        @(($X + 5), ($Y + 56))
    ) '#ADB7B7' '#59676D' '#42332A' 3
    Draw-RoundedRect ($X + $Width * 0.69) ($Y + 15) ($Width * 0.27) 50 11 '#B6C0BF' '#58666B' '#382A22' 4
    Draw-Poly @(
        @(($X + ($Width * 0.71)), ($Y + 20)),
        @(($X + ($Width * 0.90)), ($Y + 19)),
        @(($X + ($Width * 0.90)), ($Y + 43)),
        @(($X + ($Width * 0.71)), ($Y + 44))
    ) '#F2D5A5' '#6D7A7D' '#46342A' 2
    Draw-Line ($X + 15) ($Y + 59) ($X + $Width - 6) ($Y + 59) '#E5B776' 4
}

function Render-Ore {
    param([int]$Size)
    switch ($Size) {
        2 {
            Draw-Rock 40 133 126 112 0
            Draw-Rock 116 94 122 118 1
            Draw-Rock 184 143 100 90 0
            Draw-Rock 76 169 110 95 1
        }
        3 {
            Draw-Line 28 270 293 270 '#493328' 7
            Draw-Line 48 281 274 281 '#9C7048' 5
            Draw-Cart 52 150 220 75
            Draw-Rock 82 113 69 66 0
            Draw-Rock 130 102 83 78 1
            Draw-Rock 179 120 68 64 0
        }
        4 {
            Draw-Line 25 273 296 273 '#493328' 7
            Draw-Line 44 284 282 284 '#9C7048' 5
            Draw-Cart 33 148 254 85 4
            Draw-Rock 57 113 73 72 0
            Draw-Rock 111 96 88 87 1
            Draw-Rock 174 104 82 83 0
            Draw-Rock 218 129 54 55 1
        }
        5 {
            Draw-Pallet 45 226 232 34
            Draw-Crate 52 105 218 116 45 -Open
            Draw-Rock 78 94 72 68 0
            Draw-Rock 127 79 82 78 1
            Draw-Rock 179 98 68 63 0
            Draw-Rock 211 116 44 45 1
        }
        6 {
            Draw-Train
        }
    }
}

function Render-Ingot {
    param([int]$Size)
    switch ($Size) {
        1 {
            Draw-MetalBar 50 114 220 107 'ingot'
        }
        2 {
            Draw-MetalBar 43 148 179 78 'ingot'
            Draw-MetalBar 109 98 166 75 'ingot'
        }
        3 {
            Draw-Crate 49 112 221 116 43 -Open
            Draw-MetalBar 88 83 115 54 'ingot'
            Draw-MetalBar 146 96 103 49 'ingot'
        }
        4 {
            Draw-Pallet 42 228 240 34
            Draw-MetalBar 54 155 133 63 'ingot'
            Draw-MetalBar 144 150 126 60 'ingot'
            Draw-MetalBar 83 112 139 60 'ingot'
        }
        5 {
            Draw-Pallet 38 228 244 34
            Draw-MetalBar 44 164 112 56 'ingot'
            Draw-MetalBar 115 164 112 56 'ingot'
            Draw-MetalBar 182 164 87 54 'ingot'
            Draw-MetalBar 80 123 119 54 'ingot'
            Draw-MetalBar 163 123 101 53 'ingot'
        }
        6 {
            Draw-Pallet 39 230 241 33
            Draw-Crate 49 120 214 103 41 -Metal
            Draw-MetalBar 90 91 127 55 'ingot'
            Draw-Line 100 132 100 220 '#D49A60' 8
            Draw-Line 212 128 212 218 '#D49A60' 8
        }
    }
}

function Render-Steel {
    param([int]$Size)
    switch ($Size) {
        1 {
            Draw-SteelBeam 43 139 235 62 3
        }
        2 {
            Draw-SteelBeam 51 174 214 48 2
            Draw-SteelBeam 58 145 207 43 2
            Draw-SteelBeam 64 116 199 42 2
            Draw-Line 100 116 98 219 '#D7A268' 8
            Draw-Line 224 112 222 209 '#D7A268' 8
        }
        3 {
            Draw-Crate 49 111 220 119 44 -Open -Metal
            Draw-SteelBeam 82 88 150 42 2
            Draw-SteelBeam 95 69 139 38 2
        }
        4 {
            Draw-Pallet 36 228 248 34
            Draw-SteelBeam 48 169 213 47 2
            Draw-SteelBeam 56 136 210 42 2
            Draw-SteelBeam 67 106 192 40 2
            Draw-Line 116 106 114 209 '#D29A5D' 8
            Draw-Line 223 104 222 207 '#D29A5D' 8
        }
        5 {
            Draw-Pallet 39 226 241 34
            Draw-SteelCoil 54 122 85 82
            Draw-SteelCoil 122 103 96 93
            Draw-SteelCoil 194 129 70 68
            Draw-Line 100 110 101 214 '#D49B5E' 7
            Draw-Line 205 105 205 210 '#D49B5E' 7
        }
        6 {
            Draw-Truck 20 169 280
            Draw-SteelBeam 43 116 224 43 2
            Draw-SteelBeam 53 89 209 39 2
            Draw-Line 52 117 51 162 '#D59C61' 7
            Draw-Line 246 106 245 162 '#D59C61' 7
        }
    }
}

function Render-MetalPart {
    param([int]$Size)
    switch ($Size) {
        1 {
            Draw-Gear 160 158 105 0.25
        }
        2 {
            Draw-RoundedRect 62 155 197 82 14 '#A57A52' '#493226' '#3A2B23' 4
            Draw-Poly @(@(72, 156), @(210, 135), @(257, 155), @(119, 178)) '#CBA16C' '#775033' '#4A3226' 3 -Rim
            Draw-Gear 111 137 35 0.24
            Draw-Ellipse 157 139 36 36 '#BFC9C8' '#4C5960' '#46352A' 3
            Draw-Line 175 157 211 143 '#D9C69F' 8
            Draw-Line 201 141 216 160 '#E7D2AA' 7
            Draw-Ellipse 211 175 22 22 '#D1D8D5' '#55646A' '#43332A' 2
        }
        3 {
            Draw-Pallet 43 230 236 32
            Draw-Crate 52 112 219 118 44 -Open -Metal
            Draw-Gear 115 94 31 0.25
            Draw-Ellipse 146 105 47 30 '#D5D8D1' '#5C676B' '#49352A' 3
            Draw-Line 177 87 220 101 '#E6C78D' 9
            Draw-Line 189 104 219 131 '#D8D4C5' 8
        }
        4 {
            Draw-Pallet 41 229 240 34
            Draw-Crate 50 143 122 83 35 -Metal
            Draw-Crate 145 123 124 98 38 -Metal
            Draw-Gear 201 117 24 0.25
            Draw-Line 84 140 134 121 '#D8C494' 8
        }
        5 {
            Draw-Line 53 221 268 221 '#473328' 8
            Draw-RoundedRect 62 92 196 132 10 '#6F7A7D' '#353F43' '#372A22' 4
            Draw-Line 70 147 249 147 '#D4A267' 7
            Draw-Line 70 193 249 193 '#D4A267' 7
            foreach ($x in @(77, 132, 190, 235)) {
                Draw-Line $x 98 $x 217 '#C38B53' 5
            }
            Draw-Gear 109 121 24 0.22
            Draw-Ellipse 166 105 47 34 '#D4D9D5' '#5C686D' '#433229' 3
            Draw-Line 180 153 219 129 '#E0D0A8' 9
            Draw-Ellipse 98 159 30 28 '#BCC6C5' '#4A565B' '#403228' 3
            Draw-Gear 219 179 18 0.22
        }
        6 {
            Draw-Pallet 35 231 250 32
            Draw-Crate 45 106 229 126 48 -Metal
            Draw-Line 83 105 83 226 '#D49A5E' 9
            Draw-Line 153 91 153 221 '#D49A5E' 8
            Draw-Line 224 108 224 222 '#D49A5E' 9
            Draw-Gear 197 89 29 0.25
        }
    }
}

function Render-Machine {
    param([int]$Size)
    switch ($Size) {
        1 {
            Draw-MachineUnit 58 69 1.28
        }
        2 {
            Draw-RoundedRect 42 214 238 28 12 '#A98159' '#4B3527' '#3B2C23' 3
            Draw-Gear 106 160 42 0.24
            Draw-RoundedRect 151 118 63 83 12 '#AAB6B7' '#47545A' '#3A2D25' 3
            Draw-Ellipse 168 104 48 30 '#D0D7D4' '#59666C' '#46352B' 3
            Draw-Line 166 146 201 146 '#E3C897' 4
            Draw-Line 166 159 201 159 '#E3C897' 4
            Draw-Line 166 172 201 172 '#E3C897' 4
            Draw-Line 224 145 256 176 '#C5D0CF' 8
            Draw-Ellipse 229 171 28 28 '#D7DCD7' '#637076' '#44342A' 3
            Draw-Line 64 218 64 239 '#E1B372' 5
            Draw-Line 132 218 132 239 '#E1B372' 5
            Draw-Line 203 218 203 239 '#E1B372' 5
        }
        3 {
            Draw-Pallet 38 230 244 32
            Draw-Crate 47 109 225 117 45 -Open -Metal
            Draw-MachineUnit 87 81 0.76
        }
        4 {
            Draw-Pallet 35 231 250 32
            Draw-Crate 42 105 238 126 49 -Metal
            Draw-MachineUnit 94 91 0.72
            Draw-Line 88 103 88 223 '#D69A5B' 8
            Draw-Line 222 111 222 222 '#D69A5B' 8
        }
        5 {
            Draw-Line 26 233 294 233 '#5A402D' 9
            Draw-Line 38 245 282 245 '#B17A48' 5
            Draw-RoundedRect 43 203 236 24 10 '#B27D4E' '#4B3324' '#382920' 3
            Draw-MachineUnit 28 91 0.55
            Draw-MachineUnit 109 91 0.55
            Draw-MachineUnit 190 91 0.55
            Draw-Line 101 170 113 170 '#D7AB70' 7
            Draw-Line 182 170 194 170 '#D7AB70' 7
        }
        6 {
            Draw-RoundedRect 33 188 254 55 15 '#707D80' '#343E43' '#382A21' 4
            Draw-Poly @(@(44, 104), @(105, 78), @(177, 88), @(177, 188), @(44, 188)) '#AEB8B6' '#47545A' '#382A22' 4 -Rim
            Draw-Poly @(@(177, 111), @(234, 95), @(275, 116), @(275, 188), @(177, 188)) '#859296' '#3B474D' '#382A22' 4
            Draw-RoundedRect 71 52 40 91 17 '#AEBBBB' '#4A575C' '#392B23' 3
            Draw-RoundedRect 215 49 34 71 14 '#C0C9C6' '#57656A' '#392B23' 3
            Draw-Ellipse 72 132 63 58 '#D6D0BD' '#526068' '#453329' 3
            Draw-Gear 103 159 26 0.24
            Draw-RoundedRect 141 112 27 68 11 '#CFD4CF' '#657278' '#44332A' 3
            foreach ($i in 0..3) {
                $x = 185 + (17 * $i)
                Draw-Line $x 129 ($x - 3) 179 '#E3C891' 4
            }
            Draw-Line 37 193 284 193 '#E4B776' 4
            Draw-Line 41 225 280 225 '#D39859' 4
            Draw-Wheel 55 218 35
            Draw-Wheel 230 218 35
        }
    }
}

$catalog = @(
    @{ Id = 'ironOre'; Names = @('Iron Ore', 'Ore Stack', 'Ore Cart', 'Ore Wagon', 'Ore Pallet', 'Ore Train') },
    @{ Id = 'ironIngot'; Names = @('Iron Ingot', 'Ingot Pair', 'Ingot Crate', 'Ingot Pallet', 'Ingot Load', 'Ingot Shipment') },
    @{ Id = 'steel'; Names = @('Steel Bar', 'Steel Bundle', 'Steel Crate', 'Steel Load', 'Steel Pallet', 'Steel Shipment') },
    @{ Id = 'metalPart'; Names = @('Metal Part', 'Parts Box', 'Parts Crate', 'Parts Pallet', 'Parts Rack', 'Parts Shipment') },
    @{ Id = 'machine'; Names = @('Machine', 'Machine Kit', 'Machine Crate', 'Machine Shipment', 'Machine Line', 'Machine Plant') }
)

$expectedFiles = @()
foreach ($family in $catalog) {
    for ($size = 1; $size -le 6; $size++) {
        $expectedFiles += "$($family.Id)-s$size.png"
    }
}

$artDirectory = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent
$ironSource = Join-Path $artDirectory 'iron.png'
if (-not (Test-Path -LiteralPath $ironSource -PathType Leaf)) {
    throw "Required existing Iron Ore art was not found: $ironSource"
}

$sourceImage = [System.Drawing.Image]::FromFile($ironSource)
try {
    if ($sourceImage.Width -ne 320 -or $sourceImage.Height -ne 320) {
        throw "The existing Iron Ore art must be 320x320; found $($sourceImage.Width)x$($sourceImage.Height)."
    }
}
finally {
    $sourceImage.Dispose()
}

function Render-Icon {
    param(
        [string]$Family,
        [int]$Size,
        [string]$Path
    )
    $bitmap = [System.Drawing.Bitmap]::new(320, 320, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0))
        $script:CanvasGraphics = $graphics
        Draw-SoftShadow 160 272 220 34
        switch ($Family) {
            'ironOre' { Render-Ore $Size }
            'ironIngot' { Render-Ingot $Size }
            'steel' { Render-Steel $Size }
            'metalPart' { Render-MetalPart $Size }
            'machine' { Render-Machine $Size }
            default { throw "Unknown metal family: $Family" }
        }
        $graphics.Dispose()
        $graphics = $null
        $stream = [System.IO.FileStream]::new(
            $Path,
            [System.IO.FileMode]::CreateNew,
            [System.IO.FileAccess]::Write,
            [System.IO.FileShare]::None
        )
        try {
            $bitmap.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
        }
        finally {
            $stream.Dispose()
        }
    }
    finally {
        if ($null -ne $graphics) {
            $graphics.Dispose()
        }
        $bitmap.Dispose()
        $script:CanvasGraphics = $null
    }
}

$created = 0
$reused = 0
foreach ($family in $catalog) {
    for ($size = 1; $size -le 6; $size++) {
        $fileName = "$($family.Id)-s$size.png"
        $outputPath = Join-Path $PSScriptRoot $fileName
        if (Test-Path -LiteralPath $outputPath -PathType Leaf) {
            $reused++
            continue
        }
        if ($family.Id -eq 'ironOre' -and $size -eq 1) {
            [System.IO.File]::Copy($ironSource, $outputPath)
        }
        else {
            Render-Icon $family.Id $size $outputPath
        }
        $created++
    }
}

$pngFiles = @(Get-ChildItem -LiteralPath $PSScriptRoot -File -Filter '*.png' | Select-Object -ExpandProperty Name | Sort-Object)
$expectedSorted = @($expectedFiles | Sort-Object)
$fileDifferences = @(Compare-Object $expectedSorted $pngFiles)
if ($pngFiles.Length -ne 30 -or $fileDifferences.Length -ne 0) {
    throw "Expected exactly 30 named metal variants; found $($pngFiles.Count) PNG files."
}

foreach ($fileName in $expectedFiles) {
    $path = Join-Path $PSScriptRoot $fileName
    $image = [System.Drawing.Bitmap]::FromFile($path)
    try {
        if ($image.Width -ne 320 -or $image.Height -ne 320) {
            throw "$fileName is $($image.Width)x$($image.Height), expected 320x320."
        }
        if ($image.GetPixel(0, 0).A -ne 0) {
            throw "$fileName does not have a transparent canvas corner."
        }
    }
    finally {
        $image.Dispose()
    }
}

Write-Output "Metal icon batch complete: $created created, $reused preserved; 30 PNGs verified at 320x320 with transparency."
foreach ($fileName in $expectedFiles) {
    Write-Output $fileName
}
