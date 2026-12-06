param([string]$d)
$ci = [IO.File]::ReadAllText("$d\cardinfo.json") | ConvertFrom-Json
$ja = [IO.File]::ReadAllText("$d\ja.json", [Text.Encoding]::UTF8) | ConvertFrom-Json
# konami id -> japanese name
$k2n = @{}
# several forms per card (official name and kana reading): keep the one with the largest share of non-hiragana characters
$hiraRe = New-Object regex ('[' + [char]0x3041 + '-' + [char]0x309F + ']')
$kanaRe = New-Object regex ('[' + [char]0x3041 + '-' + [char]0x30FF + ']')
function Get-NameScore([string]$s) { if (-not $s) { return -1 }; $h = $hiraRe.Matches($s).Count; $other = $s.Length - $kanaRe.Matches($s).Count; return [math]::Round(($s.Length - $h) / $s.Length, 4) * 1000 + $other }
foreach ($p in $ja.PSObject.Properties) { foreach ($k in $p.Value) { $k = [int]$k
  if (-not $k2n.ContainsKey($k) -or (Get-NameScore $p.Name) -gt (Get-NameScore $k2n[$k])) { $k2n[$k] = $p.Name } } }
$rows = New-Object System.Collections.Generic.List[string]
$names = 0; $miss = 0
foreach ($c in $ci.data) {
  $kid = $null
  if ($c.misc_info -and $c.misc_info[0].konami_id) { $kid = [int]$c.misc_info[0].konami_id }
  $nm = $null
  if ($kid -and $k2n.ContainsKey($kid)) { $nm = $k2n[$kid] }
  if (-not $nm) { $miss++; continue }
  $names++
  $md = 0; if ($c.misc_info[0].formats -contains 'Master Duel') { $md = 1 }
  $ft = [string]$c.frameType
  foreach ($im in $c.card_images) { $rows.Add("$($im.id)`t$($c.id)`t$md`t$ft`t$nm") }
}
[IO.File]::WriteAllLines("$d\list.tsv", $rows, (New-Object Text.UTF8Encoding $false))
"cards with ja name: $names, missing: $miss, images: $($rows.Count)"
