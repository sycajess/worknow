const TOKEN = process.env.BANANI_TOKEN?.startsWith('Bearer')
  ? process.env.BANANI_TOKEN
  : `Bearer ${process.env.BANANI_TOKEN}`;

const headers = { Authorization: TOKEN, Accept: 'application/json', 'Content-Type': 'application/json' };

const paths = [
  '/api/image/generate',
  '/api/images/generate',
  '/api/reference-images',
  '/api/flows/4H42LxvEOIVr/export',
  '/api/flows/4H42LxvEOIVr/export/html',
  '/api/flows/4H42LxvEOIVr/export/images',
  '/api/flows/4H42LxvEOIVr/preview',
  '/api/flows/4H42LxvEOIVr/render',
  '/api/flows/4H42LxvEOIVr/version',
  '/api/flows/4H42LxvEOIVr/version/latest',
];

for (const path of paths) {
  for (const method of ['GET', 'POST']) {
    try {
      const res = await fetch(`https://app.banani.co${path}`, {
        method,
        headers,
        body: method === 'POST' ? JSON.stringify({ flowId: '4H42LxvEOIVr' }) : undefined,
      });
      const text = await res.text();
      if (res.status !== 404 && res.status !== 500) {
        console.log(method, path, res.status, text.slice(0, 300));
      }
      if (text.includes('firebasestorage')) {
        console.log('*** IMAGES ***', method, path);
        console.log(text.slice(0, 5000));
      }
    } catch (e) {
      // ignore
    }
  }
}
