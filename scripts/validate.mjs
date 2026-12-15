#!/usr/bin/env node
// Validate this skills repo. No dependencies.
// Usage: node scripts/validate.mjs

import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs'
import { join, dirname, resolve } from 'node:path'

const root = resolve(dirname(new URL(import.meta.url).pathname), '..')
const errors = []
const warnings = []

const skillDirs = readdirSync(root)
  .filter((name) => !name.startsWith('.') && statSync(join(root, name)).isDirectory())
  .filter((name) => existsSync(join(root, name, 'SKILL.md')))

const allDirs = readdirSync(root).filter(
  (name) => !name.startsWith('.') && statSync(join(root, name)).isDirectory(),
)
const supportDirs = new Set(['scripts', 'shots'])

for (const dir of allDirs) {
  if (supportDirs.has(dir)) continue
  if (!existsSync(join(root, dir, 'SKILL.md'))) warnings.push(`${dir}/ has no SKILL.md`)
}

const listed = new Set()
for (const skill of skillDirs) {
  const file = join(root, skill, 'SKILL.md')
  const text = readFileSync(file, 'utf8')
  const rel = `${skill}/SKILL.md`

  const fm = text.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n/)
  if (!fm) {
    errors.push(`${rel}: missing frontmatter`)
    continue
  }

  const name = fm[1].match(/^name:\s*(.+)$/m)?.[1]?.trim().replace(/^["']|["']$/g, '')
  if (!name) errors.push(`${rel}: missing name`)
  else if (name !== skill) errors.push(`${rel}: name "${name}" does not match directory "${skill}"`)

  const description = fm[1].match(/^description:\s*(.+)$/m)?.[1]?.trim()
  if (!description) errors.push(`${rel}: missing description`)
  else if (description.length > 400) {
    warnings.push(`${rel}: description is ${description.length} chars; keep it under 400`)
  }

  const fences = text.split('\n').filter((line) => line.trimStart().startsWith('```')).length
  if (fences % 2 !== 0) errors.push(`${rel}: unbalanced code fence (${fences} fence lines)`)

  for (const match of text.matchAll(/\]\(([^)\s]+)\)/g)) {
    const target = match[1]
    if (/^(https?:|mailto:|#)/.test(target)) continue
    const path = target.split('#')[0]
    if (!path) continue
    const resolved = resolve(dirname(file), path)
    if (!existsSync(resolved)) errors.push(`${rel}: broken link ${target}`)
  }

  listed.add(skill)
}

const readme = readFileSync(join(root, 'README.md'), 'utf8')
for (const skill of skillDirs) {
  if (!readme.includes(`\`${skill}\``)) errors.push(`README.md: no table row for "${skill}"`)
}

for (const retired of ['planner', 'prove-it', 'greak', 'encase', 'fix-it-all', 'audit-before-build', 'writing-great-skills']) {
  for (const skill of skillDirs) {
    const text = readFileSync(join(root, skill, 'SKILL.md'), 'utf8')
    if (new RegExp(`\`${retired}\``).test(text)) {
      errors.push(`${skill}/SKILL.md: refers to removed skill "${retired}"`)
    }
  }
}

const manifest = join(root, '.claude-plugin', 'plugin.json')
if (existsSync(manifest)) {
  const json = JSON.parse(readFileSync(manifest, 'utf8'))
  const declared = new Set((json.skills ?? []).map((p) => p.replace(/^\.\//, '')))
  for (const skill of skillDirs) if (!declared.has(skill)) errors.push(`plugin.json: missing ${skill}`)
  for (const skill of declared) if (!skillDirs.includes(skill)) errors.push(`plugin.json: unknown ${skill}`)
} else {
  warnings.push('no .claude-plugin/plugin.json')
}

console.log(`checked ${skillDirs.length} skills`)
for (const w of warnings) console.log(`warn  ${w}`)
for (const e of errors) console.log(`error ${e}`)
if (errors.length) process.exit(1)
