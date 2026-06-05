import fs from 'fs';

const raw = fs.readFileSync('tools/banani-export-4H42LxvEOIVr.json', 'utf8').replace(/^\uFEFF/, '');
const env = JSON.parse(raw);
const data = JSON.parse(env.result.content[0].text);
console.log('keys:', Object.keys(data));
if (data.images) console.log('images', data.images);
if (data.assets) console.log('assets', data.assets);
if (data.media) console.log('media', data.media);

function walk(obj, path = '') {
  if (!obj || typeof obj !== 'object') return;
  for (const [k, v] of Object.entries(obj)) {
    const p = path ? `${path}.${k}` : k;
    if (typeof v === 'string' && (v.includes('firebasestorage') || v.includes('http'))) {
      console.log(p, v.slice(0, 120));
    }
    if (typeof v === 'object') walk(v, p);
  }
}
walk(data);
