const TOKEN = process.env.BANANI_TOKEN?.startsWith('Bearer')
  ? process.env.BANANI_TOKEN
  : `Bearer ${process.env.BANANI_TOKEN}`;

const prompt =
  'mobile job matching app swipe interface dark pink UI showing worker profile card with name role and salary';

const headers = {
  Authorization: TOKEN,
  Accept: 'application/json',
  'Content-Type': 'application/json',
};

const bodies = [
  { prompt },
  { prompt, flowId: '4H42LxvEOIVr' },
  { prompt, ar: '9:16' },
  { text: prompt, aspectRatio: '9:16' },
];

const paths = [
  '/api/image',
  '/api/images',
  '/api/generate-image',
  '/api/ai/image',
  '/api/flows/4H42LxvEOIVr/generate-image',
  '/api/mcp/generate-image',
];

for (const path of paths) {
  for (const body of bodies) {
    try {
      const res = await fetch(`https://app.banani.co${path}`, {
        method: 'POST',
        headers,
        body: JSON.stringify(body),
      });
      const text = await res.text();
      if (res.status < 500) {
        console.log('POST', path, res.status, text.slice(0, 400));
      }
    } catch (e) {
      console.log(path, e.message);
    }
  }
}
