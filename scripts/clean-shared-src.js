// Удаляет случайно скомпилированные .js из packages/shared/src (ломают Vite)
const fs = require('fs');
const path = require('path');

const srcDir = path.join(__dirname, '../packages/shared/src');

function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full);
    else if (entry.name.endsWith('.js')) {
      fs.unlinkSync(full);
      console.log(`Удалён: ${path.relative(srcDir, full)}`);
    }
  }
}

if (fs.existsSync(srcDir)) walk(srcDir);
