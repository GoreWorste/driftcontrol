// Освобождает порт (Windows). CLI: node scripts/kill-port.js 3001
const { execSync } = require('child_process');

function freePort(port = '3001') {
  const killed = [];
  const self = String(process.pid);

  try {
    const out = execSync(`netstat -ano | findstr :${port} | findstr LISTENING`, { encoding: 'utf8' });
    const pids = new Set(
      out
        .split('\n')
        .map((line) => line.trim().split(/\s+/).pop())
        .filter((pid) => pid && pid !== '0' && pid !== self),
    );

    for (const pid of pids) {
      try {
        execSync(`taskkill /PID ${pid} /F`, { stdio: 'ignore' });
        killed.push(pid);
      } catch {
        /* ignore */
      }
    }
  } catch {
    /* порт свободен */
  }

  return killed;
}

if (require.main === module) {
  const port = process.argv[2] || '3001';
  for (const pid of freePort(port)) {
    console.log(`Порт ${port}: остановлен процесс ${pid}`);
  }
}

module.exports = { freePort };
