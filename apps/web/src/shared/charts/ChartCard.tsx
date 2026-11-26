import { useRef, useState } from 'react';
import { Download } from 'lucide-react';
import { Card } from '../ui/Card';

export function ChartCard({ title, children, className = '' }: {
  title: string;
  children: React.ReactNode;
  className?: string;
}) {
  const chartRef = useRef<HTMLDivElement>(null);
  const [exportError, setExportError] = useState(false);
  const exportPng = () => {
    const svg = chartRef.current?.querySelector('svg');
    if (!svg) { setExportError(true); return; }
    setExportError(false);
    const rect = svg.getBoundingClientRect();
    const width = Math.max(1, Math.round(rect.width * 2));
    const height = Math.max(1, Math.round(rect.height * 2));
    const clone = svg.cloneNode(true) as SVGSVGElement;
    clone.setAttribute('xmlns', 'http://www.w3.org/2000/svg');
    clone.setAttribute('width', String(width)); clone.setAttribute('height', String(height));
    const source = new Blob([new XMLSerializer().serializeToString(clone)], { type: 'image/svg+xml;charset=utf-8' });
    const sourceUrl = URL.createObjectURL(source);
    const image = new Image();
    image.onload = () => {
      const canvas = document.createElement('canvas'); canvas.width = width; canvas.height = height;
      const context = canvas.getContext('2d');
      if (!context) { URL.revokeObjectURL(sourceUrl); setExportError(true); return; }
      context.fillStyle = '#ffffff'; context.fillRect(0, 0, width, height); context.drawImage(image, 0, 0, width, height);
      canvas.toBlob((blob) => {
        URL.revokeObjectURL(sourceUrl);
        if (!blob) { setExportError(true); return; }
        const link = document.createElement('a'); link.href = URL.createObjectURL(blob);
        link.download = `${title.toLowerCase().replace(/[^a-z0-9а-я]+/gi, '-')}.png`; link.click(); URL.revokeObjectURL(link.href);
      }, 'image/png');
    };
    image.onerror = () => { URL.revokeObjectURL(sourceUrl); setExportError(true); };
    image.src = sourceUrl;
  };
  return (
    <Card title={title} hover={false} className={className} action={<button aria-label={`Скачать график «${title}» в PNG`} title="Скачать PNG" onClick={exportPng} className="rounded-lg p-2 text-muted hover:bg-asphalt hover:text-brand"><Download size={16} /></button>}>
      <div ref={chartRef} className="h-64 w-full">{children}</div>
      {exportError && <p role="alert" className="mt-1 text-xs text-danger">Не удалось экспортировать график в PNG.</p>}
    </Card>
  );
}
