$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$inputPath=[IO.Path]::GetFullPath((Join-Path $root 'delivery\Poyasnitelnaya_zapiska_DriftControl.docx'))
$outputPath=[IO.Path]::GetFullPath((Join-Path $root 'delivery\qa\report.pdf'))
$word=New-Object -ComObject Word.Application
$word.Visible=$false;$word.DisplayAlerts=0
$doc=$null
try {
  $doc=$word.Documents.Open($inputPath,$false,$true)
  Write-Output 'Opened for PDF rendering'
  $doc.ExportAsFixedFormat($outputPath,17,$false,0,0,1,1,0,$false,$true,0,$true,$true,$false)
  Write-Output 'PDF ready'
} finally {
  if($null -ne $doc){$doc.Close(0)}
  $word.Quit()
}
