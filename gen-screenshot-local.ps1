# Composite a 16:9 "screenshot" of the pollinations-image skill README (no live app;
# the skill repo's deliverable is documentation, so the screenshot renders the page).
Add-Type -AssemblyName System.Drawing

$W = 1920; $H = 1080
$bmp = New-Object System.Drawing.Bitmap($W, $H)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

# background
$bg = [System.Drawing.Color]::FromArgb(255, 13, 17, 23)
$g.Clear($bg)

# accent bar
$bar = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 108, 242, 26))
$g.FillRectangle($bar, 0, 0, $W, 8)

# title
$titleFont = New-Object System.Drawing.Font("Segoe UI", 64, [System.Drawing.FontStyle]::Bold)
$g.DrawString("pollinations-image", $titleFont, [System.Drawing.Brushes]::White, 90, 90)

# subtitle
$subFont = New-Object System.Drawing.Font("Segoe UI", 28)
$g.DrawString("Agent skill for Pollinations image generation — no API key required", $subFont, [System.Drawing.Brushes]::Gray, 92, 180)

# code box
$box = New-Object System.Drawing.Rectangle(90, 260, 1740, 300)
$boxBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 22, 27, 34))
$g.FillRectangle($boxBrush, $box)
$codeFont = New-Object System.Drawing.Font("Consolas", 22)
$code = @(
  "curl https://gen.pollinations.ai/v1/images/generations",
  '  -H "content-type: application/json"',
  '  -d "{\"model\":\"flux\",\"prompt\":\"a red circle\",\"size\":\"1024x1024\"}"'
)
$y = 285
foreach ($line in $code) {
    $g.DrawString($line, $codeFont, [System.Drawing.Brushes]::LightGray, 120, $y)
    $y += 42
}

# model chips
$chipFont = New-Object System.Drawing.Font("Segoe UI", 22)
$chips = @("flux", "openai/gpt-image-1", "openai/gpt-image-1.5", "openai/gpt-image-2", "bytedance/seedream-4.5", "seedream-5.0-pro")
$chipY = 610
$chipX = 92
foreach ($chip in $chips) {
    $size = $g.MeasureString($chip, $chipFont)
    $chipRect = [System.Drawing.Rectangle]::new($chipX, $chipY, [int]$size.Width + 44, 56)
    $chipBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 31, 38, 48))
    $g.FillRectangle($chipBrush, $chipRect)
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 63, 72, 90), 1)
    $g.DrawRectangle($pen, $chipRect)
    $g.DrawString($chip, $chipFont, [System.Drawing.Brushes]::White, $chipX + 22, $chipY + 12)
    $chipX += [int]$size.Width + 76
}

# footnote
$footFont = New-Object System.Drawing.Font("Segoe UI", 20)
$g.DrawString("Served at /.well-known/agent-skills/pollinations-image/SKILL.md  ·  MIT license", $footFont, [System.Drawing.Brushes]::DarkGray, 92, 980)

$out = "C:\Users\23222\Documents\deepseek-harness\default-workspace\.temp-pollinations-image-skill\images\screenshot.png"
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"saved: $out ($W x $H)"
