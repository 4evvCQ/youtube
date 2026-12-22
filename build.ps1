# Збирає channels.json, data/*/*.json і data/videos/*.json та вшиває їх в index.html
# (між /*DATA*/ і /*END*/), щоб сторінка відкривалася просто з файлу, без сервера.
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$ch = Get-Content "$root\channels.json" -Raw -Encoding utf8 | ConvertFrom-Json
$data = [ordered]@{}
$vparts = @()
$sparts = @()
$tparts = @()
foreach ($c in $ch.channels) {
  $merged = [ordered]@{}
  Get-ChildItem "$root\data\$($c.id)\*.json" | Sort-Object Name | ForEach-Object {
    $j = Get-Content $_.FullName -Raw -Encoding utf8 | ConvertFrom-Json
    foreach ($p in $j.PSObject.Properties) { $merged[$p.Name] = $p.Value }
  }
  $data[$c.id] = $merged
  $vf = "$root\data\videos\$($c.id).json"
  $raw = if (Test-Path $vf) { (Get-Content $vf -Raw -Encoding utf8).Trim() } else { "[]" }
  $sf = "$root\data\subs\$($c.id).json"
  $sraw = if (Test-Path $sf) { (Get-Content $sf -Raw -Encoding utf8).Trim() } else { "{}" }
  $sparts += '"' + $c.id + '":' + $sraw
  $tf = "$root\data\tiktok\$($c.id).json"
  $traw = if (Test-Path $tf) { (Get-Content $tf -Raw -Encoding utf8).Trim() } else { "{}" }
  $tparts += '"' + $c.id + '":' + $traw
  $vparts += '"' + $c.id + '":' + $raw
}
$base = [ordered]@{ channels = $ch.channels; data = $data } | ConvertTo-Json -Depth 8 -Compress
$json = $base.Substring(0, $base.Length - 1) + ',"videos":{' + ($vparts -join ',') + '},"subs":{' + ($sparts -join ',') + '},"tiktok":{' + ($tparts -join ',') + '}}'
$html = [IO.File]::ReadAllText("$root\index.html")
$html = [regex]::Replace($html, '/\*DATA\*/.*?/\*END\*/', { param($m) '/*DATA*/' + $json + '/*END*/' }, 'Singleline')
[IO.File]::WriteAllText("$root\index.html", $html, (New-Object Text.UTF8Encoding($false)))