#!/usr/bin/env node

const fs = require('fs');
const path = require('path');

const repoRoot = path.resolve(__dirname, '..');
const targetPath = path.join(
  repoRoot,
  'oh_modules/.ohpm/@ohos+hypium@1.0.6/oh_modules/@ohos/hypium/src/main/module/coverage/coverageCollect.js'
);

const oldSnippet = [
  '    for (let count = 0; count <= maxCount; count++) {',
  '        await SysTestKit.print(`${OHOS_REPORT_COVERAGE_DATA} ${strJson.substring(count * maxLen, (count + 1) * maxLen)}`);',
  '    }'
].join('\n');

const newSnippet = [
  '    for (let count = 0; count <= maxCount; count++) {',
  '        // Local previewer mocks printSync(), so emit the payload to the console as well.',
  '        const message = `${OHOS_REPORT_COVERAGE_DATA} ${strJson.substring(count * maxLen, (count + 1) * maxLen)}`;',
  '        console.info(message);',
  '        await SysTestKit.print(message);',
  '    }'
].join('\n');

if (!fs.existsSync(targetPath)) {
  console.error(`Hypium coverage file not found: ${targetPath}`);
  process.exit(1);
}

const source = fs.readFileSync(targetPath, 'utf8');
if (source.includes('console.info(message);')) {
  console.log('Hypium local test coverage workaround is already applied.');
  process.exit(0);
}

if (!source.includes(oldSnippet)) {
  console.error('Unexpected coverageCollect.js contents. Patch was not applied.');
  process.exit(1);
}

fs.writeFileSync(targetPath, source.replace(oldSnippet, newSnippet), 'utf8');
console.log(`Applied Hypium local test coverage workaround to ${targetPath}`);
