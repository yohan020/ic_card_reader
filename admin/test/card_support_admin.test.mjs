import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { listCardSupportReports, sanitizeSupportReport, updateCardSupportReport,
  validateSupportReview } from '../../supabase/functions/issue-report-admin/card_support_admin.mjs'
import { filterSupportReports, presenceLabels, supportDiagnosticFields } from '../src/card-support-domain.mjs'

const id = '12345678-1234-4234-8234-123456789012'
const row = () => ({ id, category: 'BRAND_UNKNOWN', review_status: 'RECEIVED',
  reporter_auth_user_id: 'DO_NOT_RETURN_REPORTER_ID', secret: 'DO_NOT_RETURN_RAW',
  report_payload: { expectedBrand: 'Kitaca', description: '<img src=x onerror=alert(1)>',
    idm: 'DO_NOT_RETURN_CARD_ID', history: ['DO_NOT_RETURN_HISTORY'],
    diagnostics: { technology: 'NFC-F', pmm: '053143454682B7FF',
      initial_system_code: '0003', system_code_status: 'ok', system_codes: ['0003'],
      rawResponse: 'DO_NOT_RETURN_RESPONSE', service_probe: { status: 'partial',
        presence: { '208B': 'present', '20CB': 'unknown', idm: 'DO_NOT_RETURN_NESTED' } } } } })

test('admin support output is recursively allowlisted and distinguishes unknown', () => {
  const result = sanitizeSupportReport(row())
  assert.doesNotMatch(JSON.stringify(result), /DO_NOT_RETURN/)
  assert.equal(result.report_payload.diagnostics.service_probe.presence['20CB'], 'unknown')
  assert.equal(result.report_payload.diagnostics.service_probe.presence['9888'], 'unknown')
  assert.equal(result.report_payload.description, '<img src=x onerror=alert(1)>')
  assert.equal(result.reporter_auth_user_id, undefined)
})
test('support review accepts exactly status and note, no legacy/bulk/spoofed admin fields', () => {
  const valid = { id, reviewStatus: 'RESOLVED', reviewNote: '완료' }
  assert.equal(validateSupportReview(valid), null)
  for (const invalid of [null, [], { ...valid, id: 'wrong' },
    { ...valid, reviewStatus: 'APPLIED' }, { ...valid, reviewNote: 'a'.repeat(2001) },
    { ...valid, reviewerId: id }, { ...valid, ids: [id] }, { ...valid, action: 'blockReporter' }]) {
    assert.notEqual(validateSupportReview(invalid), null)
  }
})
test('support list uses aggregated RPC, bounded filters and true total count', async () => {
  let call
  const client = { rpc: async (name, args) => { call = { name, args }; return { data: { reports: [row()], count: 1200 }, error: null } } }
  const response = await listCardSupportReports(new Request('https://example.test/?queue=card-support&status=REVIEWING&category=BRAND_UNKNOWN&limit=999'), client)
  assert.equal(response.status, 200)
  assert.equal(call.name, 'admin_list_card_support_reports')
  assert.deepEqual(call.args, { p_limit: 200, p_review_status: 'REVIEWING', p_category: 'BRAND_UNKNOWN' })
  const body = await response.json()
  assert.equal(body.count, 1200)
  assert.doesNotMatch(JSON.stringify(body), /DO_NOT_RETURN/)
  assert.match(response.headers.get('Cache-Control'), /no-store/)
})
test('invalid support list filters do not reach the database', async () => {
  const client = { rpc: async () => { throw new Error('must not call') } }
  for (const query of ['status=APPLIED', 'category=OTHER']) {
    assert.equal((await listCardSupportReports(new Request(`https://example.test/?${query}`), client)).status, 400)
  }
})
test('support updates use authenticated reviewer and sanitize returned record', async () => {
  let args
  const client = { rpc: async (name, values) => { assert.equal(name, 'admin_update_card_support_review'); args = values; return { data: row(), error: null } } }
  const request = new Request('https://example.test', { method: 'PATCH', body: JSON.stringify({ id, reviewStatus: 'REVIEWING', reviewNote: '  확인 중  ' }) })
  const response = await updateCardSupportReport(request, client, 'AUTHENTICATED_REVIEWER')
  assert.equal(response.status, 200)
  assert.equal(args.p_reviewer_user_id, 'AUTHENTICATED_REVIEWER')
  assert.equal(args.p_review_note, '확인 중')
  assert.doesNotMatch(JSON.stringify(await response.json()), /DO_NOT_RETURN/)
})
test('missing/deleted support report returns 404 and bounded malformed bodies return 400', async () => {
  const client = { rpc: async () => ({ data: null, error: { code: 'P0002' } }) }
  const req = body => new Request('https://example.test', { method: 'PATCH', body })
  assert.equal((await updateCardSupportReport(req(JSON.stringify({ id, reviewStatus: 'RECEIVED', reviewNote: null })), client, id)).status, 404)
  assert.equal((await updateCardSupportReport(req('x'.repeat(9001)), client, id)).status, 400)
})
test('support metadata fields and search are independent of history fields', () => {
  const report = sanitizeSupportReport(row())
  const fields = supportDiagnosticFields(report)
  assert.ok(fields.some(([label, value]) => label === '카드 종류 (사용자 입력)' && value === 'Kitaca'))
  assert.ok(fields.some(([label]) => label === '동의 문서 버전'))
  assert.ok(!fields.some(([label]) => /잔액|승차역|하차역/.test(label)))
  assert.equal(filterSupportReports([report], '키타카').length, 0)
  assert.equal(filterSupportReports([report], 'kitaca').length, 1)
  assert.notEqual(presenceLabels.unknown, presenceLabels.absent)
})
test('support queue remains after admin authorization with service-only audited SQL', () => {
  const edge = readFileSync(new URL('../../supabase/functions/issue-report-admin/index.ts', import.meta.url), 'utf8')
  assert.ok(edge.indexOf('const authorization = await authorizeAdministrator') < edge.indexOf("if (queue === 'card-support')"))
  assert.match(edge, /ADMIN_ACCESS_REQUIRED/)
  const sql = readFileSync(new URL('../../supabase/migrations/202610260002_card_support_admin.sql', import.meta.url), 'utf8')
  assert.match(sql, /for update/i)
  assert.match(sql, /insert into public\.card_support_review_logs/i)
  assert.match(sql, /on delete cascade/i)
  assert.match(sql, /previous\.review_status = 'RESOLVED' then previous\.resolved_at/i)
  assert.match(sql, /p_review_status <> 'RESOLVED' then null/i)
  assert.match(sql, /revoke all[\s\S]*from public, anon, authenticated/i)
  assert.match(sql, /grant execute[\s\S]*to service_role/i)
})
