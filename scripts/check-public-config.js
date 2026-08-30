'use strict';

const fs = require('node:fs');
const path = require('node:path');

const envPath = path.join(__dirname, '..', '.env');
let raw = '';
try {
  raw = fs.readFileSync(envPath, 'utf8');
} catch {
  console.error('  [ERROR] ไม่พบไฟล์ .env');
  process.exit(1);
}

const values = {};
for (const line of raw.split(/\r?\n/)) {
  const match = /^\s*([A-Z0-9_]+)\s*=\s*(.*)$/i.exec(line);
  if (!match) continue;
  values[match[1]] = match[2].trim().replace(/^["']|["']$/g, '');
}

const password = values.LIVEBMKODE_ADMIN_PASSWORD || '';
if (!password || password === 'LiveBMKode@2026' || password.length < 12) {
  console.error('');
  console.error('  [BLOCKED] ยังไม่อนุญาตให้เปิดหน้าแอดมินสู่อินเทอร์เน็ต');
  console.error('  กรุณาแก้ LIVEBMKODE_ADMIN_PASSWORD ในไฟล์ .env');
  console.error('  ใช้รหัสใหม่อย่างน้อย 12 ตัวอักษร และห้ามใช้ LiveBMKode@2026');
  console.error('');
  process.exit(1);
}

if (!values.MONGODB_URI) {
  console.error('  [ERROR] ไม่พบ MONGODB_URI ในไฟล์ .env');
  process.exit(1);
}

console.log('  Public configuration check passed.');
