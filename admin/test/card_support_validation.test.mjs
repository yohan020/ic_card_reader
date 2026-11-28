import test from 'node:test'
import assert from 'node:assert/strict'
import { readBoundedJson, serviceCodes, validateSupportPayload } from '../../supabase/functions/card-support-report/validation.mjs'

const fixture = () => ({ schema: 1, anonymousReportId: '12345678-1234-4234-8234-123456789012',
  category: 'BRAND_UNKNOWN', expectedBrand: 'Kitaca', description: '',
  appVersion: '1.0.0+1', platform: 'android', osVersion: 'Android 15', consentVersion: '2026-10-26-v1',
  diagnostics: { technology: 'NFC-F', initial_system_code: '0003', pmm: '053143454682B7FF',
    system_code_status: 'ok', system_code_issue: null, system_codes: ['0003'], scan_failure: null,
    service_probe: { target_system_code: '0003', status: 'ok', issue: null,
      presence: Object.fromEntries(serviceCodes.map(c => [c, 'absent'])) } } })

test('minimal metadata contract accepts no raw NFC data', () => assert.equal(validateSupportPayload(fixture()), null))
test('every object rejects unknown keys including identifiers and raw records', () => {
  for (const field of ['idm', 'history', 'balance', 'cardNumber', 'rawResponse']) {
    for (const target of ['root', 'diagnostics', 'probe', 'presence']) {
      const p = fixture()
      const object = target === 'root' ? p : target === 'diagnostics' ? p.diagnostics : target === 'probe' ? p.diagnostics.service_probe : p.diagnostics.service_probe.presence
      object[field] = 'secret'
      assert.notEqual(validateSupportPayload(p), null)
    }
  }
})
test('invalid values, missing consent version and oversized text are rejected', () => {
  for (const mutate of [p => delete p.consentVersion, p => p.consentVersion = 'old',
    p => p.expectedBrand = 'a'.repeat(61), p => p.description = 'a'.repeat(301),
    p => p.diagnostics.pmm = 'SECRET', p => p.diagnostics.system_codes.push('bad'),
    p => p.diagnostics.service_probe.presence['208B'] = 'keyVersion=1234',
    p => p.diagnostics.service_probe.presence['9999'] = 'present']) {
    const p = fixture(); mutate(p); assert.notEqual(validateSupportPayload(p), null)
  }
})
test('unreadable card permits only a bounded failure enum, never native error text', () => {
  const p = fixture()
  p.diagnostics = { technology: 'unknown', initial_system_code: null, pmm: null,
    system_code_status: 'unavailable', system_code_issue: null, system_codes: [], service_probe: null, scan_failure: 'unsupportedTag' }
  assert.equal(validateSupportPayload(p), null)
  p.diagnostics.scan_failure = 'SECRET NATIVE ERROR'
  assert.notEqual(validateSupportPayload(p), null)
})
test('actual request size is capped even with a false Content-Length', async () => {
  const valid = new Request('https://example.test', { method: 'POST', body: JSON.stringify(fixture()) })
  assert.deepEqual(await readBoundedJson(valid), fixture())
  const invalid = new Request('https://example.test', { method: 'POST', body: 'x'.repeat(6001), headers: { 'Content-Length': '1' } })
  await assert.rejects(readBoundedJson(invalid), /PAYLOAD_TOO_LARGE/)
  await assert.rejects(readBoundedJson(new Request('https://example.test', { method: 'POST', body: 'not json' })))
})
