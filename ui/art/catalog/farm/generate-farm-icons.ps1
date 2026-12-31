$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$script:canvas = [System.Drawing.Bitmap]::new(
    320,
    320,
    [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
)
$script:graphics = [System.Drawing.Graphics]::FromImage($script:canvas)
$script:graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$script:graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$script:graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
$script:graphics.Clear([System.Drawing.Color]::Transparent)

function Get-Color([string]$Hex, [int]$Alpha = 255) {
    $base = [System.Drawing.ColorTranslator]::FromHtml($Hex)
    return [System.Drawing.Color]::FromArgb($Alpha, $base.R, $base.G, $base.B)
}

function Fill-Ellipse([single]$X, [single]$Y, [single]$Width, [single]$Height, [string]$Fill, [int]$Alpha = 255) {
    $brush = [System.Drawing.SolidBrush]::new((Get-Color $Fill $Alpha))
    $script:graphics.FillEllipse($brush, $X, $Y, $Width, $Height)
    $brush.Dispose()
}

function Draw-Ellipse([single]$X, [single]$Y, [single]$Width, [single]$Height, [string]$Fill, [string]$Edge = '#8B4E2C', [single]$Weight = 4) {
    Fill-Ellipse $X $Y $Width $Height $Fill
    $pen = [System.Drawing.Pen]::new((Get-Color $Edge), $Weight)
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $script:graphics.DrawEllipse($pen, $X, $Y, $Width, $Height)
    $pen.Dispose()
}

function Draw-Line([single]$X1, [single]$Y1, [single]$X2, [single]$Y2, [string]$Color, [single]$Weight = 4) {
    $pen = [System.Drawing.Pen]::new((Get-Color $Color), $Weight)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $script:graphics.DrawLine($pen, $X1, $Y1, $X2, $Y2)
    $pen.Dispose()
}

function Draw-Polygon([single[]]$Coordinates, [string]$Fill, [string]$Edge = '#8B4E2C', [single]$Weight = 4) {
    $points = @()
    for ($i = 0; $i -lt $Coordinates.Count; $i += 2) {
        $points += [System.Drawing.PointF]::new($Coordinates[$i], $Coordinates[$i + 1])
    }
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddPolygon([System.Drawing.PointF[]]$points)
    $brush = [System.Drawing.SolidBrush]::new((Get-Color $Fill))
    $script:graphics.FillPath($brush, $path)
    $pen = [System.Drawing.Pen]::new((Get-Color $Edge), $Weight)
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $script:graphics.DrawPath($pen, $path)
    $brush.Dispose()
    $pen.Dispose()
    $path.Dispose()
}

function Draw-RoundRect([single]$X, [single]$Y, [single]$Width, [single]$Height, [string]$Fill, [string]$Edge = '#8B4E2C', [single]$Weight = 4, [single]$Radius = 16) {
    $r = [Math]::Min($Radius, [Math]::Min($Width, $Height) / 2)
    $d = $r * 2
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($X, $Y, $d, $d, 180, 90)
    $path.AddArc($X + $Width - $d, $Y, $d, $d, 270, 90)
    $path.AddArc($X + $Width - $d, $Y + $Height - $d, $d, $d, 0, 90)
    $path.AddArc($X, $Y + $Height - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    $brush = [System.Drawing.SolidBrush]::new((Get-Color $Fill))
    $script:graphics.FillPath($brush, $path)
    $pen = [System.Drawing.Pen]::new((Get-Color $Edge), $Weight)
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $script:graphics.DrawPath($pen, $path)
    $brush.Dispose()
    $pen.Dispose()
    $path.Dispose()
}

function Draw-Shadow([single]$CenterX = 160, [single]$Y = 277, [single]$Width = 160) {
    Fill-Ellipse ($CenterX - $Width / 2) $Y $Width 22 '#784526' 24
    Fill-Ellipse ($CenterX - $Width * 0.32) ($Y - 2) ($Width * 0.64) 12 '#784526' 19
}

function Draw-WheatSheaf([single]$X, [single]$Y, [single]$Scale = 1) {
    $gold = '#E6A82E'
    $light = '#FFD767'
    $edge = '#A75D20'
    for ($i = -2; $i -le 2; $i++) {
        $rootX = $X + ($i * 5 * $Scale)
        $headX = $X + ($i * 10 * $Scale)
        Draw-Line $rootX ($Y + 92 * $Scale) $headX ($Y + (14 + [Math]::Abs($i) * 7) * $Scale) $edge (2.5 * $Scale)
    }
    for ($row = 0; $row -lt 4; $row++) {
        $yy = $Y + (21 + $row * 16) * $Scale
        $spread = (10 + $row * 3) * $Scale
        foreach ($side in @(-1, 1)) {
            $xx = $X + $side * $spread
            Draw-Ellipse ($xx - 8 * $Scale) ($yy - 7 * $Scale) (18 * $Scale) (12 * $Scale) $gold $edge (2.2 * $Scale)
            Draw-Line ($xx - 4 * $Scale) ($yy - 4 * $Scale) ($xx + 1 * $Scale) ($yy - 5 * $Scale) $light (2 * $Scale)
        }
    }
    Draw-Ellipse ($X - 8 * $Scale) ($Y + 5 * $Scale) (16 * $Scale) (25 * $Scale) $light $edge (2.3 * $Scale)
    for ($i = -2; $i -le 2; $i++) {
        Draw-Line ($X + $i * 5 * $Scale) ($Y + 56 * $Scale) ($X + $i * 4 * $Scale) ($Y + 91 * $Scale) '#D69A30' (1.8 * $Scale)
    }
}

function Draw-Tie([single]$X, [single]$Y, [single]$Scale = 1) {
    Draw-RoundRect ($X - 20 * $Scale) $Y (40 * $Scale) (11 * $Scale) '#D94E35' '#963D2D' (2.5 * $Scale) (4 * $Scale)
    Draw-Polygon @(
        $X, ($Y + 8 * $Scale),
        ($X - 25 * $Scale), ($Y + 24 * $Scale),
        ($X - 21 * $Scale), ($Y + 10 * $Scale)
    ) '#E96845' '#963D2D' (2 * $Scale)
    Draw-Polygon @(
        $X, ($Y + 8 * $Scale),
        ($X + 25 * $Scale), ($Y + 24 * $Scale),
        ($X + 20 * $Scale), ($Y + 10 * $Scale)
    ) '#C94432' '#963D2D' (2 * $Scale)
}

function Draw-Sack([single]$X, [single]$Y, [single]$Width = 82, [single]$Height = 104, [switch]$SmallPatch) {
    $cx = $X + $Width / 2
    Draw-Polygon @(
        ($X + 17), ($Y + 18),
        ($X + 30), ($Y + 7),
        ($X + $Width - 30), ($Y + 7),
        ($X + $Width - 17), ($Y + 18),
        ($X + $Width - 5), ($Y + $Height - 15),
        ($X + $Width - 12), ($Y + $Height - 4),
        ($X + 8), ($Y + $Height - 4),
        ($X + 2), ($Y + $Height - 17)
    ) '#EED7A5' '#87512F' 4
    Draw-Polygon @(
        ($X + $Width * 0.62), ($Y + 13),
        ($X + $Width - 17), ($Y + 20),
        ($X + $Width - 7), ($Y + $Height - 18),
        ($X + $Width - 15), ($Y + $Height - 7),
        ($X + $Width * 0.6), ($Y + $Height - 7)
    ) '#D2A76E' '#A67545' 1.8
    Draw-RoundRect ($cx - 19) ($Y + 1) 38 18 '#F5E5C1' '#87512F' 3 6
    Draw-Line ($X + 16) ($Y + 28) ($X + 22) ($Y + $Height - 27) '#FFF1CF' 5
    Draw-Line ($X + 8) ($Y + $Height - 17) ($X + $Width - 13) ($Y + $Height - 17) '#B98755' 2
    if ($SmallPatch) {
        Draw-RoundRect ($X + $Width * 0.35) ($Y + $Height * 0.43) ($Width * 0.32) ($Height * 0.22) '#4E88A3' '#375F72' 3 7
        Draw-Line ($X + $Width * 0.51) ($Y + $Height * 0.61) ($X + $Width * 0.51) ($Y + $Height * 0.48) '#F7DB83' 3
        Draw-Line ($X + $Width * 0.51) ($Y + $Height * 0.55) ($X + $Width * 0.43) ($Y + $Height * 0.5) '#F7DB83' 2.5
        Draw-Line ($X + $Width * 0.51) ($Y + $Height * 0.55) ($X + $Width * 0.59) ($Y + $Height * 0.49) '#F7DB83' 2.5
    }
}

function Draw-Crate([single]$X, [single]$Y, [single]$Width = 130, [single]$Height = 90) {
    Draw-Polygon @(
        $X, ($Y + 16),
        ($X + 18), $Y,
        ($X + $Width - 14), $Y,
        ($X + $Width), ($Y + 16),
        ($X + $Width - 8), ($Y + $Height - 2),
        ($X + 9), ($Y + $Height - 2)
    ) '#C78643' '#754529' 4
    Draw-Polygon @(
        ($X + 8), ($Y + 17),
        ($X + $Width - 9), ($Y + 17),
        ($X + $Width - 15), ($Y + 35),
        ($X + 14), ($Y + 35)
    ) '#E1AE68' '#9B6238' 2
    Draw-Line ($X + 17) ($Y + 44) ($X + 17) ($Y + $Height - 12) '#E9B970' 7
    Draw-Line ($X + $Width * 0.42) ($Y + 40) ($X + $Width * 0.42) ($Y + $Height - 12) '#A76B3E' 5
    Draw-Line ($X + $Width - 18) ($Y + 42) ($X + $Width - 18) ($Y + $Height - 12) '#E9B970' 7
    Draw-Line ($X + 11) ($Y + $Height - 14) ($X + $Width - 13) ($Y + $Height - 14) '#A76B3E' 3
}

function Draw-Loaf([single]$X, [single]$Y, [single]$Width = 94, [single]$Height = 58, [switch]$Iced) {
    $base = if ($Iced) { '#B6632E' } else { '#B9541F' }
    Draw-Ellipse $X ($Y + 7) $Width ($Height - 5) $base '#84401E' 4
    Draw-Ellipse ($X + 5) $Y ($Width - 10) ($Height - 14) '#E99A35' '#9C4B20' 3
    Draw-Ellipse ($X + 13) ($Y + 5) ($Width - 28) ($Height * 0.45) '#FFC65A' '#E49B34' 1.5
    Draw-Line ($X + 24) ($Y + 12) ($X + 32) ($Y + 28) '#FFF0AE' 4
    Draw-Line ($X + $Width * 0.48) ($Y + 7) ($X + $Width * 0.57) ($Y + 24) '#FFF0AE' 4
    Draw-Line ($X + $Width * 0.73) ($Y + 9) ($X + $Width * 0.81) ($Y + 25) '#FFF0AE' 4
    Fill-Ellipse ($X + 14) ($Y + 34) 5 4 '#823F22'
    Fill-Ellipse ($X + $Width - 22) ($Y + 35) 5 4 '#823F22'
    if ($Iced) {
        Draw-Line ($X + 25) ($Y + 12) ($X + 35) ($Y + 23) '#FFF3D1' 4
        Fill-Ellipse ($X + $Width * 0.63) ($Y + 4) 10 10 '#C74331' '#943B2D' 2
    }
}

function Draw-Sweetbread([single]$X, [single]$Y, [single]$Width = 96, [single]$Height = 62) {
    Draw-Ellipse $X ($Y + 9) $Width ($Height - 9) '#A84B25' '#78391E' 4
    Draw-Ellipse ($X + 4) $Y ($Width - 8) ($Height - 16) '#E7A449' '#9C4F24' 3
    Draw-Polygon @(
        ($X + $Width * 0.18), ($Y + $Height * 0.55),
        ($X + $Width * 0.27), ($Y + $Height * 0.2),
        ($X + $Width * 0.4), ($Y + $Height * 0.48),
        ($X + $Width * 0.52), ($Y + $Height * 0.15),
        ($X + $Width * 0.64), ($Y + $Height * 0.49),
        ($X + $Width * 0.77), ($Y + $Height * 0.22),
        ($X + $Width * 0.84), ($Y + $Height * 0.57)
    ) '#F5D99A' '#C48A45' 2
    Draw-Line ($X + 17) ($Y + 13) ($X + 31) ($Y + 27) '#FFE9B7' 3
    foreach ($dot in @(@(0.34, 0.31), @(0.57, 0.36), @(0.73, 0.29))) {
        Fill-Ellipse ($X + $Width * $dot[0]) ($Y + $Height * $dot[1]) 7 7 '#7D3E27'
    }
}

function Draw-Pastry([single]$X, [single]$Y, [single]$Scale = 1) {
    Draw-Polygon @(
        ($X + 8 * $Scale), ($Y + 55 * $Scale),
        ($X + 15 * $Scale), ($Y + 17 * $Scale),
        ($X + 39 * $Scale), ($Y + 5 * $Scale),
        ($X + 63 * $Scale), ($Y + 18 * $Scale),
        ($X + 72 * $Scale), ($Y + 55 * $Scale),
        ($X + 54 * $Scale), ($Y + 68 * $Scale),
        ($X + 27 * $Scale), ($Y + 68 * $Scale)
    ) '#D87831' '#91471F' (3 * $Scale)
    Draw-Ellipse ($X + 20 * $Scale) ($Y + 15 * $Scale) (40 * $Scale) (37 * $Scale) '#F2B44B' '#A95B27' (2.5 * $Scale)
    Fill-Ellipse ($X + 30 * $Scale) ($Y + 24 * $Scale) (20 * $Scale) (18 * $Scale) '#E7D7B3'
    Fill-Ellipse ($X + 33 * $Scale) ($Y + 26 * $Scale) (14 * $Scale) (12 * $Scale) '#9B4C28'
    Draw-Line ($X + 25 * $Scale) ($Y + 18 * $Scale) ($X + 37 * $Scale) ($Y + 10 * $Scale) '#FFE39A' (3 * $Scale)
}

function Draw-Basket([single]$X, [single]$Y, [single]$Width = 150, [single]$Height = 90, [string]$Contents = 'bread') {
    $rimY = $Y + 24
    $itemCount = [Math]::Max(2, [Math]::Floor($Width / 43))
    for ($i = 0; $i -lt $itemCount; $i++) {
        $ix = $X + 13 + $i * (($Width - 39) / [Math]::Max(1, ($itemCount - 1)))
        if ($Contents -eq 'sweet') { Draw-Sweetbread $ix ($Y - 3) 40 34 }
        else { Draw-Loaf $ix ($Y + 2) 42 32 }
    }
    Draw-Polygon @(
        ($X + 8), $rimY,
        ($X + $Width - 8), $rimY,
        ($X + $Width - 22), ($Y + $Height - 4),
        ($X + 22), ($Y + $Height - 4)
    ) '#C98242' '#754529' 4
    for ($i = 1; $i -le 4; $i++) {
        Draw-Line ($X + 17 + $i * 4) ($rimY + 8) ($X + 25 + $i * 4) ($Y + $Height - 12) '#E5AE6B' 3
    }
    Draw-Ellipse $X ($rimY - 7) $Width 22 '#E0A35A' '#754529' 4
    Draw-Ellipse ($X + 10) ($rimY - 4) ($Width - 20) 14 '#F3CB82' '#A56A3F' 2
}

function Draw-Wheels([single]$X, [single]$Y, [single]$Radius = 18) {
    foreach ($cx in @($X, ($X + 100))) {
        Draw-Ellipse ($cx - $Radius) ($Y - $Radius) ($Radius * 2) ($Radius * 2) '#70452F' '#593522' 4
        Draw-Ellipse ($cx - $Radius * 0.44) ($Y - $Radius * 0.44) ($Radius * 0.88) ($Radius * 0.88) '#E0A55E' '#8A5632' 2
        Draw-Line $cx ($Y - $Radius * 0.65) $cx ($Y + $Radius * 0.65) '#9B693D' 2
        Draw-Line ($cx - $Radius * 0.65) $Y ($cx + $Radius * 0.65) $Y '#9B693D' 2
    }
}

function Draw-CartBase([single]$X, [single]$Y, [single]$Width = 128, [single]$Height = 62) {
    Draw-Polygon @(
        $X, ($Y + 8),
        ($X + $Width - 13), ($Y + 8),
        ($X + $Width), ($Y + $Height - 7),
        ($X + 11), ($Y + $Height - 7)
    ) '#B9783E' '#70452C' 4
    Draw-Line ($X + $Width * 0.28) ($Y + 15) ($X + $Width * 0.32) ($Y + $Height - 13) '#E1A45B' 4
    Draw-Line ($X + $Width * 0.7) ($Y + 15) ($X + $Width * 0.67) ($Y + $Height - 13) '#E1A45B' 4
    Draw-Wheels ($X + 22) ($Y + $Height + 9) 15
    Draw-Line ($X + $Width - 2) ($Y + 17) ($X + $Width + 18) ($Y - 21) '#70452C' 6
    Draw-Line ($X + $Width + 18) ($Y - 21) ($X + $Width + 35) ($Y - 21) '#70452C' 6
}

function Draw-CartShelf([single]$X, [single]$Y, [single]$Width = 128) {
    Draw-Polygon @(
        $X, ($Y + 5),
        ($X + $Width - 10), ($Y + 5),
        ($X + $Width), ($Y + 18),
        ($X + 8), ($Y + 18)
    ) '#E0AB62' '#70452C' 4
    Draw-Line ($X + 12) ($Y + 10) ($X + $Width - 15) ($Y + 10) '#F2D090' 3
}

function Draw-Cake([single]$X, [single]$Y, [single]$Width = 92, [single]$Height = 76) {
    Draw-Ellipse $X ($Y + $Height * 0.57) $Width ($Height * 0.38) '#B65C28' '#82401F' 4
    Draw-RoundRect ($X + 4) ($Y + $Height * 0.25) ($Width - 8) ($Height * 0.49) '#E7A746' '#9C4D24' 3 16
    Draw-Ellipse ($X + 3) ($Y + $Height * 0.13) ($Width - 6) ($Height * 0.3) '#FFE7B0' '#B16A36' 3
    for ($i = 1; $i -le 3; $i++) {
        Draw-Line ($X + 8 + $i * 18) ($Y + $Height * 0.48) ($X + 12 + $i * 18) ($Y + $Height * 0.58) '#FFF0CE' 3
    }
    Draw-Ellipse ($X + $Width * 0.49) ($Y + $Height * 0.08) 18 18 '#C83F37' '#91352E' 2
    Fill-Ellipse ($X + $Width * 0.55) ($Y + $Height * 0.1) 5 5 '#FFE4A1'
}

function Draw-Box([single]$X, [single]$Y, [single]$Width = 120, [single]$Height = 90, [string]$Color = '#E5D2AF') {
    Draw-Polygon @(
        ($X + 4), ($Y + 18),
        ($X + 18), $Y,
        ($X + $Width - 18), $Y,
        ($X + $Width - 4), ($Y + 18),
        ($X + $Width - 7), ($Y + $Height - 4),
        ($X + 7), ($Y + $Height - 4)
    ) $Color '#825338' 4
    Draw-Polygon @(
        ($X + 4), ($Y + 18),
        ($X + $Width / 2), ($Y + 31),
        ($X + $Width - 4), ($Y + 18),
        ($X + $Width - 18), ($Y + 3),
        ($X + 18), ($Y + 3)
    ) '#F4E3C5' '#A27A52' 3
    Draw-Line ($X + $Width / 2) ($Y + 31) ($X + $Width / 2) ($Y + $Height - 8) '#BD9B6F' 2
    Draw-Line ($X + 13) ($Y + $Height - 11) ($X + $Width - 13) ($Y + $Height - 11) '#C7A77B' 2
}

function Draw-DisplayCase([single]$X, [single]$Y, [single]$Width = 170, [single]$Height = 130, [string]$Kind = 'bread') {
    Draw-RoundRect $X ($Y + 24) $Width ($Height - 20) '#B9783F' '#70452C' 4 14
    Draw-RoundRect ($X + 8) ($Y + 3) ($Width - 16) ($Height * 0.66) '#D9F0E7' '#8B6848' 4 14
    Fill-Ellipse ($X + 20) ($Y + 12) ($Width * 0.3) 13 '#FFFFFF' 105
    Draw-Line ($X + 14) ($Y + 28) ($X + 14) ($Y + $Height * 0.58) '#FFF9E5' 4
    Draw-Line ($X + $Width - 18) ($Y + 29) ($X + $Width - 18) ($Y + $Height * 0.58) '#A7C6B3' 3
    Draw-Line ($X + 8) ($Y + $Height * 0.55) ($X + $Width - 8) ($Y + $Height * 0.55) '#8C6443' 5
    Draw-Line ($X + 12) ($Y + $Height * 0.78) ($X + $Width - 12) ($Y + $Height * 0.78) '#E7B471' 5
    if ($Kind -eq 'cake') {
        Draw-Cake ($X + 16) ($Y + 25) 43 40
        Draw-Cake ($X + 76) ($Y + 22) 45 42
        Draw-Cake ($X + 137) ($Y + 25) 43 40
        Draw-Cake ($X + 48) ($Y + 73) 43 39
        Draw-Cake ($X + 111) ($Y + 73) 43 39
    } elseif ($Kind -eq 'pastry') {
        foreach ($offset in @(14, 58, 102, 146)) { Draw-Pastry ($X + $offset) ($Y + 25) 0.52 }
        foreach ($offset in @(36, 80, 124, 154)) { Draw-Pastry ($X + $offset) ($Y + 73) 0.43 }
    } elseif ($Kind -eq 'sweet') {
        Draw-Sweetbread ($X + 14) ($Y + 27) 58 45
        Draw-Sweetbread ($X + 80) ($Y + 27) 58 45
        Draw-Sweetbread ($X + 146) ($Y + 27) 58 45
        Draw-Sweetbread ($X + 47) ($Y + 75) 58 43
        Draw-Sweetbread ($X + 113) ($Y + 75) 58 43
    } else {
        Draw-Loaf ($X + 11) ($Y + 28) 57 39
        Draw-Loaf ($X + 79) ($Y + 24) 60 41
        Draw-Loaf ($X + 147) ($Y + 28) 57 39
        Draw-Loaf ($X + 40) ($Y + 73) 56 37
        Draw-Loaf ($X + 112) ($Y + 73) 56 37
        Draw-Loaf ($X + 164) ($Y + 73) 47 35
    }
    Draw-Line ($X + 21) ($Y + $Height - 12) ($X + $Width - 21) ($Y + $Height - 12) '#754B31' 3
}

function Draw-TrainCar {
    Draw-Polygon @(78, 171, 82, 130, 102, 102, 124, 119, 147, 91, 174, 116, 196, 124, 199, 171) '#E9B94F' '#A65A27' 4
    Draw-Line 94 132 108 115 '#F9D877' 4
    Draw-Line 125 135 147 106 '#F9D877' 4
    Draw-Line 160 129 176 122 '#F9D877' 4
    Fill-Ellipse 111 126 11 8 '#FFD969'
    Fill-Ellipse 154 143 12 8 '#FFD969'
    Fill-Ellipse 176 132 10 7 '#FFD969'
    Draw-Polygon @(49, 180, 272, 180, 258, 240, 67, 240) '#B96C35' '#70432B' 5
    Draw-Polygon @(61, 180, 77, 146, 247, 146, 265, 180) '#E3B76E' '#865532' 4
    Draw-RoundRect 84 127 119 56 '#D99A45' '#80502F' 4 12
    Draw-Line 147 133 147 178 '#F4CC7E' 5
    Draw-Line 89 167 213 167 '#A46635' 3
    Draw-Wheels 95 253 20
    Draw-Ellipse 195 233 40 40 '#70452F' '#593522' 4
    Draw-Ellipse 207 245 16 16 '#E0A55E' '#8A5632' 2
    Draw-Line 65 226 253 226 '#E1A45B' 4
    Draw-RoundRect 222 130 40 44 '#557A69' '#385747' 4 9
    Draw-RoundRect 230 139 18 17 '#E8F0D8' '#385747' 2 4
    Draw-Polygon @(229, 130, 244, 115, 257, 130) '#B84C36' '#7B3C2E' 3
}

function Draw-Icon([string]$Item, [int]$Size) {
    Draw-Shadow 160 278 168
    switch ($Item) {
        'grain' {
            switch ($Size) {
                2 {
                    Draw-WheatSheaf 76 78 0.86
                    Draw-WheatSheaf 118 52 0.9
                    Draw-WheatSheaf 160 78 0.94
                    Draw-WheatSheaf 202 52 0.9
                    Draw-WheatSheaf 244 78 0.86
                    Draw-Tie 160 163 1.15
                }
                3 {
                    Draw-RoundRect 66 122 188 130 '#D7A14D' '#8A512D' 5 52
                    Draw-Ellipse 68 122 42 130 '#EBC376' '#8A512D' 4
                    for ($i = 0; $i -lt 7; $i++) {
                        Draw-Line (83 + $i * 24) 143 (80 + $i * 24) 226 '#B87B35' 3
                    }
                    Draw-Line 78 173 243 173 '#A7522E' 8
                    Draw-Line 78 203 243 203 '#A7522E' 8
                    Draw-Line 159 174 158 202 '#F3D291' 3
                }
                4 {
                    Draw-CartBase 70 199 180 55
                    Draw-CartShelf 70 184 180
                    Draw-WheatSheaf 93 99 0.67
                    Draw-WheatSheaf 132 83 0.7
                    Draw-WheatSheaf 171 74 0.72
                    Draw-WheatSheaf 210 83 0.7
                    Draw-WheatSheaf 247 99 0.67
                }
                5 {
                    Draw-Polygon @(63, 155, 257, 155, 246, 232, 74, 232) '#A86C3A' '#70432B' 5
                    Draw-RoundRect 76 117 76 70 '#D7A14D' '#8A512D' 4 24
                    Draw-RoundRect 157 105 85 81 '#E4B967' '#8A512D' 4 26
                    for ($i = 0; $i -lt 5; $i++) {
                        Draw-Line (86 + $i * 13) 133 (85 + $i * 13) 173 '#B77B36' 2
                        Draw-Line (168 + $i * 13) 121 (166 + $i * 13) 169 '#C18A43' 2
                    }
                    Draw-Line 110 117 109 187 '#A65D30' 6
                    Draw-Line 196 105 195 186 '#A65D30' 6
                    Draw-Line 70 171 251 171 '#F0D093' 4
                    Draw-Wheels 102 244 18
                }
                6 { Draw-TrainCar }
            }
        }
        'flour' {
            switch ($Size) {
                2 {
                    Draw-Sack 70 121 77 105 -SmallPatch
                    Draw-Sack 126 81 83 145 -SmallPatch
                    Draw-Sack 185 122 72 102 -SmallPatch
                }
                3 {
                    Draw-Sack 73 87 58 100 -SmallPatch
                    Draw-Sack 130 73 58 114 -SmallPatch
                    Draw-Sack 187 88 58 99 -SmallPatch
                    Draw-Sack 103 146 55 74
                    Draw-Sack 164 148 55 72
                    Draw-Crate 58 181 204 82
                }
                4 {
                    Draw-CartBase 70 203 180 52
                    Draw-CartShelf 70 185 180
                    Draw-Sack 82 133 48 73 -SmallPatch
                    Draw-Sack 128 126 50 79 -SmallPatch
                    Draw-Sack 176 129 49 76 -SmallPatch
                    Draw-Sack 222 135 48 70 -SmallPatch
                    Draw-Sack 117 86 55 76
                    Draw-Sack 170 84 57 78
                }
                5 {
                    Draw-Polygon @(76, 222, 244, 222, 234, 245, 86, 245) '#B77841' '#74472C' 4
                    Draw-Line 88 236 229 236 '#E6B77D' 4
                    Draw-Sack 70 143 49 75
                    Draw-Sack 118 140 49 78 -SmallPatch
                    Draw-Sack 166 141 49 77
                    Draw-Sack 214 143 46 74
                    Draw-Sack 93 82 56 79 -SmallPatch
                    Draw-Sack 148 78 57 83
                    Draw-Sack 202 83 55 79 -SmallPatch
                }
                6 {
                    Draw-Crate 55 151 128 94
                    Draw-Crate 164 130 110 115
                    Draw-Sack 75 79 54 77
                    Draw-Sack 132 76 55 80
                    Draw-Sack 190 78 60 80
                    Draw-Sack 98 157 55 71
                    Draw-Sack 158 153 54 76
                }
            }
        }
        'bread' {
            switch ($Size) {
                2 {
                    Draw-Basket 65 148 190 108 'bread'
                    Draw-Loaf 93 119 61 43
                    Draw-Loaf 160 116 68 47
                }
                3 {
                    Draw-Loaf 69 111 54 39
                    Draw-Loaf 130 104 60 42
                    Draw-Loaf 197 111 54 39
                    Draw-Loaf 99 148 59 39
                    Draw-Loaf 166 146 59 40
                    Draw-Crate 60 177 200 82
                }
                4 {
                    Draw-CartBase 70 202 180 54
                    Draw-CartShelf 70 185 180
                    Draw-Loaf 74 150 55 39
                    Draw-Loaf 125 141 60 42
                    Draw-Loaf 179 140 62 42
                    Draw-Loaf 225 151 55 39
                    Draw-Loaf 131 101 68 45
                }
                5 {
                    Draw-RoundRect 50 60 220 188 '#B77840' '#71452C' 5 12
                    for ($row = 0; $row -lt 3; $row++) {
                        $yy = 107 + $row * 47
                        Draw-Line 61 $yy 259 $yy '#784B30' 6
                        Draw-Loaf 65 ($yy - 38) 55 37
                        Draw-Loaf 132 ($yy - 38) 58 38
                        Draw-Loaf 202 ($yy - 38) 53 37
                    }
                    Draw-Line 61 253 259 253 '#70452C' 5
                }
                6 { Draw-DisplayCase 58 65 204 184 'bread' }
            }
        }
        'cake' {
            switch ($Size) {
                2 {
                    Draw-Box 60 115 200 137
                    Draw-Cake 118 119 88 77
                    Draw-Line 158 97 158 115 '#B98D5A' 3
                }
                3 {
                    Draw-DisplayCase 60 70 200 175 'cake'
                    Draw-RoundRect 128 120 64 7 '#A8794E' '#805A3D' 1 3
                }
                4 {
                    Draw-CartBase 70 202 180 54
                    Draw-CartShelf 70 185 180
                    Draw-Cake 77 132 55 48
                    Draw-Cake 132 112 62 52
                    Draw-Cake 193 132 55 48
                }
                5 {
                    Draw-Ellipse 88 235 144 25 '#B77B43' '#79502F' 4
                    Draw-Line 157 141 157 239 '#95633A' 7
                    Draw-Ellipse 105 174 107 22 '#D69A55' '#80512F' 4
                    Draw-Cake 111 124 94 61
                    Draw-Cake 125 82 66 51
                    Draw-Cake 130 49 56 43
                }
                6 {
                    Draw-RoundRect 50 215 220 42 '#B9783F' '#70452C' 5 11
                    Draw-DisplayCase 50 62 220 180 'cake'
                    Draw-Line 55 200 265 200 '#E5B879' 5
                }
            }
        }
        'pastry' {
            switch ($Size) {
                1 {
                    Draw-Pastry 94 100 1.78
                }
                2 {
                    Draw-Box 60 135 200 113
                    Draw-Pastry 76 109 0.7
                    Draw-Pastry 130 98 0.78
                    Draw-Pastry 187 109 0.7
                    Draw-Pastry 101 146 0.56
                    Draw-Pastry 164 144 0.56
                    Draw-Line 65 166 255 166 '#B28C61' 3
                }
                3 {
                    Draw-Pastry 68 118 0.72
                    Draw-Pastry 121 106 0.78
                    Draw-Pastry 176 116 0.74
                    Draw-Pastry 100 147 0.6
                    Draw-Pastry 167 145 0.6
                    Draw-Crate 60 179 200 84
                }
                4 {
                    Draw-CartBase 70 202 180 54
                    Draw-CartShelf 70 185 180
                    Draw-Pastry 74 116 0.63
                    Draw-Pastry 129 106 0.7
                    Draw-Pastry 185 116 0.63
                    Draw-Pastry 94 151 0.55
                    Draw-Pastry 154 145 0.58
                    Draw-Pastry 211 151 0.53
                    Draw-RoundRect 82 101 155 16 '#E7D3B4' '#88613F' 3 5
                }
                5 {
                    Draw-Polygon @(54, 207, 266, 207, 248, 244, 72, 244) '#C88748' '#74472C' 4
                    Draw-RoundRect 54 177 212 34 '#E6C58E' '#916039' 4 9
                    Draw-Pastry 60 113 0.62
                    Draw-Pastry 106 104 0.66
                    Draw-Pastry 152 108 0.64
                    Draw-Pastry 199 104 0.66
                    Draw-Pastry 242 114 0.6
                    Draw-Pastry 82 148 0.55
                    Draw-Pastry 132 143 0.59
                    Draw-Pastry 184 146 0.56
                    Draw-Pastry 230 148 0.53
                }
                6 { Draw-DisplayCase 50 62 220 180 'pastry' }
            }
        }
        'sweetbread' {
            switch ($Size) {
                1 {
                    Draw-Sweetbread 64 103 192 126
                    Draw-Ellipse 149 130 13 13 '#B94435' '#8A352B' 2
                    Draw-Ellipse 174 129 13 13 '#B94435' '#8A352B' 2
                }
                2 {
                    Draw-Basket 66 148 188 108 'sweet'
                    Draw-Sweetbread 90 108 69 52
                    Draw-Sweetbread 153 103 77 56
                }
                3 {
                    Draw-Sweetbread 68 112 62 45
                    Draw-Sweetbread 129 103 70 50
                    Draw-Sweetbread 193 112 62 45
                    Draw-Sweetbread 95 146 67 45
                    Draw-Sweetbread 166 145 67 45
                    Draw-Crate 60 180 200 80
                }
                4 {
                    Draw-CartBase 70 202 180 54
                    Draw-CartShelf 70 185 180
                    Draw-Sweetbread 72 137 61 46
                    Draw-Sweetbread 129 126 67 49
                    Draw-Sweetbread 191 137 61 46
                    Draw-Sweetbread 104 92 67 48
                    Draw-Sweetbread 168 91 67 48
                }
                5 {
                    Draw-Polygon @(54, 210, 266, 210, 248, 244, 72, 244) '#C88748' '#74472C' 4
                    Draw-RoundRect 54 179 212 35 '#E6C58E' '#916039' 4 9
                    Draw-Sweetbread 60 130 65 48
                    Draw-Sweetbread 120 116 72 54
                    Draw-Sweetbread 190 130 65 48
                    Draw-Sweetbread 82 166 68 42
                    Draw-Sweetbread 152 162 70 44
                }
                6 { Draw-DisplayCase 50 62 220 180 'sweet' }
            }
        }
    }
}

$items = @{
    grain = @(2, 3, 4, 5, 6)
    flour = @(2, 3, 4, 5, 6)
    bread = @(2, 3, 4, 5, 6)
    cake = @(2, 3, 4, 5, 6)
    pastry = @(1, 2, 3, 4, 5, 6)
    sweetbread = @(1, 2, 3, 4, 5, 6)
}

$written = [System.Collections.Generic.List[string]]::new()
foreach ($item in $items.Keys | Sort-Object) {
    foreach ($size in $items[$item]) {
        $path = Join-Path $PSScriptRoot "$item-s$size.png"
        if (Test-Path -LiteralPath $path) {
            Write-Output "Skipped existing file: $([System.IO.Path]::GetFileName($path))"
            continue
        }
        $script:graphics.Clear([System.Drawing.Color]::Transparent)
        Draw-Icon $item $size
        $script:canvas.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        $written.Add([System.IO.Path]::GetFileName($path))
    }
}

$script:graphics.Dispose()
$script:canvas.Dispose()
Write-Output "Created $($written.Count) PNG files:"
$written | Sort-Object
