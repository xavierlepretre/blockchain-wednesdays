// Writes <dir>/index.html listing every version folder (main, tags) found in <dir>.
// Usage: node scripts/build-versions-index.mjs <dir>
import { readdirSync, writeFileSync } from 'node:fs'
import { resolve, join } from 'node:path'

const dir = resolve(process.argv[2] ?? '.')
const versions = readdirSync(dir, { withFileTypes: true })
  .filter((d) => d.isDirectory() && !d.name.startsWith('.'))
  .map((d) => d.name)
  .sort((a, b) => a.localeCompare(b, undefined, { numeric: true }))
  .reverse() // newest tags first

// "main" always on top
const ordered = [...versions.filter((v) => v === 'main'), ...versions.filter((v) => v !== 'main')]
const escapeHtml = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')

writeFileSync(
  join(dir, 'index.html'),
  `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Blockchain Wednesdays</title>
<style>body{font-family:system-ui,sans-serif;max-width:42rem;margin:3rem auto;padding:0 1rem;line-height:1.7}</style>
</head>
<body>
<h1>Blockchain Wednesdays</h1>
<p>Available versions:</p>
<ul>
${ordered.map((v) => `<li><a href="./${encodeURIComponent(v)}/">${escapeHtml(v)}</a></li>`).join('\n')}
</ul>
</body>
</html>
`,
)
console.log(`Versions index written for: ${ordered.join(', ')}`)
