param([int]$FirstPage=1,[int]$LastPage=1000)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root=Split-Path $PSScriptRoot -Parent
$output=Join-Path $root 'delivery/qa'
New-Item -ItemType Directory -Force $output | Out-Null
$word=New-Object -ComObject Word.Application
$word.Visible=$false
$word.DisplayAlerts=0
$doc=$null
try {
  $doc=$word.Documents.Open((Join-Path $root 'delivery/Poyasnitelnaya_zapiska_DriftControl.docx'),$false,$false)
  $doc.UpdateStylesOnOpen=$false
  $doc.ActiveWindow.View.Type=3
  $doc.Repaginate()
  foreach($contents in $doc.TablesOfContents){$contents.Update()}
  $doc.Save()
  $doc.Repaginate()
  $pages=$doc.ActiveWindow.Panes.Item(1).Pages
  Write-Output "Pages: $($pages.Count)"
  for($i=$FirstPage;$i -le [Math]::Min($pages.Count,$LastPage);$i++) {
    [byte[]]$bits=$pages.Item($i).EnhMetaFileBits
    $stream=New-Object IO.MemoryStream(,$bits)
    $emf=[Drawing.Image]::FromStream($stream)
    $bitmap=New-Object Drawing.Bitmap(1190,1684)
    $graphics=[Drawing.Graphics]::FromImage($bitmap)
    $graphics.Clear([Drawing.Color]::White)
    $graphics.DrawImage($emf,0,0,1190,1684)
    $bitmap.Save((Join-Path $output "page-$i.png"),[Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose();$bitmap.Dispose();$emf.Dispose();$stream.Dispose()
    Write-Output "Rendered $i"
  }
} finally {
  if($null -ne $doc){$doc.Close(0)}
  $word.Quit()
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($word)
}
