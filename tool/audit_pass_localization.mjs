import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

// Read-only inventory of Dart display strings, including interpolations and
// adjacent string literals. It does not translate or rewrite application code.
export function dartStrings(source) {
  const tokens = []
  const commentEnd = i => source.startsWith('//', i)
    ? (source.indexOf('\n', i) < 0 ? source.length : source.indexOf('\n', i))
    : source.startsWith('/*', i) ? source.indexOf('*/', i + 2) + 2 : i
  function interpolation(i) {
    let depth = 1
    for (; i < source.length; i++) {
      if (source.startsWith('//', i) || source.startsWith('/*', i)) { i = commentEnd(i) - 1; continue }
      if (source[i] === "'" || source[i] === '"') { i = string(i, 1).end - 1; continue }
      if (source[i] === '{') depth++
      if (source[i] === '}' && --depth === 0) return i
    }
    throw new Error('Unclosed Dart interpolation')
  }
  function string(start, nesting = 0) {
    const quote = source[start]
    const marker = source.startsWith(quote.repeat(3), start) ? quote.repeat(3) : quote
    const raw = start > 0 && source[start - 1] === 'r' && !/[\w]/.test(source[start - 2] ?? '')
    let value = '', i = start + marker.length
    const expressions = []
    for (; i < source.length;) {
      if (source.startsWith(marker, i)) {
        const token = { start, end: i + marker.length, template: value, expressions, nesting }
        tokens.push(token)
        return token
      }
      if (!raw && source[i] === '\\') {
        const next = source[i + 1]
        value += ({ n: '\n', r: '\r', t: '\t' })[next] ?? next
        i += 2
        continue
      }
      if (!raw && source[i] === '$') {
        if (source[i + 1] === '{') {
          const end = interpolation(i + 2)
          expressions.push(source.slice(i + 2, end))
          value += `{arg${expressions.length - 1}}`
          i = end + 1
          continue
        }
        const match = source.slice(i + 1).match(/^[_a-zA-Z]\w*/)
        if (match) {
          expressions.push(match[0]); value += `{arg${expressions.length - 1}}`
          i += match[0].length + 1
          continue
        }
      }
      value += source[i++]
    }
    throw new Error('Unclosed Dart string')
  }
  for (let i = 0; i < source.length; i++) {
    if (source.startsWith('//', i) || source.startsWith('/*', i)) { i = commentEnd(i) - 1; continue }
    if (source[i] === "'" || source[i] === '"') i = string(i).end - 1
  }
  tokens.sort((a, b) => a.start - b.start)
  const groups = []
  for (const token of tokens) {
    const previous = groups.at(-1)
    if (previous && previous.nesting === token.nesting && /^\s*$/.test(source.slice(previous.end, token.start))) {
      const offset = previous.expressions.length
      previous.template += token.template.replace(/\{arg(\d+)\}/g, (_, n) => `{arg${Number(n) + offset}}`)
      previous.expressions.push(...token.expressions)
      previous.end = token.end
    } else groups.push({ ...token, expressions: [...token.expressions] })
  }
  return groups
}

export function inventory(area = 'ui') {
  const base = 'lib/src/features/pass_comparison'
  const files = area === 'sources'
    ? ['lib/src/features/settings/presentation/pass_data_sources_page.dart']
    : area === 'data'
      ? fs.readdirSync(`${base}/data`).filter(f => f.endsWith('.dart')).map(f => `${base}/data/${f}`)
      : ['presentation', 'domain'].flatMap(folder => fs.readdirSync(`${base}/${folder}`)
        .filter(f => f.endsWith('.dart') && !f.endsWith('.g.dart') && f !== 'pass_strings.dart')
        .map(f => `${base}/${folder}/${f}`))
  const unique = new Map()
  for (const file of files) {
    const text = fs.readFileSync(file, 'utf8')
    for (const token of dartStrings(text).filter(t => /[가-힣]/.test(t.template))) {
      const entry = unique.get(token.template) ?? { source: token.template, uses: [] }
      entry.uses.push({ file, line: text.slice(0, token.start).split('\n').length, expressions: token.expressions })
      unique.set(token.template, entry)
    }
  }
  return [...unique.values()].sort((a, b) => b.uses.length - a.uses.length || a.source.localeCompare(b.source))
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const area = process.argv.find(a => a.startsWith('--area='))?.slice(7) ?? 'ui'
  const items = inventory(area)
  if (process.argv.includes('--json')) process.stdout.write(JSON.stringify(items, null, 2))
  else if (process.argv.includes('--list')) items.forEach((e, i) => console.log(`${i}\t${e.uses.length}\t${JSON.stringify(e.source)}`))
  else console.log(JSON.stringify({ area, templates: items.length, uses: items.reduce((n, e) => n + e.uses.length, 0) }))
}
