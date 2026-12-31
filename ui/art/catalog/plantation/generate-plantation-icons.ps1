Add-Type -AssemblyName System.Drawing

$script:CanvasSize = 320
$script:Outline = [System.Drawing.ColorTranslator]::FromHtml('#704A32')
$script:LeafDark = [System.Drawing.ColorTranslator]::FromHtml('#347442')
$script:LeafLight = [System.Drawing.ColorTranslator]::FromHtml('#75A653')
$script:Cane = [System.Drawing.ColorTranslator]::FromHtml('#AAC66B')
$script:CaneLight = [System.Drawing.ColorTranslator]::FromHtml('#D5DF91')
$script:Wood = [System.Drawing.ColorTranslator]::FromHtml('#B57A4A')
$script:WoodLight = [System.Drawing.ColorTranslator]::FromHtml('#D6A36B')
$script:WoodDark = [System.Drawing.ColorTranslator]::FromHtml('#805333')

function C([string]$Hex) {
    [System.Drawing.ColorTranslator]::FromHtml($Hex)
}

function New-Points([single[]]$Coordinates) {
    $points = [System.Collections.Generic.List[System.Drawing.PointF]]::new()
    for ($i = 0; $i -lt $Coordinates.Length; $i += 2) {
        $points.Add([System.Drawing.PointF]::new($Coordinates[$i], $Coordinates[$i + 1]))
    }
    $result = $points.ToArray()
    return ,$result
}

function Fill-Poly($Graphics, [System.Drawing.Color]$Color, [System.Drawing.PointF[]]$Points) {
    $brush = [System.Drawing.SolidBrush]::new($Color)
    try { $Graphics.FillPolygon($brush, $Points) } finally { $brush.Dispose() }
}

function Draw-Poly($Graphics, [System.Drawing.Color]$Fill, [System.Drawing.Color]$Edge, [single]$Width, [System.Drawing.PointF[]]$Points) {
    $brush = [System.Drawing.SolidBrush]::new($Fill)
    $pen = [System.Drawing.Pen]::new($Edge, $Width)
    try {
        $Graphics.FillPolygon($brush, $Points)
        $Graphics.DrawPolygon($pen, $Points)
    }
    finally {
        $brush.Dispose()
        $pen.Dispose()
    }
}

function Fill-Rect($Graphics, [System.Drawing.Color]$Color, [single]$X, [single]$Y, [single]$Width, [single]$Height) {
    $brush = [System.Drawing.SolidBrush]::new($Color)
    try { $Graphics.FillRectangle($brush, $X, $Y, $Width, $Height) } finally { $brush.Dispose() }
}

function Draw-Line($Graphics, [System.Drawing.Color]$Color, [single]$Width, [single]$X1, [single]$Y1, [single]$X2, [single]$Y2) {
    $pen = [System.Drawing.Pen]::new($Color, $Width)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    try { $Graphics.DrawLine($pen, $X1, $Y1, $X2, $Y2) } finally { $pen.Dispose() }
}

function Fill-Ellipse($Graphics, [System.Drawing.Color]$Color, [single]$X, [single]$Y, [single]$Width, [single]$Height) {
    $brush = [System.Drawing.SolidBrush]::new($Color)
    try { $Graphics.FillEllipse($brush, $X, $Y, $Width, $Height) } finally { $brush.Dispose() }
}

function Draw-Ellipse($Graphics, [System.Drawing.Color]$Color, [single]$LineWidth, [single]$X, [single]$Y, [single]$Width, [single]$Height) {
    $pen = [System.Drawing.Pen]::new($Color, $LineWidth)
    try { $Graphics.DrawEllipse($pen, $X, $Y, $Width, $Height) } finally { $pen.Dispose() }
}

