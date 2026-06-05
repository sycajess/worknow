import fs from 'fs';
import path from 'path';

const exportPath = path.resolve('tools/banani-export-4H42LxvEOIVr.json');
const designRoot = path.resolve('design/banani/worknow-website');
const webSrc = path.resolve('worknow-web/src');

function stripBom(text) {
  return text.replace(/^\uFEFF/, '');
}

function transformSource(source) {
  let code = source;
  code = code.replace(/from '@components\//g, "from '@/components/");
  code = code.replace(/from '@global\//g, "from '@/global/");
  if (!code.includes("from '@/global/t'") && code.includes('t(')) {
    const importLine = "import { t } from '@/global/t';\n";
    const exportIdx = code.indexOf('export default');
    if (exportIdx > 0) {
      code = code.slice(0, exportIdx) + importLine + code.slice(exportIdx);
    } else {
      code = importLine + code;
    }
  }
  if (!code.includes("import React") && code.includes('jsx')) {
    code = "import React from 'react';\n" + code;
  }
  return code;
}

function writeFile(relPath, content, transform = false) {
  const body = transform ? transformSource(content) : content;
  for (const root of [designRoot, webSrc]) {
    const dest = path.join(root, relPath);
    fs.mkdirSync(path.dirname(dest), { recursive: true });
    fs.writeFileSync(dest, body, 'utf8');
  }
}

const raw = stripBom(fs.readFileSync(exportPath, 'utf8'));
const envelope = JSON.parse(raw);
const data = JSON.parse(envelope.result.content[0].text);

fs.mkdirSync(path.join(designRoot, 'screens'), { recursive: true });
fs.mkdirSync(path.join(designRoot, 'components'), { recursive: true });

fs.writeFileSync(
  path.join(designRoot, 'flow-meta.json'),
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

for (const design of data.designs) {
  const name = design.screenId.split('/').pop();
  writeFile(`pages/${name}`, design.source, true);
  fs.writeFileSync(
    path.join(designRoot, 'screens', name),
    `// ${design.screenName}\n${design.source}`,
    'utf8',
  );
}

for (const file of data.sharedFiles) {
  const rel = file.path.replace(/^\//, '');
  if (rel === 'style.css') {
    writeFile('banani-theme.css', file.content, false);
    continue;
  }
  writeFile(rel, file.content, rel.endsWith('.jsx'));
}

console.log(`Imported ${data.designs.length} screens, ${data.sharedFiles.length} shared files.`);
