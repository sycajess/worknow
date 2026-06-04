import fs from 'fs';
import path from 'path';

const sources = [
  {
    file: path.resolve(
      'C:/Users/user/.cursor/projects/c-Users-user-Desktop-worknow/agent-tools/2188c1a3-b86c-454a-b3c1-c1cc711e0b32.txt',
    ),
    folder: 'worknow-hiring-app',
  },
  {
    file: path.resolve(
      'C:/Users/user/.cursor/projects/c-Users-user-Desktop-worknow/agent-tools/1f8c5541-051e-4f9c-9892-2570af83d3db.txt',
    ),
    folder: 'swipehire',
  },
];

const outRoot = path.resolve('design/banani');
let totalScreens = 0;

for (const { file, folder } of sources) {
  if (!fs.existsSync(file)) {
    console.warn('Missing:', file);
    continue;
  }
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  const flowDir = path.join(outRoot, folder);
  fs.mkdirSync(path.join(flowDir, 'screens'), { recursive: true });
  fs.mkdirSync(path.join(flowDir, 'components'), { recursive: true });
  fs.writeFileSync(
    path.join(flowDir, 'flow-meta.json'),
    JSON.stringify(
      {
        flow: data.flow,
        screenCount: data.designs.length,
        screens: data.designs.map((d) => ({
          file: d.screenId.split('/').pop(),
          name: d.screenName,
          id: d.screenId,
        })),
      },
      null,
      2,
    ),
  );

  for (const d of data.designs) {
    const name = d.screenId.split('/').pop();
    const header =
      `// Banani export: ${d.screenName}\n` +
      `// screenId: ${d.screenId}\n` +
      `// genType: ${d.genType ?? ''}\n\n`;
    fs.writeFileSync(path.join(flowDir, 'screens', name), header + d.source);
    totalScreens++;
  }

  if (data.sharedFiles) {
    for (const sf of data.sharedFiles) {
      const rel = sf.path.replace(/^\//, '');
      const dest = path.join(flowDir, rel);
      fs.mkdirSync(path.dirname(dest), { recursive: true });
      fs.writeFileSync(dest, sf.content);
    }
  }

  console.log(`Exported ${data.designs.length} screens → ${flowDir}`);
}

console.log(`Total screens: ${totalScreens}`);
