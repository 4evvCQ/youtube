# Збирає channels.json і data/*/*.json і вшиває їх в index.html (між /*DATA*/ і /*END*/),
# щоб сторінка відкривалася просто з файлу, без сервера.
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$ch = Get-Content "$root\channels.json" -Raw -Encoding utf8 | ConvertFrom-Json
$data = [ordered]@{}
foreach ($c in $ch.channels) {
  $merged = [ordered]@{}
  Get-ChildItem "$root\data\$($c.id)\*.json" | Sort-Object Name | ForEach-Object {
    $j = Get-Content $_.FullName -Raw -Encoding utf8 | ConvertFrom-Json
    foreach ($p in $j.PSObject.Properties) { $merged[$p.Name] = $p.Value }
  }
  $data[$c.id] = $merged
}
$json = [ordered]@{ channels = $ch.channels; data = $data } | ConvertTo-Json -Depth 8 -Compress
$html = [IO.File]::ReadAllText("$root\index.html")
$html = [regex]::Replace($html, '/\*DATA\*/.*?/\*END\*/', { param($m) '/*DATA*/' + $json + '/*END*/' }, 'Singleline')
[IO.File]::WriteAllText("$root\index.html", $html, (New-Object Text.UTF8Encoding($false)))
