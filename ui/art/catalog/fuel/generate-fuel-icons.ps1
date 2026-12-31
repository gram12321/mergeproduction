$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$CanvasSize = 320
$OutputDirectory = $PSScriptRoot
$ExistingCoalIcon = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\coal.png'))
$Outline = [System.Drawing.Color]::FromArgb(255, 67, 52, 42)

function Color-FromHex {
    param([string]$Hex, [int]$Alpha = 255)
    $value = $Hex.TrimStart('#')
    return [System.Drawing.Color]::FromArgb(
        $Alpha,
        [Convert]::ToInt32($value.Substring(0, 2), 16),
        [Convert]::ToInt32($value.Substring(2, 2), 16),
        [Convert]::ToInt32($value.Substring(4, 2), 16)
    )
}

function Draw-Line {
    param(
        [System.Drawing.Graphics]$Graphics,
        [single]$X1, [single]$Y1, [single]$X2, [single]$Y2,
        [System.Drawing.Color]$Color, [single]$Width = 3
    )
    $pen = [System.Drawing.Pen]::new($Color, $Width)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $Graphics.DrawLine($pen, $X1, $Y1, $X2, $Y2)
    $pen.Dispose()
}

function Fill-Ellipse {
    param(
        [System.Drawing.Graphics]$Graphics,
        [single]$X, [single]$Y, [single]$Width, [single]$Height,
        [System.Drawing.Color]$Color
    )
    $brush = [System.Drawing.SolidBrush]::new($Color)
    $Graphics.FillEllipse($brush, $X, $Y, $Width, $Height)
    $brush.Dispose()
}

function Draw-Ellipse {
    param(
        [System.Drawing.Graphics]$Graphics,
        [single]$X, [single]$Y, [single]$Width, [single]$Height,
        [System.Drawing.Color]$Color, [single]$LineWidth = 3
    )
    $pen = [System.Drawing.Pen]::new($Color, $LineWidth)
    $Graphics.DrawEllipse($pen, $X, $Y, $Width, $Height)
    $pen.Dispose()
}

