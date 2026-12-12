// Local synthetic UI smoke test. No real credentials or Supabase traffic.
import assert from 'node:assert/strict'
import { spawn } from 'node:child_process'
import { createServer } from 'node:net'
import { createRequire } from 'node:module'
import { mkdir } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'

const require = createRequire(import.meta.url)
const { chromium } = require(require.resolve('playwright', {
  paths: [process.env.IC_CARD_PLAYWRIGHT_MODULE_PATH ?? process.cwd()],
}))
const probe = createServer()
await new Promise(resolve => probe.listen(0, '127.0.0.1', resolve))
const port = probe.address().port
await new Promise(resolve => probe.close(resolve))
const origin = `http://127.0.0.1:${port}`
const server = spawn(process.execPath, [fileURLToPath(new URL('../server.mjs', import.meta.url))], {
  env: { ...process.env, IC_CARD_ADMIN_PORT: String(port) }, windowsHide: true,
  stdio: ['ignore', 'pipe', 'pipe'],
})
let browser
try {
  await new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error('local server startup timeout')), 10000)
    server.stdout.once('data', () => { clearTimeout(timer); resolve() })
    server.once('error', e => { clearTimeout(timer); reject(e) })
    server.once('exit', code => { clearTimeout(timer); reject(new Error(`local server exited: ${code}`)) })
  })
  browser = await chromium.launch({ headless: true,
    ...(process.env.IC_CARD_BROWSER_CHANNEL ? { channel: process.env.IC_CARD_BROWSER_CHANNEL } : {}),
  })
  const context = await browser.newContext({ viewport: { width: 1440, height: 1000 } })
  await context.addInitScript(() => sessionStorage.setItem('ic-card-admin-session', JSON.stringify({
    accessToken: 'LOCAL_SYNTHETIC_TEST_TOKEN', email: 'synthetic-admin@example.test',
  })))
  const support = [
    { id: '12345678-1234-4234-8234-123456789012', category: 'BRAND_UNKNOWN',
      created_at: '2026-10-26T00:00:00Z', review_status: 'RECEIVED', review_note: '',
      report_payload: { expectedBrand: 'Kitaca', description: '<img src=x onerror=alert(1)>',
        appVersion: '1.0.0 (1)', platform: 'android', osVersion: 'Android 15', consentVersion: '2026-10-26-v1',
        diagnostics: { technology: 'NFC-F', initial_system_code: '0003', pmm: '053143454682B7FF',
          system_codes: ['0003'], system_code_status: 'ok', system_code_issue: null,
          service_probe: { status: 'partial', issue: 'platform_error', presence: { '208B': 'present', '20CB': 'unknown', '9888': 'absent' } } } } },
    { id: '12345678-1234-4234-8234-123456789013', category: 'UNREADABLE',
      created_at: '2026-10-25T00:00:00Z', review_status: 'REVIEWING', review_note: '',
      report_payload: { expectedBrand: '다른 카드', diagnostics: { scan_failure: 'unsupportedTag' } } },
  ]
  let supportLoads = 0, historyPatches = 0, supportPatches = 0
  let holdNextLoad = false, releaseLoad, markLoadStarted
  const heldLoadStarted = new Promise(resolve => { markLoadStarted = resolve })
  const errors = []
  await context.route('**/*', async route => {
    const request = route.request(), url = new URL(request.url())
    if (request.url().startsWith(origin)) return route.continue()
    if (!url.pathname.endsWith('/issue-report-admin')) return route.abort()
    assert.equal(request.headers().authorization, 'Bearer LOCAL_SYNTHETIC_TEST_TOKEN')
    if (url.searchParams.get('queue') !== 'card-support') {
      if (request.method() === 'PATCH') historyPatches++
      return route.fulfill({ json: { reports: [], count: 0 } })
    }
    if (request.method() === 'PATCH') {
      supportPatches++
      const body = request.postDataJSON()
      const target = support.find(r => r.id === body.id)
      assert.ok(target)
      target.review_status = body.reviewStatus; target.review_note = body.reviewNote
      target.resolved_at = body.reviewStatus === 'RESOLVED' ? '2026-10-26T01:00:00Z' : null
      return route.fulfill({ json: { report: target } })
    }
    supportLoads++
    if (holdNextLoad) {
      holdNextLoad = false
      markLoadStarted()
      await new Promise(resolve => { releaseLoad = resolve })
    }
    const rows = support.filter(r => (!url.searchParams.get('status') || r.review_status === url.searchParams.get('status')) &&
      (!url.searchParams.get('category') || r.category === url.searchParams.get('category')))
    return route.fulfill({ json: { reports: rows, count: rows.length } })
  })
  const page = await context.newPage()
  page.on('pageerror', error => errors.push(error.message))
  await page.goto(origin)
  await page.locator('#history-tab').waitFor()
  assert.equal(await page.locator('#history-queue').isVisible(), true)
  await page.locator('#history-tab').focus(); await page.keyboard.press('End')
  await page.locator('#support-list .report-content').first().waitFor()
  assert.equal(await page.locator('#support-tab').getAttribute('aria-selected'), 'true')
  assert.equal(await page.locator('#history-queue').isVisible(), false)
  await page.locator('#support-list .report-content').first().click()
  await page.locator('#support-detail').waitFor()
  assert.ok((await page.locator('#support-fields').innerText()).includes('<img src=x onerror=alert(1)>'))
  assert.equal(await page.locator('#support-detail img').count(), 0)
  assert.ok((await page.locator('#support-services').innerText()).includes('확인 불가'))
  await page.locator('#support-note').fill('합성 검증 메모')
  for (const status of ['REVIEWING', 'RESOLVED', 'RECEIVED']) {
    await page.locator('#support-review-status').selectOption(status)
    await page.locator('#support-save').click()
    await page.locator('#support-notice').filter({ hasText: '저장했습니다' }).waitFor()
  }
  assert.equal(supportPatches, 3); assert.equal(historyPatches, 0)
  assert.equal(support[0].resolved_at, null)
  await page.locator('#support-category-filter').selectOption('UNREADABLE')
  await page.waitForFunction(() => document.getElementById('support-count').textContent.includes('전체 1건'))
  await page.locator('#support-category-filter').selectOption('')
  await page.waitForFunction(() => document.querySelectorAll('#support-list .report-content').length === 2)
  await page.locator('#support-list .report-content').first().click()
  const preview = fileURLToPath(new URL('../../.dart_tool/admin_support_preview/', import.meta.url))
  await mkdir(preview, { recursive: true })
  await page.evaluate(() => scrollTo(0, 0))
  await page.screenshot({ path: `${preview}/desktop.png` })
  await page.setViewportSize({ width: 390, height: 844 })
  assert.equal(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth), true)
  await page.screenshot({ path: `${preview}/mobile.png` })
  await page.locator('#history-tab').click()
  assert.equal(await page.locator('#history-queue').isVisible(), true)
  await page.locator('#support-tab').click()
  await page.locator('#support-list .report-content').first().waitFor()
  holdNextLoad = true
  await page.locator('#refresh-button').click()
  await heldLoadStarted
  await page.locator('#logout-button').click()
  releaseLoad()
  await page.waitForTimeout(150)
  assert.equal(await page.locator('#login-view').isVisible(), true)
  assert.equal(await page.locator('#support-json').textContent(), '')
  assert.equal(await page.evaluate(() => sessionStorage.getItem('ic-card-admin-session')), null)
  assert.equal(errors.length, 0, errors.join('\n'))
  assert.ok(supportLoads >= 3)
  console.log('PASS: tabs/keyboard, isolated queries, details/XSS, status/note/reopen, filters, narrow layout, logout/late-response cleanup; no external traffic')
  console.log(`Previews: ${preview}`)
} finally {
  if (browser) await browser.close()
  if (server.exitCode === null) {
    const exited = new Promise(resolve => server.once('exit', resolve))
    server.kill()
    await exited
  }
}
