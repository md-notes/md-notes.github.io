# Incremental card dictionary update.
# Downloads the current card list + Japanese names, fingerprints only artworks not yet in data\fp.tsv,
# rebuilds ..\cards.json, deletes the downloaded images. Last line: RESULT CHANGED|NOCHANGE ...
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$d = Join-Path $here 'data'
$out = Join-Path (Split-Path -Parent $here) 'cards.json'
$ua = 'deck-notes-card-index/1.0'

Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class CardFp2 {
  public static string Fp(string path) {
    using (var bmp = new Bitmap(path)) {
      int W = bmp.Width, H = bmp.Height;
      var data = bmp.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
      int stride = data.Stride; byte[] px = new byte[stride * H];
      Marshal.Copy(data.Scan0, px, 0, px.Length); bmp.UnlockBits(data);
      var sb = new System.Text.StringBuilder(288);
      for (int gy = 0; gy < 6; gy++) for (int gx = 0; gx < 8; gx++) {
        double xa = W * (0.2 + 0.6 * gx / 8.0), xb = W * (0.2 + 0.6 * (gx + 1) / 8.0);
        double ya = H * (0.24 + 0.28 * gy / 6.0), yb = H * (0.24 + 0.28 * (gy + 1) / 6.0);
        long r = 0, g = 0, b = 0, n = 0;
        for (int y = (int)Math.Floor(ya); y < (int)Math.Ceiling(yb); y++)
          for (int x = (int)Math.Floor(xa); x < (int)Math.Ceiling(xb); x++) {
            int i = y * stride + x * 3; b += px[i]; g += px[i + 1]; r += px[i + 2]; n++; }
        sb.Append(((int)Math.Round((double)r / n)).ToString("x2"));
        sb.Append(((int)Math.Round((double)g / n)).ToString("x2"));
        sb.Append(((int)Math.Round((double)b / n)).ToString("x2"));
      }
      return sb.ToString();
    }
  }
}
'@

$wc = New-Object System.Net.WebClient
$wc.Headers['User-Agent'] = $ua
"downloading card list..."
$wc.DownloadFile('https://db.ygoprodeck.com/api/v7/cardinfo.php?misc=yes', "$d\cardinfo.json")
$wc.Headers['User-Agent'] = $ua
$wc.DownloadFile('https://db.ygoresources.com/data/idx/card/name/ja', "$d\ja.json")
& "$here\prep.ps1" -d $d

$have = @{}
if (Test-Path "$d\fp.tsv") { foreach ($l in [IO.File]::ReadAllLines("$d\fp.tsv")) { $have[($l -split "`t")[0]] = 1 } }
$ids = [IO.File]::ReadAllLines("$d\list.tsv", [Text.Encoding]::UTF8) | ForEach-Object { ($_ -split "`t")[0] } | Sort-Object -Unique
$todo = @($ids | Where-Object { -not $have.ContainsKey($_) })
"new artworks: $($todo.Count)"

$img = Join-Path $d 'img'; New-Item -ItemType Directory -Force $img | Out-Null
$added = New-Object System.Collections.Generic.List[string]; $fail = 0
foreach ($id in $todo) {
  $f = "$img\$id.jpg"
  try {
    $wc.Headers['User-Agent'] = $ua
    $wc.DownloadFile("https://images.ygoprodeck.com/images/cards_small/$id.jpg", $f)
    $added.Add("$id`t$([CardFp2]::Fp($f))")
  } catch { $fail++ }
  Remove-Item $f -ErrorAction SilentlyContinue
  Start-Sleep -Milliseconds 300
}
Remove-Item $img -Recurse -Force -ErrorAction SilentlyContinue
if ($added.Count) { [IO.File]::AppendAllLines("$d\fp.tsv", $added) }
"fingerprinted: $($added.Count), failed: $fail"

$before = if (Test-Path $out) { (Get-FileHash $out).Hash } else { '' }
& "$here\build.ps1" -d $d -outFile $out
Remove-Item "$d\cardinfo.json" -ErrorAction SilentlyContinue
$after = (Get-FileHash $out).Hash
if ($before -ne $after) { "RESULT CHANGED new=$($added.Count) failed=$fail" } else { "RESULT NOCHANGE failed=$fail" }

