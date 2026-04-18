const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..');
const envPath = path.join(root, '.env');

function read(filePath) {
  return fs.readFileSync(filePath, 'utf8');
}

function write(filePath, content) {
  fs.writeFileSync(filePath, content, 'utf8');
}

function parseEnv(content) {
  const values = {};
  for (const rawLine of content.split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith('#')) continue;
    const eq = line.indexOf('=');
    if (eq === -1) continue;
    const key = line.slice(0, eq).trim();
    const value = line.slice(eq + 1).trim();
    values[key] = value;
  }
  return values;
}

function replaceOne(content, regex, replacement, label) {
  if (!regex.test(content)) {
    throw new Error(`Cannot update ${label}`);
  }
  return content.replace(regex, replacement);
}

function main() {
  const env = parseEnv(read(envPath));
  const serverIp = env.SERVER_IP;
  const backendPort = env.BACKEND_PORT || '3000';

  if (!serverIp) {
    throw new Error('Cannot find SERVER_IP in .env');
  }

  const targets = [
    {
      path: path.join(root, 'figma', 'App.tsx'),
      label: 'React Native DEVICE_IP',
      regex: /const DEVICE_IP = '[^']*';/,
      replacement: `const DEVICE_IP = '${serverIp}';`,
    },
  ];

  for (const target of targets) {
    const original = read(target.path);
    const updated = replaceOne(original, target.regex, target.replacement, target.label);
    if (updated !== original) {
      write(target.path, updated);
      console.log(`Updated: ${path.relative(root, target.path)}`);
    } else {
      console.log(`No change: ${path.relative(root, target.path)}`);
    }
  }

  console.log('\nSync completed. Source of truth: .env');
  console.log(`CFG_SERVER_IP=${serverIp}`);
  console.log(`CFG_BACKEND_PORT=${backendPort}`);
}

main();
