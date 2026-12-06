param([string]$d, [string]$outFile)
$names = @{}
foreach ($l in [IO.File]::ReadAllLines("$d\list.tsv", [Text.Encoding]::UTF8)) { $p = $l -split "`t"; $names[$p[0]] = $p[4] }
$nameList = New-Object System.Collections.Generic.List[string]
$nameIdx = @{}
$idx = New-Object System.Collections.Generic.List[int]
$ms = New-Object System.IO.MemoryStream
foreach ($l in [IO.File]::ReadAllLines("$d\fp.tsv")) {
  $p = $l -split "`t"; $nm = $names[$p[0]]
  if (-not $nm -or $p[1].Length -ne 288) { continue }
  if (-not $nameIdx.ContainsKey($nm)) { $nameIdx[$nm] = $nameList.Count; $nameList.Add($nm) }
  $idx.Add($nameIdx[$nm])
  for ($i = 0; $i -lt 288; $i += 2) { $ms.WriteByte([Convert]::ToByte($p[1].Substring($i, 2), 16)) }
}
$obj = [ordered]@{ v = 1; src = 'YGOPRODeck card images (fingerprints only) + ygoresources Japanese names'; names = $nameList.ToArray(); idx = $idx.ToArray(); fp = [Convert]::ToBase64String($ms.ToArray()) }
$json = $obj | ConvertTo-Json -Compress -Depth 3
[IO.File]::WriteAllText($outFile, $json, (New-Object Text.UTF8Encoding $false))
"names: $($nameList.Count), fingerprints: $($idx.Count), bytes: $((Get-Item $outFile).Length)"
