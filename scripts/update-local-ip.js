const os = require('os');
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const root = path.resolve(__dirname, '..');
const envPath = path.join(root, '.env');
const syncScriptPath = path.join(root, 'scripts', 'sync-runtime-config.js');

function isPrivateIpv4(ip) {
  if (!ip || typeof ip !== 'string') return false;
  if (/^10\./.test(ip)) return true;
  if (/^192\.168\./.test(ip)) return true;
  const match = ip.match(/^172\.(\d{1,3})\./);
  if (!match) return false;
  const secondOctet = Number(match[1]);
  return secondOctet >= 16 && secondOctet <= 31;
}

function getPreferredLocalIp() {
  const interfaces = os.networkInterfaces();
  const candidates = [];

  for (const [name, addrs] of Object.entries(interfaces)) {
    for (const addr of addrs || []) {
      if (addr.family !== 'IPv4' || addr.internal) continue;
      if (!isPrivateIpv4(addr.address)) continue;

      const score =
        (/wi-?fi|wlan|wireless/i.test(name) ? 100 : 0) +
        (/ethernet|eth/i.test(name) ? 50 : 0);

      candidates.push({ ip: addr.address, name, score });
    }
  }

  if (candidates.length === 0) return null;

  candidates.sort((a, b) => b.score - a.score);
  return candidates[0].ip;
}

function updateEnvServerIp(ip) {
  const original = fs.readFileSync(envPath, 'utf8');
  const pattern = /^(SERVER_IP=).*$/m;

  if (!pattern.test(original)) {
    throw new Error('Cannot find SERVER_IP in .env');
  }

  const updated = original.replace(pattern, `$1${ip}`);

  if (updated !== original) {
    fs.writeFileSync(envPath, updated, 'utf8');
    console.log(`Updated SERVER_IP -> ${ip}`);
  } else {
    console.log(`SERVER_IP already ${ip}`);
  }
}

function runSyncScript() {
  const result = spawnSync(process.execPath, [syncScriptPath], {
    cwd: root,
    stdio: 'inherit',
  });

  if (result.status !== 0) {
    throw new Error('sync-runtime-config.js failed');
  }
}

function main() {
  const ip = getPreferredLocalIp();

  if (!ip) {
    console.warn('No private IPv4 interface found. Keep existing CFG_SERVER_IP.');
    runSyncScript();
    return;
  }

  updateEnvServerIp(ip);
  runSyncScript();
}

main();
