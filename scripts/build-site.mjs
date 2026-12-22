// Builds every lesson into <out>/<lesson-dir>/ and writes <out>/index.html.
// Usage: node scripts/build-site.mjs <base> [outDir]
//   base:   public URL prefix of the site, e.g. /blockchain-wednesdays/main/
import { readdirSync, readFileSync, writeFileSync, mkdirSync, rmSync } from 'node:fs'
import { execFileSync } from 'node:child_process'
import { resolve, join } from 'node:path'

const rawBase = process.argv[2]
if (!rawBase) {
  console.error('Usage: node scripts/build-site.mjs <base> [outDir]')
  process.exit(1)
}
const base = '/' + rawBase.replace(/^\/+|\/+$/g, '') + '/'
const out = resolve(process.argv[3] ?? 'site')
const lessonsDir = resolve('lessons')

const lessons = readdirSync(lessonsDir, { withFileTypes: true })
  .filter((d) => d.isDirectory() && /^\d\d-/.test(d.name))
  .map((d) => d.name)
  .sort()

rmSync(out, { recursive: true, force: true })
mkdirSync(out, { recursive: true })

const escapeHtml = (s) =>
  s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;')

const items = []
for (const name of lessons) {
  const slides = join(lessonsDir, name, 'slides.md')
  const title = readFileSync(slides, 'utf8').match(/^title:\s*"?(.*?)"?\s*$/m)?.[1] ?? name
  console.log(`\n== Building ${name}`)
  execFileSync(
    'npx',
    ['slidev', 'build', slides, '--base', `${base}${name}/`, '--out', join(out, name)],
    { stdio: 'inherit' },
  )
  items.push(`<li><a href="./${name}/">${escapeHtml(title)}</a></li>`)
}

writeFileSync(
  join(out, 'index.html'),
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
<ul>
${items.join('\n')}
</ul>
</body>
</html>
`,
)
console.log(`\nSite written to ${out}`)