function New-RoundPath([single]$X, [single]$Y, [single]$Width, [single]$Height, [single]$Radius) {
    $diameter = [Math]::Min([Math]::Min($Width, $Height), [Math]::Max(2, $Radius * 2))
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc(($X + $Width - $diameter), $Y, $diameter, $diameter, 270, 90)
    $path.AddArc(($X + $Width - $diameter), ($Y + $Height - $diameter), $diameter, $diameter, 0, 90)
    $path.AddArc($X, ($Y + $Height - $diameter), $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function Fill-RoundRect($Graphics, [System.Drawing.Color]$Color, [single]$X, [single]$Y, [single]$Width, [single]$Height, [single]$Radius) {
    $path = New-RoundPath $X $Y $Width $Height $Radius
    $brush = [System.Drawing.SolidBrush]::new($Color)
    try { $Graphics.FillPath($brush, $path) } finally { $brush.Dispose(); $path.Dispose() }
}

function Draw-RoundRect($Graphics, [System.Drawing.Color]$Color, [single]$LineWidth, [single]$X, [single]$Y, [single]$Width, [single]$Height, [single]$Radius) {
    $path = New-RoundPath $X $Y $Width $Height $Radius
    $pen = [System.Drawing.Pen]::new($Color, $LineWidth)
    try { $Graphics.DrawPath($pen, $path) } finally { $pen.Dispose(); $path.Dispose() }
}

function Draw-Shadow($Graphics, [single]$CenterX, [single]$Y, [single]$Width) {
    for ($i = 0; $i -le 6; $i++) {
        $alpha = 18 - ($i * 2)
        $grow = $i * 3
        $shade = [System.Drawing.Color]::FromArgb($alpha, 77, 54, 38)
        Fill-Ellipse $Graphics $shade ($CenterX - ($Width / 2) - $grow) ($Y - ($grow / 3)) ($Width + ($grow * 2)) (10 + $grow)
    }
}

function Draw-Leaf($Graphics, [single]$BaseX, [single]$BaseY, [single]$TipX, [single]$TipY, [single]$Width, [System.Drawing.Color]$Fill) {
    $dx = $TipX - $BaseX
    $dy = $TipY - $BaseY
    $length = [Math]::Sqrt(($dx * $dx) + ($dy * $dy))
    if ($length -lt 1) { return }
    $nx = -$dy / $length * ($Width / 2)
    $ny = $dx / $length * ($Width / 2)
    $mx = $BaseX + ($dx * 0.4)
    $my = $BaseY + ($dy * 0.4)
    $points = New-Points @(
        $BaseX, $BaseY,
        ($mx + $nx), ($my + $ny),
        $TipX, $TipY,
        ($mx - $nx), ($my - $ny)
    )
    Draw-Poly $Graphics $Fill $script:Outline 1.6 $points
    Draw-Line $Graphics ([System.Drawing.Color]::FromArgb(180, 203, 222, 141)) 1.5 $BaseX $BaseY $TipX $TipY
}

function Draw-CaneStalk($Graphics, [single]$BottomX, [single]$BottomY, [single]$Height, [single]$Lean, [single]$Thickness, [bool]$Leaves = $true) {
    $topX = $BottomX + $Lean
    $topY = $BottomY - $Height
    if ($Leaves) {
        Draw-Leaf $Graphics ($topX - 2) ($topY + 25) ($topX - 46) ($topY + 54) 17 $script:LeafDark
        Draw-Leaf $Graphics ($topX + 1) ($topY + 34) ($topX + 48) ($topY + 42) 15 $script:LeafLight
        Draw-Leaf $Graphics ($topX + 1) ($topY + 20) ($topX + 25) ($topY - 5) 12 $script:LeafDark
    }
    $points = New-Points @(
        ($BottomX - $Thickness / 2), $BottomY,
        ($BottomX + $Thickness / 2), $BottomY,
        ($topX + $Thickness / 2), $topY,
        ($topX - $Thickness / 2), $topY
    )
    Draw-Poly $Graphics $script:Cane $script:Outline 2.1 $points
    $highlight = New-Points @(
        ($BottomX - $Thickness / 2 + 3), ($BottomY - 3),
        ($BottomX - $Thickness / 2 + ($Thickness * 0.32)), ($BottomY - 3),
        ($topX - $Thickness / 2 + ($Thickness * 0.32)), ($topY + 4),
        ($topX - $Thickness / 2 + 3), ($topY + 4)
    )
    Fill-Poly $Graphics $script:CaneLight $highlight
    foreach ($t in @(0.24, 0.49, 0.74)) {
        $nodeY = $BottomY - ($Height * $t)
        $nodeX = $BottomX + ($Lean * $t)
        Draw-Line $Graphics (C '#738D4D') 2 $nodeX ($nodeY - 2) ($nodeX + $Thickness) ($nodeY - 2)
        Draw-Line $Graphics (C '#E4E8A6') 1.2 ($nodeX + 2) ($nodeY + 1) ($nodeX + $Thickness - 2) ($nodeY + 1)
    }
    Fill-Ellipse $Graphics (C '#F0E7BD') ($topX - ($Thickness / 2)) ($topY - 3) $Thickness 8
    Draw-Ellipse $Graphics $script:Outline 1.4 ($topX - ($Thickness / 2)) ($topY - 3) $Thickness 8
}

function Draw-HorizontalCane($Graphics, [single]$X, [single]$Y, [single]$Length, [single]$Thickness) {
    Fill-RoundRect $Graphics (C '#91B85F') $X $Y $Length $Thickness ($Thickness / 2)
    Draw-RoundRect $Graphics $script:Outline 1.8 $X $Y $Length $Thickness ($Thickness / 2)
    Fill-Ellipse $Graphics (C '#F0E8C9') ($X + $Length - $Thickness) ($Y + 2) ($Thickness - 4) ($Thickness - 4)
    Draw-Ellipse $Graphics (C '#8F9562') 1 ($X + $Length - $Thickness) ($Y + 2) ($Thickness - 4) ($Thickness - 4)
    foreach ($t in @(0.24, 0.51, 0.77)) {
        $nodeX = $X + ($Length * $t)
        Draw-Line $Graphics (C '#708C4A') 2 $nodeX ($Y + 2) $nodeX ($Y + $Thickness - 2)
        Draw-Line $Graphics (C '#DCE39B') 1 ($nodeX + 2) ($Y + 3) ($nodeX + 2) ($Y + $Thickness - 4)
    }
}

function Draw-Wheel($Graphics, [single]$CenterX, [single]$CenterY, [single]$Radius) {
    Fill-Ellipse $Graphics (C '#6E4931') ($CenterX - $Radius) ($CenterY - $Radius) ($Radius * 2) ($Radius * 2)
    Fill-Ellipse $Graphics (C '#C4874C') ($CenterX - $Radius + 5) ($CenterY - $Radius + 5) (($Radius - 5) * 2) (($Radius - 5) * 2)
    Draw-Ellipse $Graphics (C '#704A32') 2.4 ($CenterX - $Radius + 5) ($CenterY - $Radius + 5) (($Radius - 5) * 2) (($Radius - 5) * 2)
    Fill-Ellipse $Graphics (C '#F0C48A') ($CenterX - 4) ($CenterY - 4) 8 8
    for ($i = 0; $i -lt 8; $i++) {
        $angle = [Math]::PI * $i / 4
        Draw-Line $Graphics (C '#8C5D37') 2 $CenterX $CenterY ($CenterX + [Math]::Cos($angle) * ($Radius - 8)) ($CenterY + [Math]::Sin($angle) * ($Radius - 8))
    }
}

function Draw-CaneBundle($Graphics) {
    Draw-Shadow $Graphics 160 267 180
    $stalks = @(
        @(101, 258, 143, -8, 22),
        @(129, 263, 162, 2, 23),
        @(156, 262, 177, -3, 24),
        @(184, 262, 154, 7, 23),
        @(211, 258, 137, 4, 21)
    )
    foreach ($s in $stalks) { Draw-CaneStalk $Graphics $s[0] $s[1] $s[2] $s[3] $s[4] }
    Fill-RoundRect $Graphics (C '#C9854D') 95 226 133 19 5
    Draw-RoundRect $Graphics $script:Outline 2 95 226 133 19 5
    Draw-Line $Graphics (C '#F2C281') 3 107 230 215 230
    Draw-Line $Graphics (C '#8C5738') 2 108 241 216 241
}

function Draw-CaneBale($Graphics) {
    Draw-Shadow $Graphics 160 267 206
    foreach ($row in 0..4) {
        Draw-HorizontalCane $Graphics 57 (174 + ($row * 17)) 209 (17)
    }
    Fill-RoundRect $Graphics (C '#C9854D') 89 163 18 105 5
    Fill-RoundRect $Graphics (C '#C9854D') 216 163 18 105 5
    Draw-RoundRect $Graphics $script:Outline 2 89 163 18 105 5
    Draw-RoundRect $Graphics $script:Outline 2 216 163 18 105 5
    Draw-Line $Graphics (C '#F5C988') 3 94 174 102 174
    Draw-Line $Graphics (C '#F5C988') 3 221 174 229 174
}

function Draw-CaneWagon($Graphics) {
    Draw-Shadow $Graphics 160 277 224
    Draw-Wheel $Graphics 88 250 26
    Draw-Wheel $Graphics 234 250 26
    Draw-Poly $Graphics (C '#A66D41') $script:Outline 3 (New-Points @(53, 206, 259, 206, 244, 243, 70, 243))
    Fill-Rect $Graphics (C '#D19A5D') 61 211 186 10
    for ($x = 78; $x -lt 235; $x += 28) { Draw-Line $Graphics (C '#805333') 2 $x 213 $x 239 }
    Draw-Line $Graphics (C '#835433') 5 54 205 258 205
    Draw-Line $Graphics (C '#D8A66C') 3 56 210 256 210
    foreach ($i in 0..4) {
        Draw-CaneStalk $Graphics (79 + ($i * 37)) 208 (124 + (($i % 2) * 22)) ((($i % 3) - 1) * 7) 20 $true
    }
    Draw-Line $Graphics (C '#9B673D') 6 253 220 283 229
}

function Draw-CaneLoad($Graphics) {
    Draw-Shadow $Graphics 160 279 246
    Draw-Poly $Graphics (C '#9A673F') $script:Outline 3 (New-Points @(37, 238, 282, 238, 269, 261, 49, 261))
    for ($x = 62; $x -le 254; $x += 48) {
        Fill-RoundRect $Graphics (C '#D3A36D') $x 247 37 10 3
    }
    foreach ($row in 0..2) {
        $count = if ($row -eq 1) { 5 } else { 6 }
        for ($i = 0; $i -lt $count; $i++) {
            $offset = if ($row -eq 1) { 18 } else { 0 }
            $x = 43 + ($i * 43) + $offset
            Draw-HorizontalCane $Graphics $x (168 + ($row * 24)) 47 21
        }
    }
    Fill-RoundRect $Graphics (C '#C9854D') 63 154 18 82 5
    Fill-RoundRect $Graphics (C '#C9854D') 236 154 18 82 5
    Draw-RoundRect $Graphics $script:Outline 2 63 154 18 82 5
    Draw-RoundRect $Graphics $script:Outline 2 236 154 18 82 5
}

function Draw-CaneTrain($Graphics) {
    Draw-Shadow $Graphics 160 278 274
    foreach ($x in @(47, 134, 221)) {
        Draw-Poly $Graphics (C '#A86C40') $script:Outline 2.5 (New-Points @($x, 201, ($x + 73), 201, ($x + 68), 242, ($x + 5), 242))
        Fill-Rect $Graphics (C '#D7A86C') ($x + 6) 207 59 7
        for ($i = 0; $i -lt 3; $i++) {
            Draw-Wheel $Graphics ($x + 16 + ($i * 25)) 250 11
        }
        for ($i = 0; $i -lt 3; $i++) {
            Draw-HorizontalCane $Graphics ($x + 6) (164 + ($i * 14)) 61 17
        }
        Fill-RoundRect $Graphics (C '#C9854D') ($x + 4) 155 12 86 4
        Fill-RoundRect $Graphics (C '#C9854D') ($x + 57) 155 12 86 4
    }
    Draw-Line $Graphics (C '#805333') 5 118 226 137 226
    Draw-Line $Graphics (C '#805333') 5 205 226 221 226
}

function Draw-Crystal($Graphics, [single]$CenterX, [single]$CenterY, [single]$Size) {
    $points = New-Points @(
        $CenterX, ($CenterY - $Size),
        ($CenterX + $Size * 0.72), ($CenterY - $Size * 0.2),
        ($CenterX + $Size * 0.55), ($CenterY + $Size * 0.72),
        ($CenterX - $Size * 0.55), ($CenterY + $Size * 0.72),
        ($CenterX - $Size * 0.72), ($CenterY - $Size * 0.2)
    )
    Draw-Poly $Graphics (C '#FFF8E8') (C '#C9B89B') 1.6 $points
    Fill-Poly $Graphics (C '#E9DFC8') (New-Points @(
        $CenterX, ($CenterY - $Size),
        ($CenterX + $Size * 0.72), ($CenterY - $Size * 0.2),
        $CenterX, ($CenterY + $Size * 0.1)
    ))
    Fill-Poly $Graphics (C '#D8CCB4') (New-Points @(
        $CenterX, ($CenterY + $Size * 0.1),
        ($CenterX + $Size * 0.72), ($CenterY - $Size * 0.2),
        ($CenterX + $Size * 0.55), ($CenterY + $Size * 0.72),
        ($CenterX - $Size * 0.55), ($CenterY + $Size * 0.72)
    ))
}

function Draw-SugarPile($Graphics) {
    Draw-Shadow $Graphics 160 268 162
    Draw-Poly $Graphics (C '#F6F0E1') (C '#9F8F78') 3 (New-Points @(77, 255, 91, 222, 119, 204, 139, 173, 166, 199, 186, 212, 219, 225, 238, 255))
    Fill-Poly $Graphics (C '#E1D6C0') (New-Points @(162, 199, 186, 212, 219, 225, 238, 255, 162, 255))
    Draw-Line $Graphics (C '#FFFFFF') 3 102 230 126 212
    Draw-Crystal $Graphics 130 215 18
    Draw-Crystal $Graphics 178 228 15
    Draw-Crystal $Graphics 199 242 12
    Draw-Crystal $Graphics 102 245 11
    Draw-Crystal $Graphics 158 250 10
}

function Draw-SugarBag($Graphics) {
    Draw-Shadow $Graphics 160 270 176
    Draw-Poly $Graphics (C '#D9B27E') $script:Outline 3 (New-Points @(77, 135, 105, 117, 211, 117, 241, 141, 229, 259, 89, 259))
    Fill-Poly $Graphics (C '#E5C393') (New-Points @(77, 135, 104, 119, 149, 130, 130, 260, 89, 259))
    Draw-Line $Graphics (C '#F4D6A4') 4 101 153 94 240
    Draw-Line $Graphics (C '#A77A4F') 2 112 157 105 250
    Draw-Poly $Graphics (C '#F5EFE1') (C '#A18E70') 2 (New-Points @(104, 126, 128, 104, 188, 104, 216, 128, 203, 148, 117, 148))
    Draw-Line $Graphics (C '#B59E7C') 2 120 137 202 137
    Draw-Crystal $Graphics 147 157 12
    Draw-Crystal $Graphics 176 159 10
}

function Draw-SugarSack($Graphics) {
    Draw-Shadow $Graphics 160 275 194
    Draw-Poly $Graphics (C '#C9A06E') $script:Outline 3 (New-Points @(68, 127, 100, 112, 121, 82, 199, 82, 220, 112, 252, 127, 237, 252, 218, 267, 101, 267, 82, 252))
    Fill-Poly $Graphics (C '#DAB580') (New-Points @(68, 127, 101, 113, 127, 91, 146, 264, 101, 267, 82, 252))
    Fill-Poly $Graphics (C '#B88959') (New-Points @(218, 112, 252, 127, 237, 252, 218, 267, 194, 265))
    Draw-Line $Graphics (C '#F0D19D') 3 94 142 101 246
    Draw-Line $Graphics (C '#8D613D') 2 225 145 219 247
    Draw-Line $Graphics (C '#8D613D') 2 105 187 220 187
    Draw-Line $Graphics (C '#8D613D') 2 103 220 220 220
    Draw-Poly $Graphics (C '#F2E9D4') (C '#92714E') 2 (New-Points @(127, 145, 160, 126, 193, 145, 181, 178, 139, 178))
    Draw-Crystal $Graphics 160 153 13
    Fill-Ellipse $Graphics (C '#E6C795') 123 77 74 17
    Draw-Ellipse $Graphics $script:Outline 2 123 77 74 17
    Draw-Line $Graphics (C '#805333') 4 136 89 184 89
    Draw-Line $Graphics (C '#F3D69E') 2 140 94 181 94
}

function Draw-SugarCrate($Graphics, [single]$X, [single]$Y, [single]$Width, [single]$Height) {
    $frontHeight = $Height * 0.7
    Draw-Poly $Graphics (C '#D9C69E') $script:Outline 2.2 (New-Points @(
        ($X + 5), ($Y + 16), ($X + $Width / 2), $Y,
        ($X + $Width - 5), ($Y + 16), ($X + $Width - 5), ($Y + $frontHeight),
        ($X + 5), ($Y + $frontHeight)
    ))
    Draw-Poly $Graphics (C '#B57846') $script:Outline 2.5 (New-Points @(
        $X, ($Y + 17), ($X + $Width), ($Y + 17),
        ($X + $Width - 4), ($Y + $Height), ($X + 4), ($Y + $Height)
    ))
    Fill-Poly $Graphics (C '#F7F1E3') (New-Points @(
        ($X + 13), ($Y + 30), ($X + $Width / 2), ($Y + 9),
        ($X + $Width - 13), ($Y + 30), ($X + $Width - 17), ($Y + 51),
        ($X + 17), ($Y + 51)
    ))
    Fill-Poly $Graphics (C '#E3D8C3') (New-Points @(
        ($X + $Width / 2), ($Y + 9), ($X + $Width - 13), ($Y + 30),
        ($X + $Width - 17), ($Y + 51), ($X + $Width / 2), ($Y + 49)
    ))
    for ($i = 1; $i -le 2; $i++) {
        $yy = $Y + 17 + ($frontHeight * $i / 3)
        Draw-Line $Graphics (C '#E7B97E') 3 ($X + 7) $yy ($X + $Width - 7) $yy
    }
    Draw-Line $Graphics (C '#805333') 2 ($X + 8) ($Y + 22) ($X + 8) ($Y + $Height - 4)
    Draw-Line $Graphics (C '#805333') 2 ($X + $Width - 8) ($Y + 22) ($X + $Width - 8) ($Y + $Height - 4)
    Draw-Crystal $Graphics ($X + $Width / 2) ($Y + $frontHeight + 3) ([Math]::Min(10, $Width / 10))
}

function Draw-SugarPallet($Graphics) {
    Draw-Shadow $Graphics 160 277 242
    Draw-SugarCrate $Graphics 40 127 111 101
    Draw-SugarCrate $Graphics 167 127 111 101
    Draw-SugarCrate $Graphics 70 70 111 101
    Draw-SugarCrate $Graphics 146 70 111 101
    Draw-Poly $Graphics (C '#A56E43') $script:Outline 2.5 (New-Points @(34, 235, 286, 235, 274, 258, 47, 258))
    Fill-Rect $Graphics (C '#D2A06A') 56 241 210 8
    for ($x = 80; $x -lt 260; $x += 60) { Fill-RoundRect $Graphics (C '#805333') $x 237 15 21 3 }
}

function Draw-SugarShipment($Graphics) {
    Draw-Shadow $Graphics 160 281 266
    Draw-SugarCrate $Graphics 34 113 122 119
    Draw-SugarCrate $Graphics 164 113 122 119
    Draw-SugarCrate $Graphics 93 58 135 119
    Draw-Poly $Graphics (C '#A56E43') $script:Outline 3 (New-Points @(24, 232, 296, 232, 280, 260, 40, 260))
    Fill-Rect $Graphics (C '#D2A06A') 46 239 229 9
    Fill-RoundRect $Graphics (C '#C9854D') 62 70 12 174 4
    Fill-RoundRect $Graphics (C '#C9854D') 246 70 12 174 4
    Draw-RoundRect $Graphics $script:Outline 2 62 70 12 174 4
    Draw-RoundRect $Graphics $script:Outline 2 246 70 12 174 4
    Draw-Line $Graphics (C '#F2C281') 2 65 77 71 77
    Draw-Line $Graphics (C '#F2C281') 2 249 77 255 77
}

function Draw-Sugar($Graphics, [int]$Size) {
    switch ($Size) {
        1 { Draw-SugarPile $Graphics }
        2 { Draw-SugarBag $Graphics }
        3 { Draw-SugarSack $Graphics }
        4 {
            Draw-Shadow $Graphics 160 275 178
            Draw-SugarCrate $Graphics 65 90 190 174
        }
        5 { Draw-SugarPallet $Graphics }
        6 { Draw-SugarShipment $Graphics }
    }
}

function Draw-Jar($Graphics, [single]$X, [single]$Y, [single]$Scale) {
    $w = 76 * $Scale
    $h = 96 * $Scale
    $neckW = 40 * $Scale
    $neckX = $X + (($w - $neckW) / 2)
    Fill-RoundRect $Graphics ([System.Drawing.Color]::FromArgb(110, 233, 248, 238)) $X ($Y + 31 * $Scale) $w $h (11 * $Scale)
    Fill-RoundRect $Graphics ([System.Drawing.Color]::FromArgb(240, 189, 104, 43)) ($X + 5 * $Scale) ($Y + 68 * $Scale) ($w - 10 * $Scale) ($h + 22 * $Scale) (8 * $Scale)
    Fill-Rect $Graphics ([System.Drawing.Color]::FromArgb(220, 218, 136, 65)) ($X + 7 * $Scale) ($Y + 68 * $Scale) ($w - 14 * $Scale) (8 * $Scale)
    Fill-RoundRect $Graphics ([System.Drawing.Color]::FromArgb(160, 241, 250, 239)) $neckX ($Y + 18 * $Scale) $neckW (29 * $Scale) (5 * $Scale)
    Draw-RoundRect $Graphics $script:Outline (2 * $Scale) $X ($Y + 31 * $Scale) $w $h (11 * $Scale)
    Draw-RoundRect $Graphics $script:Outline (1.7 * $Scale) $neckX ($Y + 18 * $Scale) $neckW (29 * $Scale) (5 * $Scale)
    Fill-RoundRect $Graphics (C '#B77732') ($neckX - 4 * $Scale) ($Y + 9 * $Scale) ($neckW + 8 * $Scale) (15 * $Scale) (3 * $Scale)
    Draw-RoundRect $Graphics $script:Outline (1.6 * $Scale) ($neckX - 4 * $Scale) ($Y + 9 * $Scale) ($neckW + 8 * $Scale) (15 * $Scale) (3 * $Scale)
    Draw-Line $Graphics (C '#FFF2C9') (3 * $Scale) ($X + 14 * $Scale) ($Y + 46 * $Scale) ($X + 14 * $Scale) ($Y + 78 * $Scale)
    Draw-Line $Graphics ([System.Drawing.Color]::FromArgb(190, 255, 226, 163)) (2 * $Scale) ($X + $w - 12 * $Scale) ($Y + 82 * $Scale) ($X + $w - 12 * $Scale) ($Y + 113 * $Scale)
}

function Draw-SyrupPair($Graphics) {
    Draw-Shadow $Graphics 160 274 198
    Draw-Jar $Graphics 72 92 1.18
    Draw-Jar $Graphics 164 73 1.18
}

function Draw-SyrupCase($Graphics) {
    Draw-Shadow $Graphics 160 275 230
    Draw-Poly $Graphics (C '#BA8250') $script:Outline 3 (New-Points @(45, 154, 160, 132, 275, 154, 267, 257, 53, 257))
    Fill-Poly $Graphics (C '#E1B477') (New-Points @(45, 154, 160, 132, 160, 236, 53, 257))
    Draw-Line $Graphics (C '#F3D09B') 3 53 161 160 143
    Draw-Line $Graphics (C '#805333') 2 69 190 251 190
    Draw-Line $Graphics (C '#805333') 2 68 221 251 221
    Draw-Jar $Graphics 82 81 0.86
    Draw-Jar $Graphics 137 73 0.86
    Draw-Jar $Graphics 191 81 0.86
    Fill-Rect $Graphics (C '#D4A06A') 49 151 12 105
    Fill-Rect $Graphics (C '#D4A06A') 259 151 12 105
    Draw-Line $Graphics (C '#805333') 2 55 178 64 178
    Draw-Line $Graphics (C '#805333') 2 55 208 64 208
    Draw-Line $Graphics (C '#805333') 2 55 238 64 238
    Draw-Line $Graphics (C '#805333') 2 256 178 265 178
    Draw-Line $Graphics (C '#805333') 2 256 208 265 208
    Draw-Line $Graphics (C '#805333') 2 256 238 265 238
}

function Draw-SyrupBarrel($Graphics) {
    Draw-Shadow $Graphics 160 276 192
    Fill-Ellipse $Graphics (C '#9A643C') 72 90 176 36
    Draw-Poly $Graphics (C '#B97A45') $script:Outline 3 (New-Points @(74, 105, 99, 119, 220, 119, 246, 105, 230, 242, 210, 261, 110, 261, 90, 242))
    Fill-Poly $Graphics (C '#D39A5B') (New-Points @(74, 105, 99, 119, 136, 123, 130, 257, 110, 261, 90, 242))
    foreach ($x in @(103, 133, 163, 193, 220)) {
        Draw-Line $Graphics (C '#835333') 2 $x 123 ($x - 5) 254
    }
    Fill-Ellipse $Graphics (C '#D1944F') 78 91 164 28
    Fill-Ellipse $Graphics (C '#5C3B29') 105 97 111 17
    Fill-Ellipse $Graphics (C '#BB762F') 109 99 103 12
    Draw-Ellipse $Graphics (C '#704A32') 3 78 91 164 28
    Fill-RoundRect $Graphics (C '#D4B17B') 65 133 190 12 4
    Fill-RoundRect $Graphics (C '#D4B17B') 71 224 178 12 4
    Draw-RoundRect $Graphics (C '#805333') 2 65 133 190 12 4
    Draw-RoundRect $Graphics (C '#805333') 2 71 224 178 12 4
    Draw-Line $Graphics (C '#F1C17A') 3 105 145 102 212
}

function Draw-SyrupVat($Graphics) {
    Draw-Shadow $Graphics 160 277 214
    Fill-Rect $Graphics (C '#8B8170') 75 235 15 32
    Fill-Rect $Graphics (C '#8B8170') 230 235 15 32
    Draw-Poly $Graphics (C '#B7A58A') $script:Outline 3 (New-Points @(73, 110, 91, 100, 229, 100, 247, 110, 229, 250, 211, 265, 109, 265, 91, 250))
    Fill-Poly $Graphics (C '#A17A51') (New-Points @(193, 103, 229, 100, 247, 110, 229, 250, 211, 265, 192, 263))
    Fill-Ellipse $Graphics (C '#D39A50') 76 96 168 32
    Fill-Ellipse $Graphics (C '#70472D') 97 102 126 19
    Fill-Ellipse $Graphics (C '#C87A2F') 101 104 118 13
    Draw-Ellipse $Graphics (C '#704A32') 2.5 76 96 168 32
    foreach ($y in @(136, 164, 192, 220)) { Draw-Line $Graphics (C '#807B6E') 2 85 $y 236 $y }
    Fill-RoundRect $Graphics (C '#D4B17B') 67 131 186 11 4
    Fill-RoundRect $Graphics (C '#D4B17B') 72 231 176 11 4
    Draw-RoundRect $Graphics $script:Outline 2 67 131 186 11 4
    Draw-RoundRect $Graphics $script:Outline 2 72 231 176 11 4
    Fill-Ellipse $Graphics (C '#7E705D') 229 157 21 21
    Draw-Ellipse $Graphics (C '#594633') 2 229 157 21 21
    Draw-Line $Graphics (C '#725237') 5 239 167 266 167
}

function Draw-SyrupTank($Graphics) {
    Draw-Shadow $Graphics 160 276 259
    Fill-Rect $Graphics (C '#8A8172') 80 218 14 48
    Fill-Rect $Graphics (C '#8A8172') 227 218 14 48
    Fill-RoundRect $Graphics (C '#BEB29D') 56 111 208 122 53
    Draw-RoundRect $Graphics $script:Outline 3 56 111 208 122 53
    Fill-Ellipse $Graphics (C '#DED1B7') 44 111 34 122
    Draw-Ellipse $Graphics $script:Outline 3 44 111 34 122
    Fill-Ellipse $Graphics (C '#A88F6A') 236 111 34 122
    Draw-Ellipse $Graphics $script:Outline 3 236 111 34 122
    Fill-RoundRect $Graphics (C '#D49A4A') 73 161 170 46 20
    Draw-RoundRect $Graphics (C '#8B633A') 2 73 161 170 46 20
    Draw-Line $Graphics (C '#F4C36F') 3 90 169 225 169
    Fill-RoundRect $Graphics (C '#8E8779') 134 88 55 27 5
    Draw-RoundRect $Graphics $script:Outline 2 134 88 55 27 5
    Fill-Ellipse $Graphics (C '#D9A653') 146 124 31 31
    Draw-Ellipse $Graphics $script:Outline 2 146 124 31 31
    Draw-Line $Graphics $script:Outline 3 161 139 171 130
    Fill-RoundRect $Graphics (C '#8B8170') 247 196 17 13 3
    Draw-RoundRect $Graphics $script:Outline 2 247 196 17 13 3
}

function Draw-Syrup($Graphics, [int]$Size) {
    switch ($Size) {
        1 {
            Draw-Shadow $Graphics 160 273 132
            Draw-Jar $Graphics 119 83 1.08
        }
        2 { Draw-SyrupPair $Graphics }
        3 { Draw-SyrupCase $Graphics }
        4 { Draw-SyrupBarrel $Graphics }
        5 { Draw-SyrupVat $Graphics }
        6 { Draw-SyrupTank $Graphics }
    }
}

function Draw-WrappedCandy($Graphics, [single]$CenterX, [single]$CenterY, [single]$Scale, [System.Drawing.Color]$Color) {
    $w = 64 * $Scale
    $h = 42 * $Scale
    $x = $CenterX - ($w / 2)
    $y = $CenterY - ($h / 2)
    Draw-Poly $Graphics (C '#F1A45B') $script:Outline 2 (New-Points @(
        ($x + 8), ($CenterY - 10 * $Scale), $CenterX, ($y + 3),
        ($x + $w - 8), ($CenterY - 10 * $Scale),
        ($x + $w), $CenterY,
        ($x + $w - 8), ($CenterY + 10 * $Scale),
        $CenterX, ($y + $h - 3),
        ($x + 8), ($CenterY + 10 * $Scale), $x, $CenterY
    ))
    Fill-RoundRect $Graphics $Color ($x + 9) $y ($w - 18) $h ($h / 2)
    Draw-RoundRect $Graphics $script:Outline 2 ($x + 9) $y ($w - 18) $h ($h / 2)
    Draw-Line $Graphics (C '#FFF0C8') (2 * $Scale) ($CenterX - 8 * $Scale) ($y + 6 * $Scale) ($CenterX + 11 * $Scale) ($y + 6 * $Scale)
    Draw-Line $Graphics (C '#C16A45') (2 * $Scale) ($x + 7) ($CenterY - 10 * $Scale) ($x + 7) ($CenterY + 10 * $Scale)
    Draw-Line $Graphics (C '#C16A45') (2 * $Scale) ($x + $w - 7) ($CenterY - 10 * $Scale) ($x + $w - 7) ($CenterY + 10 * $Scale)
}

function Draw-CandyPiece($Graphics) {
    Draw-Shadow $Graphics 160 267 132
    Draw-WrappedCandy $Graphics 160 203 1.55 (C '#E36D59')
}

function Draw-CandyBag($Graphics) {
    Draw-Shadow $Graphics 160 274 171
    Draw-Poly $Graphics ([System.Drawing.Color]::FromArgb(170, 239, 248, 231)) $script:Outline 2.5 (New-Points @(94, 127, 113, 102, 207, 102, 226, 127, 239, 247, 217, 267, 102, 267, 81, 247))
    Draw-Poly $Graphics (C '#DC9360') $script:Outline 2.2 (New-Points @(116, 95, 137, 111, 160, 96, 182, 111, 204, 95, 198, 129, 122, 129))
    Draw-Line $Graphics (C '#F8E0AE') 3 123 119 198 119
    foreach ($p in @(@(132, 171, '#E36D59'), @(169, 165, '#6F9BC9'), @(198, 182, '#EFC44F'), @(143, 207, '#8D6AB1'), @(182, 220, '#E58350'), @(118, 230, '#EACB54'))) {
        Fill-Ellipse $Graphics (C $p[2]) $p[0] $p[1] 28 24
        Draw-Ellipse $Graphics $script:Outline 1.4 $p[0] $p[1] 28 24
        Draw-Line $Graphics (C '#FFF0CD') 2 ($p[0] + 5) ($p[1] + 5) ($p[0] + 13) ($p[1] + 5)
    }
    Draw-Line $Graphics (C '#9E744F') 2 110 150 102 248
    Draw-Line $Graphics (C '#FFFFFF') 3 217 151 224 238
}

function Draw-CandyBox($Graphics) {
    Draw-Shadow $Graphics 160 273 197
    Draw-Poly $Graphics (C '#DB8C51') $script:Outline 3 (New-Points @(64, 124, 160, 87, 256, 124, 246, 253, 74, 253))
    Fill-Poly $Graphics (C '#F2B663') (New-Points @(64, 124, 160, 87, 160, 222, 74, 253))
    Draw-Poly $Graphics (C '#F6D38F') $script:Outline 2.3 (New-Points @(75, 120, 157, 83, 171, 90, 91, 130))
    Draw-Line $Graphics (C '#805333') 2 79 149 241 149
    Draw-Line $Graphics (C '#805333') 2 77 218 244 218
    foreach ($p in @(@(103, 165, '#E36D59'), @(151, 158, '#6F9BC9'), @(198, 169, '#EFC44F'), @(126, 194, '#8D6AB1'), @(181, 197, '#E58350'))) {
        Fill-Ellipse $Graphics (C $p[2]) $p[0] $p[1] 31 27
        Draw-Ellipse $Graphics $script:Outline 1.5 $p[0] $p[1] 31 27
        Draw-Line $Graphics (C '#FFF2D0') 2 ($p[0] + 6) ($p[1] + 5) ($p[0] + 15) ($p[1] + 5)
    }
    Fill-Rect $Graphics (C '#B76F42') 71 228 178 19
    Draw-Line $Graphics (C '#F5C987') 3 81 233 239 233
}

function Draw-CandyCarton($Graphics) {
    Draw-Shadow $Graphics 160 278 242
    Draw-Poly $Graphics (C '#BE7D4A') $script:Outline 3 (New-Points @(37, 141, 83, 103, 160, 130, 237, 103, 283, 141, 272, 259, 48, 259))
    Fill-Poly $Graphics (C '#E1B27A') (New-Points @(37, 141, 83, 103, 160, 130, 160, 257, 48, 259))
    Fill-Poly $Graphics (C '#F2D49D') (New-Points @(83, 103, 124, 71, 160, 130, 200, 71, 237, 103, 160, 130))
    Draw-Line $Graphics (C '#805333') 2 52 172 268 172
    foreach ($row in 0..1) {
        foreach ($col in 0..4) {
            $x = 61 + ($col * 42)
            $y = 190 + ($row * 33)
            $colors = @('#E36D59', '#6F9BC9', '#EFC44F', '#8D6AB1', '#E58350')
            Fill-Ellipse $Graphics (C $colors[($col + $row) % $colors.Length]) $x $y 29 24
            Draw-Ellipse $Graphics $script:Outline 1.2 $x $y 29 24
            Draw-Line $Graphics (C '#FFF0C8') 1.6 ($x + 5) ($y + 5) ($x + 14) ($y + 5)
        }
    }
    Draw-Line $Graphics (C '#F3D2A0') 3 49 244 269 244
}

function Draw-CandyTray($Graphics) {
    Draw-Shadow $Graphics 160 279 256
    Draw-Poly $Graphics (C '#C78B56') $script:Outline 3 (New-Points @(31, 205, 289, 205, 274, 259, 46, 259))
    Draw-Line $Graphics (C '#F4D39F') 3 43 214 277 214
    foreach ($row in 0..1) {
        foreach ($col in 0..4) {
            $x = 53 + ($col * 44)
            $y = 157 + ($row * 48)
            $colors = @('#E36D59', '#6F9BC9', '#EFC44F', '#8D6AB1', '#E58350')
            Draw-WrappedCandy $Graphics ($x + 17) ($y + 13) 0.72 (C $colors[($col + $row) % $colors.Length])
        }
    }
    Draw-Poly $Graphics (C '#EBCB94') $script:Outline 2 (New-Points @(42, 205, 59, 185, 261, 185, 278, 205))
}

function Draw-CandyDisplay($Graphics) {
    Draw-Shadow $Graphics 160 278 261
    Draw-Poly $Graphics (C '#9F623E') $script:Outline 3 (New-Points @(43, 251, 277, 251, 264, 270, 56, 270))
    Fill-Rect $Graphics (C '#D79D5F') 59 221 202 30
    Fill-Rect $Graphics (C '#B87748') 79 166 162 55
    Fill-Rect $Graphics (C '#D99A57') 58 161 204 10
    Fill-Rect $Graphics (C '#D79D5F') 95 111 130 50
    Fill-Rect $Graphics (C '#B87748') 72 105 176 10
    Draw-Line $Graphics (C '#F3CC8D') 3 85 170 235 170
    Draw-Line $Graphics (C '#F3CC8D') 3 64 226 256 226
    foreach ($row in 0..2) {
        $n = if ($row -eq 0) { 4 } else { 5 }
        for ($i = 0; $i -lt $n; $i++) {
            $x = if ($row -eq 0) { 103 + ($i * 32) } else { 76 + ($i * 42) }
            $y = if ($row -eq 0) { 120 } elseif ($row -eq 1) { 178 } else { 233 }
            $colors = @('#E36D59', '#6F9BC9', '#EFC44F', '#8D6AB1', '#E58350')
            Fill-Ellipse $Graphics (C $colors[($i + $row) % $colors.Length]) $x $y 24 20
            Draw-Ellipse $Graphics $script:Outline 1.2 $x $y 24 20
            Draw-Line $Graphics (C '#FFF0C8') 1.5 ($x + 4) ($y + 4) ($x + 12) ($y + 4)
        }
    }
    Draw-Poly $Graphics (C '#E6B876') $script:Outline 2 (New-Points @(64, 105, 88, 76, 232, 76, 256, 105))
    Draw-Line $Graphics (C '#FFF0C8') 3 95 86 224 86
}

function Draw-Candy($Graphics, [int]$Size) {
    switch ($Size) {
        1 { Draw-CandyPiece $Graphics }
        2 { Draw-CandyBag $Graphics }
        3 { Draw-CandyBox $Graphics }
        4 { Draw-CandyCarton $Graphics }
        5 { Draw-CandyTray $Graphics }
        6 { Draw-CandyDisplay $Graphics }
    }
}

function Draw-CaramelPiece($Graphics, [single]$X, [single]$Y, [single]$Size) {
    Fill-RoundRect $Graphics (C '#A95E31') $X ($Y + 7) $Size ($Size - 7) 9
    Fill-RoundRect $Graphics (C '#CE8846') ($X + 3) $Y ($Size - 6) ($Size - 8) 8
    Draw-RoundRect $Graphics $script:Outline 2 $X $Y $Size ($Size - 7) 9
    Draw-Line $Graphics (C '#F3C274') 3 ($X + 10) ($Y + 10) ($X + $Size - 14) ($Y + 10)
    Draw-Line $Graphics (C '#9A552F') 2 ($X + 12) ($Y + 22) ($X + $Size - 12) ($Y + 22)
    Fill-Poly $Graphics (C '#E7B469') (New-Points @(
        ($X + $Size / 2), ($Y + $Size * 0.34),
        ($X + $Size * 0.66), ($Y + $Size / 2),
        ($X + $Size / 2), ($Y + $Size * 0.66),
        ($X + $Size * 0.34), ($Y + $Size / 2)
    ))
}

function Draw-CaramelBag($Graphics) {
    Draw-Shadow $Graphics 160 275 175
    Draw-Poly $Graphics ([System.Drawing.Color]::FromArgb(177, 245, 236, 218)) $script:Outline 2.5 (New-Points @(91, 120, 113, 97, 207, 97, 229, 120, 237, 249, 216, 267, 104, 267, 83, 249))
    Draw-Poly $Graphics (C '#B87945') $script:Outline 2.2 (New-Points @(113, 90, 138, 108, 160, 94, 184, 108, 207, 90, 199, 126, 121, 126))
    Draw-Line $Graphics (C '#F5D7A2') 3 124 119 198 119
    foreach ($p in @(@(118, 158), @(164, 151), @(194, 173), @(137, 199), @(180, 214))) {
        Draw-CaramelPiece $Graphics $p[0] $p[1] 37
    }
    Draw-Line $Graphics (C '#FFFFFF') 3 214 143 222 236
    Draw-Line $Graphics (C '#93623E') 2 102 145 96 244
}

function Draw-CaramelBox($Graphics) {
    Draw-Shadow $Graphics 160 276 210
    Draw-Poly $Graphics (C '#D2A36C') $script:Outline 3 (New-Points @(51, 127, 160, 90, 269, 127, 257, 257, 63, 257))
    Fill-Poly $Graphics (C '#E6BB81') (New-Points @(51, 127, 160, 90, 160, 221, 63, 257))
    Draw-Poly $Graphics (C '#F4D39C') $script:Outline 2.1 (New-Points @(57, 123, 149, 87, 163, 92, 75, 130))
    Fill-RoundRect $Graphics (C '#9C6139') 69 220 182 26 5
    foreach ($p in @(@(84, 157), @(129, 153), @(174, 158), @(214, 159), @(104, 190), @(155, 188), @(203, 191))) {
        Draw-CaramelPiece $Graphics $p[0] $p[1] 35
    }
    Draw-Line $Graphics (C '#F2D09B') 3 72 230 248 230
}

function Draw-CaramelCrate($Graphics) {
    Draw-Shadow $Graphics 160 279 247
    Draw-Poly $Graphics (C '#B57A4A') $script:Outline 3 (New-Points @(38, 156, 160, 118, 282, 156, 270, 258, 50, 258))
    Fill-Poly $Graphics (C '#D5A36A') (New-Points @(38, 156, 160, 118, 160, 234, 50, 258))
    Draw-Poly $Graphics (C '#E1B67E') $script:Outline 2 (New-Points @(49, 150, 73, 126, 247, 126, 271, 150))
    foreach ($y in @(184, 216, 246)) { Draw-Line $Graphics (C '#805333') 3 49 $y 271 $y }
    Draw-Line $Graphics (C '#F1C68E') 3 55 162 160 133
    Draw-Line $Graphics (C '#805333') 2 58 163 58 251
    Draw-Line $Graphics (C '#805333') 2 263 163 263 251
    foreach ($p in @('88,153', '137,148', '186,153', '111,192', '161,190', '212,194')) {
        $coordinates = $p.Split(',')
        Draw-CaramelPiece $Graphics ([single]$coordinates[0]) ([single]$coordinates[1]) 35
    }
}

function Draw-CaramelTray($Graphics) {
    Draw-Shadow $Graphics 160 279 263
    Draw-Poly $Graphics (C '#D9C69E') $script:Outline 3 (New-Points @(29, 201, 291, 201, 274, 260, 46, 260))
    Fill-Poly $Graphics (C '#F0DDB8') (New-Points @(38, 202, 282, 202, 266, 220, 54, 220))
    foreach ($row in 0..1) {
        foreach ($col in 0..4) {
            $x = 52 + ($col * 44)
            $y = 151 + ($row * 43)
            Fill-Ellipse $Graphics (C '#A96338') ($x - 2) ($y + 26) 39 15
            Draw-CaramelPiece $Graphics $x $y 34
        }
    }
    Draw-Line $Graphics (C '#FFF0CF') 3 44 226 276 226
}

function Draw-CaramelDisplay($Graphics) {
    Draw-Shadow $Graphics 160 279 270
    Draw-Poly $Graphics (C '#9C6340') $script:Outline 3 (New-Points @(37, 250, 283, 250, 267, 270, 53, 270))
    Fill-Rect $Graphics (C '#D9A368') 51 215 218 35
    Fill-Rect $Graphics (C '#B67A4A') 72 157 176 58
    Fill-Rect $Graphics (C '#D69A5C') 43 151 234 11
    Fill-Rect $Graphics (C '#D9A368') 95 101 130 50
    Fill-Rect $Graphics (C '#B67A4A') 68 95 184 11
    Draw-Poly $Graphics (C '#E9BD81') $script:Outline 2 (New-Points @(58, 95, 86, 67, 234, 67, 262, 95))
    Draw-Line $Graphics (C '#F5D5A3') 3 82 161 238 161
    Draw-Line $Graphics (C '#F5D5A3') 3 61 222 259 222
    foreach ($row in 0..2) {
        $count = if ($row -eq 0) { 4 } else { 5 }
        for ($i = 0; $i -lt $count; $i++) {
            $x = if ($row -eq 0) { 106 + ($i * 29) } else { 77 + ($i * 39) }
            $y = if ($row -eq 0) { 109 } elseif ($row -eq 1) { 168 } else { 227 }
            Draw-CaramelPiece $Graphics $x $y 29
        }
    }
    Draw-Line $Graphics (C '#F8DCAE') 3 93 77 225 77
}

function Draw-Caramel($Graphics, [int]$Size) {
    switch ($Size) {
        1 {
            Draw-Shadow $Graphics 160 266 109
            Draw-CaramelPiece $Graphics 111 160 98
        }
        2 { Draw-CaramelBag $Graphics }
        3 { Draw-CaramelBox $Graphics }
        4 { Draw-CaramelCrate $Graphics }
        5 { Draw-CaramelTray $Graphics }
        6 { Draw-CaramelDisplay $Graphics }
    }
}

function Draw-Icon($Graphics, [string]$Item, [int]$Size) {
    switch ($Item) {
        'sugarcane' {
            switch ($Size) {
                2 { Draw-CaneBundle $Graphics }
                3 { Draw-CaneBale $Graphics }
                4 { Draw-CaneWagon $Graphics }
                5 { Draw-CaneLoad $Graphics }
                6 { Draw-CaneTrain $Graphics }
            }
        }
        'sugar' { Draw-Sugar $Graphics $Size }
        'syrup' { Draw-Syrup $Graphics $Size }
        'candy' { Draw-Candy $Graphics $Size }
        'caramel' { Draw-Caramel $Graphics $Size }
        default { throw "Unknown plantation item: $Item" }
    }
}

$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..\..'))
$reusableSugarcane = Join-Path $repoRoot 'ui\art\sugarcane.png'
$sugarcaneTarget = Join-Path $PSScriptRoot 'sugarcane-s1.png'
$created = 0

if (-not (Test-Path -LiteralPath $sugarcaneTarget)) {
    if (-not (Test-Path -LiteralPath $reusableSugarcane)) {
        throw "The reusable Sugarcane icon was not found: $reusableSugarcane"
    }
    $sourceImage = [System.Drawing.Image]::FromFile($reusableSugarcane)
    try {
        if ($sourceImage.Width -ne $script:CanvasSize -or $sourceImage.Height -ne $script:CanvasSize) {
            throw "The reusable Sugarcane icon must be $($script:CanvasSize)x$($script:CanvasSize)."
        }
    }
    finally {
        $sourceImage.Dispose()
    }
    Copy-Item -LiteralPath $reusableSugarcane -Destination $sugarcaneTarget
    $created++
}

$items = @('sugarcane', 'sugar', 'syrup', 'candy', 'caramel')
foreach ($item in $items) {
    foreach ($size in 1..6) {
        if ($item -eq 'sugarcane' -and $size -eq 1) { continue }
        $file = Join-Path $PSScriptRoot "$item-s$size.png"
        if (Test-Path -LiteralPath $file) { continue }

        $bitmap = [System.Drawing.Bitmap]::new($script:CanvasSize, $script:CanvasSize, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $graphics.Clear([System.Drawing.Color]::Transparent)
            Draw-Icon $graphics $item $size
            $bitmap.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
        }
        finally {
            $graphics.Dispose()
            $bitmap.Dispose()
        }
        $created++
    }
}

Write-Output "Created $created plantation icon PNG(s) in $PSScriptRoot."