function Draw-Polygon {
    param(
        [System.Drawing.Graphics]$Graphics,
        [single[]]$Coordinates,
        [System.Drawing.Color]$TopColor,
        [System.Drawing.Color]$BottomColor,
        [System.Drawing.Color]$EdgeColor = $script:Outline,
        [single]$LineWidth = 3
    )
    $points = [System.Drawing.PointF[]]::new([int]($Coordinates.Length / 2))
    $minX = [single]::MaxValue
    $minY = [single]::MaxValue
    $maxX = [single]::MinValue
    $maxY = [single]::MinValue
    for ($i = 0; $i -lt $Coordinates.Length; $i += 2) {
        $x = [single]$Coordinates[$i]
        $y = [single]$Coordinates[$i + 1]
        $points[[int]($i / 2)] = [System.Drawing.PointF]::new($x, $y)
        $minX = [Math]::Min($minX, $x)
        $minY = [Math]::Min($minY, $y)
        $maxX = [Math]::Max($maxX, $x)
        $maxY = [Math]::Max($maxY, $y)
    }
    $rect = [System.Drawing.RectangleF]::new(
        $minX, $minY, [Math]::Max(1, $maxX - $minX), [Math]::Max(1, $maxY - $minY)
    )
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        $rect, $TopColor, $BottomColor, [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $Graphics.FillPolygon($brush, $points)
    $brush.Dispose()
    if ($LineWidth -gt 0) {
        $pen = [System.Drawing.Pen]::new($EdgeColor, $LineWidth)
        $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
        $Graphics.DrawPolygon($pen, $points)
        $pen.Dispose()
    }
}

function Draw-RoundRect {
    param(
        [System.Drawing.Graphics]$Graphics,
        [single]$X, [single]$Y, [single]$Width, [single]$Height, [single]$Radius,
        [System.Drawing.Color]$TopColor, [System.Drawing.Color]$BottomColor,
        [System.Drawing.Color]$EdgeColor = $script:Outline, [single]$LineWidth = 3
    )
    $diameter = [single]([Math]::Min(2 * $Radius, [Math]::Min($Width, $Height)))
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc($X + $Width - $diameter, $Y, $diameter, $diameter, 270, 90)
    $path.AddArc($X + $Width - $diameter, $Y + $Height - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc($X, $Y + $Height - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    $rect = [System.Drawing.RectangleF]::new($X, $Y, $Width, $Height)
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        $rect, $TopColor, $BottomColor, [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $Graphics.FillPath($brush, $path)
    $brush.Dispose()
    if ($LineWidth -gt 0) {
        $pen = [System.Drawing.Pen]::new($EdgeColor, $LineWidth)
        $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
        $Graphics.DrawPath($pen, $path)
        $pen.Dispose()
    }
    $path.Dispose()
}

function Draw-Shadow {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX = 160, [single]$BaseY = 268, [single]$Width = 150)
    for ($i = 3; $i -ge 0; $i--) {
        $spread = $i * 13
        $alpha = 8 + (3 - $i) * 5
        Fill-Ellipse $Graphics ($CenterX - $Width / 2 - $spread / 2) ($BaseY - 5 - $i * 2) `
            ($Width + $spread) (13 + $i * 5) (Color-FromHex '5B3925' $alpha)
    }
    Fill-Ellipse $Graphics ($CenterX - $Width * 0.31) ($BaseY - 1) ($Width * 0.62) 5 (Color-FromHex '53331F' 28)
}

function Draw-Rock {
    param(
        [System.Drawing.Graphics]$Graphics,
        [single]$CenterX, [single]$CenterY, [single]$Scale,
        [bool]$Coke = $false
    )
    $shape = @(-0.88, 0.12, -0.62, -0.48, -0.16, -0.78, 0.46, -0.68, 0.9, -0.12, 0.74, 0.52, 0.2, 0.76, -0.5, 0.67)
    $coords = @()
    for ($i = 0; $i -lt $shape.Length; $i += 2) {
        $coords += ($CenterX + $shape[$i] * $Scale)
        $coords += ($CenterY + $shape[$i + 1] * $Scale)
    }
    if ($Coke) {
        Draw-Polygon $Graphics $coords (Color-FromHex '71604E') (Color-FromHex '272A2A') (Color-FromHex '493B31') 3
        Draw-Polygon $Graphics @(
            ($CenterX - .58 * $Scale), ($CenterY - .1 * $Scale),
            ($CenterX - .16 * $Scale), ($CenterY - .71 * $Scale),
            ($CenterX + .25 * $Scale), ($CenterY - .54 * $Scale),
            ($CenterX - .02 * $Scale), ($CenterY - .2 * $Scale)
        ) (Color-FromHex 'B18A5F') (Color-FromHex '584536') (Color-FromHex '000000' 0) 0
        Draw-Polygon $Graphics @(
            ($CenterX + .13 * $Scale), ($CenterY - .13 * $Scale),
            ($CenterX + .55 * $Scale), ($CenterY - .47 * $Scale),
            ($CenterX + .8 * $Scale), ($CenterY - .08 * $Scale),
            ($CenterX + .38 * $Scale), ($CenterY + .15 * $Scale)
        ) (Color-FromHex '41403A') (Color-FromHex '282B2A') (Color-FromHex '000000' 0) 0
        Draw-Line $Graphics ($CenterX - .3 * $Scale) ($CenterY + .3 * $Scale) `
            ($CenterX + .16 * $Scale) ($CenterY + .05 * $Scale) (Color-FromHex 'AF8051' 170) 2
    }
    else {
        Draw-Polygon $Graphics $coords (Color-FromHex '656A6B') (Color-FromHex '24292C') (Color-FromHex '3B3530') 3
        Draw-Polygon $Graphics @(
            ($CenterX - .6 * $Scale), ($CenterY - .12 * $Scale),
            ($CenterX - .17 * $Scale), ($CenterY - .68 * $Scale),
            ($CenterX + .08 * $Scale), ($CenterY - .45 * $Scale),
            ($CenterX - .08 * $Scale), ($CenterY - .05 * $Scale)
        ) (Color-FromHex 'A3A6A3') (Color-FromHex '626666') (Color-FromHex '000000' 0) 0
        Draw-Polygon $Graphics @(
            ($CenterX + .07 * $Scale), ($CenterY - .08 * $Scale),
            ($CenterX + .47 * $Scale), ($CenterY - .55 * $Scale),
            ($CenterX + .79 * $Scale), ($CenterY - .11 * $Scale),
            ($CenterX + .39 * $Scale), ($CenterY + .12 * $Scale)
        ) (Color-FromHex '454A4C') (Color-FromHex '292D2F') (Color-FromHex '000000' 0) 0
        Draw-Line $Graphics ($CenterX - .42 * $Scale) ($CenterY + .39 * $Scale) `
            ($CenterX + .21 * $Scale) ($CenterY + .22 * $Scale) (Color-FromHex '8D918F' 170) 2
    }
}

function Draw-Heap {
    param(
        [System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$Baseline,
        [single]$Scale = 1, [bool]$Coke = $false, [int]$Count = 6
    )
    $layout = @(
        @(0, -49, 34), @(-35, -29, 39), @(34, -27, 38),
        @(-67, -4, 37), @(-20, -3, 43), @(31, -2, 42), @(70, -3, 32),
        @(-47, 19, 30), @(15, 20, 34), @(53, 20, 28)
    )
    for ($i = 0; $i -lt [Math]::Min($Count, $layout.Count); $i++) {
        $part = $layout[$i]
        Draw-Rock $Graphics ($CenterX + $part[0] * $Scale) ($Baseline + $part[1] * $Scale) `
            ($part[2] * $Scale) $Coke
    }
}

function Draw-Wheel {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$CenterY, [single]$Radius)
    Fill-Ellipse $Graphics ($CenterX - $Radius) ($CenterY - $Radius) (2 * $Radius) (2 * $Radius) (Color-FromHex '3A3430')
    Draw-Ellipse $Graphics ($CenterX - $Radius) ($CenterY - $Radius) (2 * $Radius) (2 * $Radius) (Color-FromHex '97724F') 4
    Fill-Ellipse $Graphics ($CenterX - $Radius * .38) ($CenterY - $Radius * .38) `
        ($Radius * .76) ($Radius * .76) (Color-FromHex 'C2935C')
    Fill-Ellipse $Graphics ($CenterX - $Radius * .13) ($CenterY - $Radius * .13) `
        ($Radius * .26) ($Radius * .26) (Color-FromHex '655044')
}

function Draw-Sack {
    param([System.Drawing.Graphics]$Graphics, [bool]$Coke = $false)
    $clothTop = if ($Coke) { Color-FromHex 'A77D52' } else { Color-FromHex 'C6A16E' }
    $clothBottom = if ($Coke) { Color-FromHex '765438' } else { Color-FromHex '8B6745' }
    Draw-Shadow $Graphics 160 278 142
    Draw-Polygon $Graphics @(
        112, 121, 127, 91, 145, 78, 176, 78, 195, 94, 210, 125,
        221, 193, 207, 265, 184, 278, 131, 278, 108, 259, 99, 194
    ) $clothTop $clothBottom (Color-FromHex '624A35') 4
    Fill-Ellipse $Graphics 118 80 84 26 (Color-FromHex '302C29')
    Draw-Heap $Graphics 160 95 .62 $Coke 5
    Draw-Line $Graphics 121 137 136 250 (Color-FromHex 'E0BE8B' 180) 4
    Draw-Line $Graphics 196 136 184 249 (Color-FromHex '6C4D32' 190) 4
    Draw-Line $Graphics 124 257 197 257 (Color-FromHex 'D1AE7C' 190) 3
    Draw-Line $Graphics 119 111 200 111 (Color-FromHex 'D9B982') 5
    Draw-Line $Graphics 144 104 154 112 (Color-FromHex '64472F') 4
    Draw-Line $Graphics 176 104 166 112 (Color-FromHex '64472F') 4
}

function Draw-MiningCart {
    param([System.Drawing.Graphics]$Graphics, [bool]$Coke = $false)
    Draw-Shadow $Graphics 160 279 194
    Draw-Line $Graphics 177 212 248 256 (Color-FromHex '72533A') 8
    Draw-Line $Graphics 190 222 261 263 (Color-FromHex 'B17A43') 5
    Draw-Wheel $Graphics 111 254 26
    Draw-Wheel $Graphics 203 254 26
    Draw-Polygon $Graphics @(78, 151, 244, 151, 226, 226, 99, 226) `
        (Color-FromHex 'BB8750') (Color-FromHex '754A2B') (Color-FromHex '49382D') 5
    Draw-Heap $Graphics 160 174 .78 $Coke 6
    Draw-Line $Graphics 80 151 244 151 (Color-FromHex 'D3A063') 8
    foreach ($x in @(94, 226)) {
        Fill-Ellipse $Graphics ($x - 5) 163 10 10 (Color-FromHex '59402C')
        Fill-Ellipse $Graphics ($x - 5) 211 10 10 (Color-FromHex '59402C')
    }
    Draw-Line $Graphics 128 228 191 228 (Color-FromHex 'D39A5B' 190) 4
}

function Draw-RailWagon {
    param([System.Drawing.Graphics]$Graphics, [bool]$Coke = $false)
    Draw-Shadow $Graphics 160 281 236
    Draw-Line $Graphics 42 277 278 277 (Color-FromHex '866446') 5
    Draw-Line $Graphics 58 287 261 287 (Color-FromHex 'B08A5E') 4
    Draw-Wheel $Graphics 94 259 25
    Draw-Wheel $Graphics 226 259 25
    Draw-Polygon $Graphics @(43, 155, 277, 155, 255, 231, 66, 231) `
        (Color-FromHex '8B6242') (Color-FromHex '563C2D') (Color-FromHex '49382F') 5
    Draw-Heap $Graphics 160 177 1.02 $Coke 8
    Draw-Line $Graphics 47 154 274 154 (Color-FromHex 'D09A5D') 9
    foreach ($x in @(75, 120, 160, 200, 245)) {
        Draw-Line $Graphics $x 164 $x 223 (Color-FromHex 'C28D56' 210) 5
    }
    Draw-Line $Graphics 74 239 248 239 (Color-FromHex '6B5039') 5
}

function Draw-CoalTrain {
    param([System.Drawing.Graphics]$Graphics, [bool]$Coke = $false)
    $engine = if ($Coke) { Color-FromHex '874D37' } else { Color-FromHex '42685B' }
    $engineDark = if ($Coke) { Color-FromHex '57392F' } else { Color-FromHex '2C493F' }
    Draw-Shadow $Graphics 160 282 250
    Draw-Line $Graphics 31 280 289 280 (Color-FromHex '8F6C4C') 5
    Draw-Line $Graphics 47 289 273 289 (Color-FromHex 'B28B5D') 4
    Draw-Polygon $Graphics @(39, 177, 127, 177, 127, 236, 39, 236) `
        (Color-FromHex '896342') (Color-FromHex '5A4030') (Color-FromHex '49372D') 4
    Draw-Heap $Graphics 83 180 .43 $Coke 5
    Draw-Polygon $Graphics @(143, 166, 207, 166, 207, 235, 138, 235) `
        $engine $engineDark (Color-FromHex '44372F') 5
    Draw-RoundRect $Graphics 176 125 73 70 10 (Color-FromHex '75806E') `
        $engineDark (Color-FromHex '45382F') 4
    Draw-RectGradient $Graphics 184 139 54 34 (Color-FromHex 'D6AA70') (Color-FromHex '73543A')
    Draw-RoundRect $Graphics 125 198 116 38 14 (Color-FromHex '886341') `
        (Color-FromHex '503A2E') (Color-FromHex '45372F') 4
    Draw-RoundRect $Graphics 144 116 29 62 8 (Color-FromHex '5B4938') `
        (Color-FromHex '332E2B') (Color-FromHex '48382E') 4
    Draw-Ellipse $Graphics 137 108 43 15 (Color-FromHex '48362D') 4
    Fill-Ellipse $Graphics 230 180 19 19 (Color-FromHex 'F1C36D')
    Draw-Ellipse $Graphics 230 180 19 19 (Color-FromHex '8D6339') 3
    Draw-Wheel $Graphics 63 254 20
    Draw-Wheel $Graphics 112 254 20
    Draw-Wheel $Graphics 158 254 18
    Draw-Wheel $Graphics 214 254 18
    Draw-Line $Graphics 126 186 142 186 (Color-FromHex 'D49A57') 6
    Draw-Line $Graphics 151 176 151 194 (Color-FromHex 'C79B63') 4
    Draw-Line $Graphics 160 176 160 194 (Color-FromHex 'C79B63') 4
}

function Draw-RectGradient {
    param(
        [System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height,
        [System.Drawing.Color]$TopColor, [System.Drawing.Color]$BottomColor
    )
    $rect = [System.Drawing.RectangleF]::new($X, $Y, $Width, $Height)
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        $rect, $TopColor, $BottomColor, [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $Graphics.FillRectangle($brush, $X, $Y, $Width, $Height)
    $brush.Dispose()
}

function Draw-Briquette {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    Draw-Polygon $Graphics @(
        $X, ($Y + $Height * .24), ($X + $Width * .16), $Y, ($X + $Width), ($Y + $Height * .04),
        ($X + $Width * .88), ($Y + $Height * .76), ($X + $Width * .74), ($Y + $Height),
        ($X + $Width * .08), ($Y + $Height * .92)
    ) (Color-FromHex '705139') (Color-FromHex '332B26') (Color-FromHex '45342B') 3
    Draw-Polygon $Graphics @(
        $X, ($Y + $Height * .24), ($X + $Width * .16), $Y,
        ($X + $Width), ($Y + $Height * .04), ($X + $Width * .86), ($Y + $Height * .28)
    ) (Color-FromHex 'A77A4A') (Color-FromHex '62432F') (Color-FromHex '000000' 0) 0
    Draw-Line $Graphics ($X + $Width * .2) ($Y + $Height * .38) `
        ($X + $Width * .75) ($Y + $Height * .43) (Color-FromHex '2D2926' 230) 4
    Draw-Line $Graphics ($X + $Width * .18) ($Y + $Height * .65) `
        ($X + $Width * .72) ($Y + $Height * .69) (Color-FromHex '292522' 210) 3
    Draw-Line $Graphics ($X + $Width * .22) ($Y + $Height * .2) `
        ($X + $Width * .78) ($Y + $Height * .23) (Color-FromHex 'D2A46A' 180) 3
}

function Draw-BriquettePack {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 276 154
    Draw-Briquette $Graphics 69 143 96 87
    Draw-Briquette $Graphics 144 113 108 92
    Draw-Briquette $Graphics 132 183 108 84
    Draw-Polygon $Graphics @(91, 165, 230, 160, 221, 211, 97, 219) `
        (Color-FromHex 'CDA56F') (Color-FromHex '92714C') (Color-FromHex '725439') 3
    Draw-Line $Graphics 104 179 221 175 (Color-FromHex 'E2C390') 4
    Draw-Line $Graphics 108 201 219 197 (Color-FromHex '795837') 4
    Draw-Line $Graphics 158 164 160 213 (Color-FromHex '715337') 4
}

function Draw-Crate {
    param(
        [System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height,
        [bool]$Briquettes = $false, [bool]$Batteries = $false
    )
    Draw-Polygon $Graphics @(
        $X, ($Y + 17), ($X + 21), $Y, ($X + $Width - 11), ($Y + 4),
        ($X + $Width), ($Y + 22), ($X + $Width - 8), ($Y + $Height), ($X + 12), ($Y + $Height - 2)
    ) (Color-FromHex 'C39961') (Color-FromHex '805637') (Color-FromHex '60432F') 5
    if ($Briquettes) {
        Draw-Briquette $Graphics ($X + 31) ($Y - 57) 80 62
        Draw-Briquette $Graphics ($X + 101) ($Y - 70) 85 67
        Draw-Briquette $Graphics ($X + 76) ($Y - 31) 82 59
    }
    if ($Batteries) {
        Draw-Cell $Graphics ($X + 39) ($Y - 90) 46 92
        Draw-Cell $Graphics ($X + 91) ($Y - 96) 46 98
        Draw-Cell $Graphics ($X + 143) ($Y - 86) 46 88
    }
    Draw-Line $Graphics ($X + 9) ($Y + 20) ($X + $Width - 9) ($Y + 20) (Color-FromHex 'E0B477') 8
    Draw-Line $Graphics ($X + 12) ($Y + $Height - 31) ($X + $Width - 12) ($Y + $Height - 31) `
        (Color-FromHex 'A97946') 8
    Draw-Line $Graphics ($X + 35) ($Y + 23) ($X + 35) ($Y + $Height - 32) (Color-FromHex 'D9AE73') 5
    Draw-Line $Graphics ($X + $Width - 38) ($Y + 23) ($X + $Width - 38) ($Y + $Height - 31) `
        (Color-FromHex '6B4A32') 5
    Draw-RoundRect $Graphics ($X + $Width * .36) ($Y + 12) ($Width * .28) 22 8 `
        (Color-FromHex '60442F') (Color-FromHex '60442F') (Color-FromHex '60442F') 0
}

function Draw-Pallet {
    param([System.Drawing.Graphics]$Graphics, [bool]$Briquettes = $true)
    Draw-Shadow $Graphics 160 281 235
    Draw-Briquette $Graphics 58 99 84 76
    Draw-Briquette $Graphics 133 89 91 80
    Draw-Briquette $Graphics 193 111 73 69
    Draw-Briquette $Graphics 82 162 89 75
    Draw-Briquette $Graphics 159 158 87 76
    foreach ($x in @(77, 157, 238)) {
        Draw-RoundRect $Graphics ($x - 6) 91 12 150 5 (Color-FromHex 'E0B566') `
            (Color-FromHex 'A67536') (Color-FromHex '765334') 2
    }
    Draw-Polygon $Graphics @(43, 239, 275, 239, 263, 258, 55, 258) `
        (Color-FromHex 'D0A16A') (Color-FromHex '8B5D39') (Color-FromHex '654630') 4
    Draw-Line $Graphics 65 261 255 261 (Color-FromHex 'D1A66D') 9
    Draw-Line $Graphics 89 251 89 273 (Color-FromHex '765236') 7
    Draw-Line $Graphics 227 251 227 273 (Color-FromHex '765236') 7
}

function Draw-CargoTruck {
    param([System.Drawing.Graphics]$Graphics, [bool]$Fuel = $false)
    Draw-Shadow $Graphics 160 282 256
    Draw-RoundRect $Graphics 44 117 151 116 17 (Color-FromHex 'B17D4C') `
        (Color-FromHex '765139') (Color-FromHex '4E3B30') 5
    if ($Fuel) {
        Draw-Drum $Graphics 91 151 62 89
        Draw-Drum $Graphics 154 151 62 89
        Draw-Drum $Graphics 124 109 62 83
    }
    else {
        Draw-Briquette $Graphics 56 152 67 58
        Draw-Briquette $Graphics 111 139 71 62
        Draw-Briquette $Graphics 143 178 72 56
    }
    Draw-Polygon $Graphics @(190, 163, 250, 163, 269, 190, 269, 232, 189, 232) `
        (Color-FromHex '788276') (Color-FromHex '394A43') (Color-FromHex '46392F') 5
    Draw-Polygon $Graphics @(202, 172, 240, 172, 253, 192, 202, 192) `
        (Color-FromHex 'E0B876') (Color-FromHex '8A6542') (Color-FromHex '513F32') 3
    Draw-Line $Graphics 193 210 267 210 (Color-FromHex 'B39A72') 4
    Draw-Wheel $Graphics 89 248 25
    Draw-Wheel $Graphics 224 248 25
    Draw-Line $Graphics 50 228 267 228 (Color-FromHex 'D6A461') 5
    Draw-Line $Graphics 58 128 177 128 (Color-FromHex 'D1A06A') 5
}

function Draw-Drum {
    param(
        [System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$TopY, [single]$Width, [single]$Height,
        [bool]$Amber = $false
    )
    $top = if ($Amber) { Color-FromHex 'A77A3E' } else { Color-FromHex '7B6651' }
    $body = if ($Amber) { Color-FromHex '554637' } else { Color-FromHex '394747' }
    $bottom = if ($Amber) { Color-FromHex '332D29' } else { Color-FromHex '273433' }
    $x = $CenterX - $Width / 2
    Fill-Ellipse $Graphics $x ($TopY + $Height - 22) $Width 31 $bottom
    Draw-RectGradient $Graphics $x ($TopY + 16) $Width ($Height - 31) $body $bottom
    Draw-Ellipse $Graphics $x $TopY $Width 34 (Color-FromHex '9A805D')
    Fill-Ellipse $Graphics ($x + 8) ($TopY + 6) ($Width - 16) 20 $top
    Draw-Ellipse $Graphics $x ($TopY + $Height - 22) $Width 31 (Color-FromHex '594637') 4
    foreach ($ratio in @(0.27, 0.72)) {
        $lineY = $TopY + $Height * $ratio
        Draw-Line $Graphics ($x + 2) $lineY ($x + $Width - 2) $lineY (Color-FromHex 'D5AD72') 6
        Draw-Line $Graphics ($x + 4) ($lineY + 5) ($x + $Width - 4) ($lineY + 5) (Color-FromHex '604B38') 3
    }
    Draw-Ellipse $Graphics ($CenterX - 7) ($TopY + 9) 14 9 (Color-FromHex '46382E') 3
    Fill-Ellipse $Graphics ($CenterX - 4) ($TopY + 11) 5 4 (Color-FromHex 'C99C5F')
    Draw-Line $Graphics ($x + 12) ($TopY + 39) ($x + 12) ($TopY + $Height - 40) `
        (Color-FromHex 'B7AA8E' 150) 3
}

function Draw-FuelCan {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 276 124
    Draw-Polygon $Graphics @(100, 103, 119, 89, 190, 89, 214, 110, 220, 251, 199, 273, 105, 273, 91, 255) `
        (Color-FromHex '7C7557') (Color-FromHex '3D483D') (Color-FromHex '46392E') 5
    Draw-RoundRect $Graphics 124 85 71 21 8 (Color-FromHex 'A28655') `
        (Color-FromHex '514A38') (Color-FromHex '47392D') 4
    Draw-RoundRect $Graphics 143 65 33 25 8 (Color-FromHex 'C3A06B') `
        (Color-FromHex '665039') (Color-FromHex '49392D') 4
    Draw-RoundRect $Graphics 110 107 93 23 10 (Color-FromHex 'B5935D') `
        (Color-FromHex '735D3E') (Color-FromHex '49392D') 3
    Draw-RoundRect $Graphics 123 119 67 58 12 (Color-FromHex '39443B') `
        (Color-FromHex '303931') (Color-FromHex '292E2A') 0
    Draw-Line $Graphics 126 202 190 194 (Color-FromHex 'C4A263') 5
    Draw-Line $Graphics 112 235 198 233 (Color-FromHex '4B574A') 5
    Draw-Line $Graphics 119 136 119 250 (Color-FromHex 'C5B286' 180) 4
    Draw-Line $Graphics 199 141 205 249 (Color-FromHex '25332E') 4
    Fill-Ellipse $Graphics 196 111 8 8 (Color-FromHex 'D2B47C')
}

function Draw-FuelShipment {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 280 225
    Draw-Polygon $Graphics @(48, 214, 272, 214, 258, 252, 60, 252) `
        (Color-FromHex 'C69A62') (Color-FromHex '805638') (Color-FromHex '60432F') 4
    Draw-Line $Graphics 68 257 254 257 (Color-FromHex 'D7AB70') 9
    Draw-Line $Graphics 85 251 85 274 (Color-FromHex '765236') 7
    Draw-Line $Graphics 229 251 229 274 (Color-FromHex '765236') 7
    Draw-Drum $Graphics 91 99 72 130 $true
    Draw-Drum $Graphics 160 84 76 145 $true
    Draw-Drum $Graphics 229 106 68 123 $true
    Draw-RoundRect $Graphics 71 139 15 104 6 (Color-FromHex 'E0B96E') `
        (Color-FromHex 'AE783A') (Color-FromHex '725034') 2
    Draw-RoundRect $Graphics 224 143 15 101 6 (Color-FromHex 'E0B96E') `
        (Color-FromHex 'AE783A') (Color-FromHex '725034') 2
}

function Draw-HorizontalTank {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height)
    Draw-RoundRect $Graphics $X $Y $Width $Height ($Height / 2) `
        (Color-FromHex 'A69A7B') (Color-FromHex '56645D') (Color-FromHex '4C4538') 4
    Draw-Ellipse $Graphics $X $Y $Height $Height (Color-FromHex 'D3B978') 3
    Draw-Line $Graphics ($X + $Height * .2) ($Y + $Height * .25) `
        ($X + $Width - $Height * .2) ($Y + $Height * .25) (Color-FromHex 'D8D0AB' 175) 3
    foreach ($ratio in @(0.36, 0.68)) {
        Draw-Line $Graphics ($X + $Width * $ratio) ($Y + 5) ($X + $Width * $ratio) ($Y + $Height - 5) `
            (Color-FromHex '6B624D') 4
    }
    Draw-RoundRect $Graphics ($X + $Width * .47) ($Y - 15) 20 18 5 `
        (Color-FromHex '8C805E') (Color-FromHex '5E5948') (Color-FromHex '493D30') 3
}

function Draw-TankerTrain {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 281 246
    Draw-Line $Graphics 33 280 287 280 (Color-FromHex '8F6C4C') 5
    Draw-Wheel $Graphics 75 264 21
    Draw-Wheel $Graphics 139 264 21
    Draw-Wheel $Graphics 204 264 21
    Draw-Wheel $Graphics 263 264 21
    Draw-HorizontalTank $Graphics 42 139 110 83
    Draw-HorizontalTank $Graphics 161 124 120 98
    Draw-Line $Graphics 45 234 278 234 (Color-FromHex '856140') 6
    Draw-Line $Graphics 85 223 85 244 (Color-FromHex 'A5855A') 5
    Draw-Line $Graphics 117 223 117 244 (Color-FromHex 'A5855A') 5
    Draw-Line $Graphics 204 222 204 244 (Color-FromHex 'A5855A') 5
    Draw-Line $Graphics 237 222 237 244 (Color-FromHex 'A5855A') 5
    Draw-Line $Graphics 151 187 163 187 (Color-FromHex '4D4234') 5
}

function Draw-StorageTank {
    param([System.Drawing.Graphics]$Graphics, [single]$CenterX, [single]$BaseY, [single]$Width, [single]$Height)
    $x = $CenterX - $Width / 2
    Draw-RoundRect $Graphics $x ($BaseY - $Height + 20) $Width ($Height - 20) 22 `
        (Color-FromHex 'B8A77C') (Color-FromHex '68756A') (Color-FromHex '51483A') 4
    Fill-Ellipse $Graphics $x ($BaseY - $Height + 4) $Width 39 (Color-FromHex 'A7956D')
    Draw-Ellipse $Graphics $x ($BaseY - $Height + 4) $Width 39 (Color-FromHex '51483A') 4
    Draw-Line $Graphics ($x + 9) ($BaseY - 27) ($x + $Width - 9) ($BaseY - 27) (Color-FromHex 'D0B67D') 6
    Draw-Line $Graphics ($x + 15) ($BaseY - $Height + 52) ($x + 15) ($BaseY - 31) `
        (Color-FromHex 'DDD0A4' 180) 4
    Draw-Line $Graphics ($x + $Width - 18) ($BaseY - $Height + 55) ($x + $Width - 18) ($BaseY - 33) `
        (Color-FromHex '53604E') 3
    Draw-Line $Graphics ($x + $Width * .64) ($BaseY - $Height + 13) `
        ($x + $Width * .64) ($BaseY - $Height - 11) (Color-FromHex '6C5A3D') 5
    Draw-Line $Graphics ($x + $Width * .59) ($BaseY - $Height - 10) `
        ($x + $Width * .71) ($BaseY - $Height - 10) (Color-FromHex 'B69A62') 5
    foreach ($support in @([single]($x + 23), [single]($x + $Width - 25))) {
        Draw-Line $Graphics $support ($BaseY - 18) $support $BaseY (Color-FromHex '60503A') 7
    }
}

function Draw-FuelDepot {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 282 258
    Draw-Polygon $Graphics @(45, 202, 274, 202, 260, 254, 55, 254) `
        (Color-FromHex '927750') (Color-FromHex '5A4535') (Color-FromHex '49392F') 4
    Draw-StorageTank $Graphics 88 220 70 114
    Draw-StorageTank $Graphics 159 218 79 133
    Draw-StorageTank $Graphics 235 221 67 107
    Draw-RoundRect $Graphics 96 191 130 25 8 (Color-FromHex '9B8257') `
        (Color-FromHex '5E5C47') (Color-FromHex '4D4435') 3
    Draw-Line $Graphics 112 194 112 214 (Color-FromHex 'D7B978') 3
    Draw-Line $Graphics 160 194 160 214 (Color-FromHex 'D7B978') 3
    Draw-Line $Graphics 208 194 208 214 (Color-FromHex 'D7B978') 3
    Draw-Line $Graphics 47 235 73 235 (Color-FromHex 'C6AB73') 7
    Draw-Line $Graphics 46 235 46 188 (Color-FromHex '85724F') 6
    Draw-Line $Graphics 46 188 85 188 (Color-FromHex '85724F') 6
    Draw-Line $Graphics 86 188 86 204 (Color-FromHex '85724F') 6
    Draw-Line $Graphics 228 190 265 190 (Color-FromHex '9E8658') 6
}

function Draw-Cell {
    param([System.Drawing.Graphics]$Graphics, [single]$X, [single]$BaseY, [single]$Width, [single]$Height)
    $y = $BaseY - $Height
    Draw-RoundRect $Graphics $X $y $Width $Height 16 (Color-FromHex 'A5844D') `
        (Color-FromHex '454641') (Color-FromHex '42372D') 4
    Fill-Ellipse $Graphics ($X + $Width * .22) ($y - 10) ($Width * .56) 18 (Color-FromHex 'C6A569')
    Draw-Ellipse $Graphics ($X + $Width * .22) ($y - 10) ($Width * .56) 18 (Color-FromHex '594632') 3
    Draw-Line $Graphics ($X + 8) ($y + 22) ($X + 8) ($BaseY - 18) (Color-FromHex 'D0AD69' 190) 4
    Draw-Line $Graphics ($X + $Width - 8) ($y + 27) ($X + $Width - 8) ($BaseY - 22) `
        (Color-FromHex '343833') 3
    Draw-Line $Graphics ($X + 9) ($BaseY - 20) ($X + $Width - 9) ($BaseY - 20) `
        (Color-FromHex 'B3945A') 4
}

function Draw-BatteryPack {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 280 184
    Draw-Cell $Graphics 75 250 57 123
    Draw-Cell $Graphics 132 241 57 132
    Draw-Cell $Graphics 189 250 57 123
    Draw-RoundRect $Graphics 62 179 193 35 12 (Color-FromHex 'B78E55') `
        (Color-FromHex '705437') (Color-FromHex '4F3E2F') 4
    Draw-Line $Graphics 75 196 243 196 (Color-FromHex 'E3C17B') 4
    foreach ($x in @(88, 158, 228)) {
        Fill-Ellipse $Graphics ($x - 5) 190 10 10 (Color-FromHex '51402E')
    }
}

function Draw-PowerBank {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 276 195
    Draw-RoundRect $Graphics 52 110 216 143 27 (Color-FromHex '737C72') `
        (Color-FromHex '353F3A') (Color-FromHex '443B31') 6
    Draw-RoundRect $Graphics 71 129 176 102 20 (Color-FromHex '54655D') `
        (Color-FromHex '35423E') (Color-FromHex '2D3934') 3
    Draw-Polygon $Graphics @(79, 143, 226, 143, 218, 166, 74, 166) `
        (Color-FromHex 'A6A47D') (Color-FromHex '67694F') (Color-FromHex '000000' 0) 0
    Draw-RoundRect $Graphics 98 181 87 19 7 (Color-FromHex '272F2D') `
        (Color-FromHex '1F2825') (Color-FromHex '242B28') 2
    foreach ($x in @(205, 220, 235)) {
        Fill-Ellipse $Graphics $x 185 8 8 (Color-FromHex 'E3B75E')
        Draw-Ellipse $Graphics $x 185 8 8 (Color-FromHex '5A4A32') 1
    }
    Draw-RoundRect $Graphics 191 215 36 10 4 (Color-FromHex '232D2A') `
        (Color-FromHex '232D2A') (Color-FromHex '232D2A') 0
    Draw-Line $Graphics 82 122 222 122 (Color-FromHex 'AFB497' 180) 3
}

function Draw-BatteryRack {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 282 243
    Draw-RoundRect $Graphics 53 73 214 197 14 (Color-FromHex '778073') `
        (Color-FromHex '424C46') (Color-FromHex '463A30') 5
    Draw-RoundRect $Graphics 68 91 184 158 8 (Color-FromHex '424B45') `
        (Color-FromHex '303A35') (Color-FromHex '2B312D') 3
    foreach ($row in 0..2) {
        $y = 103 + $row * 47
        Draw-RoundRect $Graphics 78 $y 163 38 6 (Color-FromHex '9F8759') `
            (Color-FromHex '5A5D4D') (Color-FromHex '322F2A') 3
        foreach ($col in 0..3) {
            $x = 86 + $col * 39
            Draw-RoundRect $Graphics $x ($y + 6) 29 26 5 (Color-FromHex 'C0A367') `
                (Color-FromHex '596158') (Color-FromHex '40392E') 2
            Fill-Ellipse $Graphics ($x + 8) ($y + 9) 10 6 (Color-FromHex '373A33')
            Draw-Line $Graphics ($x + 8) ($y + 25) ($x + 22) ($y + 25) (Color-FromHex 'D3B36E') 2
        }
    }
    Draw-Line $Graphics 66 258 254 258 (Color-FromHex 'C9AE76') 5
    Draw-RoundRect $Graphics 228 77 25 12 5 (Color-FromHex 'D6B668') `
        (Color-FromHex '967747') (Color-FromHex '4B4033') 2
}

function Draw-PowerStation {
    param([System.Drawing.Graphics]$Graphics)
    Draw-Shadow $Graphics 160 282 263
    Draw-Polygon $Graphics @(38, 129, 158, 72, 280, 129, 267, 155, 48, 155) `
        (Color-FromHex 'B59862') (Color-FromHex '6C684F') (Color-FromHex '493C30') 5
    Draw-RoundRect $Graphics 50 143 220 120 12 (Color-FromHex '7C8473') `
        (Color-FromHex '47544A') (Color-FromHex '453A30') 5
    Draw-RoundRect $Graphics 69 166 75 78 7 (Color-FromHex '454F47') `
        (Color-FromHex '313B35') (Color-FromHex '292F2B') 3
    Draw-RoundRect $Graphics 153 166 98 78 7 (Color-FromHex '49584E') `
        (Color-FromHex '303D35') (Color-FromHex '292F2B') 3
    foreach ($i in 0..2) {
        $y = 175 + $i * 21
        Draw-RoundRect $Graphics 79 $y 55 15 4 (Color-FromHex 'B5A06C') `
            (Color-FromHex '59624F') (Color-FromHex '37382F') 2
        Draw-Line $Graphics 88 $y 88 ($y + 14) (Color-FromHex '5B5945') 2
        Draw-Line $Graphics 99 $y 99 ($y + 14) (Color-FromHex '5B5945') 2
        Draw-Line $Graphics 110 $y 110 ($y + 14) (Color-FromHex '5B5945') 2
    }
    foreach ($i in 0..2) {
        $x = 162 + $i * 27
        Draw-RoundRect $Graphics $x 176 21 57 6 (Color-FromHex 'A28F60') `
            (Color-FromHex '586052') (Color-FromHex '33352E') 2
        Draw-Line $Graphics ($x + 4) 190 ($x + 17) 190 (Color-FromHex 'D1B06C') 2
    }
    Draw-RoundRect $Graphics 221 113 13 40 4 (Color-FromHex '78664A') `
        (Color-FromHex '514A3B') (Color-FromHex '463A2E') 2
    Draw-Line $Graphics 52 253 269 253 (Color-FromHex 'C6A565') 5
    Draw-Line $Graphics 34 266 285 266 (Color-FromHex '846345') 5
}

function Draw-FuelIcon {
    param([System.Drawing.Graphics]$Graphics, [string]$Item, [int]$Size)
    switch ($Item) {
        'coal' {
            switch ($Size) {
                2 { Draw-Shadow $Graphics 160 278 153; Draw-Heap $Graphics 160 235 1.08 $false 5 }
                3 { Draw-Sack $Graphics $false }
                4 { Draw-MiningCart $Graphics $false }
                5 { Draw-RailWagon $Graphics $false }
                6 { Draw-CoalTrain $Graphics $false }
            }
        }
        'coke' {
            switch ($Size) {
                1 {
                    Draw-Shadow $Graphics 160 274 114
                    Draw-Rock $Graphics 160 207 79 $true
                    Draw-Rock $Graphics 94 246 24 $true
                    Draw-Rock $Graphics 220 246 22 $true
                }
                2 { Draw-Shadow $Graphics 160 278 153; Draw-Heap $Graphics 160 235 1.08 $true 6 }
                3 { Draw-Sack $Graphics $true }
                4 { Draw-MiningCart $Graphics $true }
                5 { Draw-RailWagon $Graphics $true }
                6 { Draw-CoalTrain $Graphics $true }
            }
        }
        'fuelBriquette' {
            switch ($Size) {
                1 {
                    Draw-Shadow $Graphics 160 266 125
                    Draw-Briquette $Graphics 81 129 159 111
                }
                2 { Draw-BriquettePack $Graphics }
                3 {
                    Draw-Shadow $Graphics 160 278 174
                    Draw-Crate $Graphics 57 166 206 108 $true $false
                }
                4 {
                    Draw-Shadow $Graphics 160 280 230
                    Draw-Wheel $Graphics 89 251 23
                    Draw-Wheel $Graphics 223 251 23
                    Draw-Polygon $Graphics @(64, 153, 241, 153, 223, 224, 83, 224) `
                        (Color-FromHex 'B88046') (Color-FromHex '69432F') (Color-FromHex '49382F') 5
                    Draw-Briquette $Graphics 76 108 83 69
                    Draw-Briquette $Graphics 150 98 80 75
                    Draw-Briquette $Graphics 116 157 93 67
                    Draw-Line $Graphics 65 153 242 153 (Color-FromHex 'D8A764') 8
                    Draw-Line $Graphics 223 224 263 260 (Color-FromHex '755236') 7
                    Draw-Line $Graphics 223 224 278 250 (Color-FromHex 'B88148') 5
                }
                5 { Draw-Pallet $Graphics $true }
                6 { Draw-CargoTruck $Graphics $false }
            }
        }
        'industrialFuel' {
            switch ($Size) {
                1 { Draw-FuelCan $Graphics }
                2 {
                    Draw-Shadow $Graphics 160 279 131
                    Draw-Drum $Graphics 160 87 120 183 $true
                }
                3 { Draw-FuelShipment $Graphics }
                4 { Draw-TankerTrain $Graphics }
                5 {
                    Draw-Shadow $Graphics 160 282 185
                    Draw-StorageTank $Graphics 160 274 171 228
                    Draw-Line $Graphics 66 274 254 274 (Color-FromHex '8E6C45') 8
                    Draw-Line $Graphics 136 270 136 283 (Color-FromHex 'B89960') 5
                    Draw-Line $Graphics 186 270 186 283 (Color-FromHex 'B89960') 5
                }
                6 { Draw-FuelDepot $Graphics }
            }
        }
        'battery' {
            switch ($Size) {
                1 {
                    Draw-Shadow $Graphics 160 274 104
                    Draw-Cell $Graphics 112 260 96 166
                }
                2 { Draw-BatteryPack $Graphics }
                3 {
                    Draw-Shadow $Graphics 160 279 205
                    Draw-Crate $Graphics 48 176 224 102 $false $true
                }
                4 { Draw-PowerBank $Graphics }
                5 { Draw-BatteryRack $Graphics }
                6 { Draw-PowerStation $Graphics }
            }
        }
    }
}

$created = [System.Collections.Generic.List[string]]::new()
$skipped = [System.Collections.Generic.List[string]]::new()
$items = @('coal', 'coke', 'fuelBriquette', 'industrialFuel', 'battery')

foreach ($item in $items) {
    for ($size = 1; $size -le 6; $size++) {
        $name = "$item-s$size.png"
        $path = Join-Path $OutputDirectory $name
        if (Test-Path -LiteralPath $path) {
            $skipped.Add($name)
            continue
        }
        if ($item -eq 'coal' -and $size -eq 1) {
            if (-not (Test-Path -LiteralPath $ExistingCoalIcon)) {
                throw "The existing Coal icon required for reuse is missing: $ExistingCoalIcon"
            }
            Copy-Item -LiteralPath $ExistingCoalIcon -Destination $path
            $created.Add($name)
            continue
        }

        $bitmap = [System.Drawing.Bitmap]::new(
            $CanvasSize, $CanvasSize, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
        )
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $graphics.Clear([System.Drawing.Color]::Transparent)
        try {
            Draw-FuelIcon $graphics $item $size
            $bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        }
        finally {
            $graphics.Dispose()
            $bitmap.Dispose()
        }
        $created.Add($name)
    }
}

Write-Output ("Created {0} icon(s); left {1} existing icon(s) untouched." -f $created.Count, $skipped.Count)
$created | ForEach-Object { Write-Output "CREATED $_" }
$skipped | ForEach-Object { Write-Output "KEPT $_" }
