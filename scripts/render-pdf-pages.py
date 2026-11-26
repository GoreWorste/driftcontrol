from pathlib import Path
import pypdfium2 as pdfium
root=Path(__file__).resolve().parents[1]/'delivery/qa'
pdf=pdfium.PdfDocument(str(root/'report.pdf'))
for i,page in enumerate(pdf):
    bitmap=page.render(scale=1.6)
    bitmap.to_pil().copy().save(root/f'page-{i+1}.png')
    bitmap.close();page.close()
print('PDF pages rendered:',len(pdf))
