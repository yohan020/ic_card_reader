export const serviceCodes = [
  '1A48', '1A88', '9608', '1E08', '1E48', '1E8B', '1F48', '1FC8',
  '2008', '1CC8', '1D08', '1808', '18C8', '2448', '2488',
  '208B', '20CB', '9888', '98CC',
]
const issues = new Set(['timed_out', 'platform_error', 'invalid_response',
  'system_not_selected', 'system_query_failed', 'other'])
const failures = new Set(['unsupportedTag', 'tagLost', 'noHistory',
  'invalidResponse', 'unknown'])
const object = v => v !== null && typeof v === 'object' && !Array.isArray(v)
const exact = (v, keys) => object(v) &&
  Object.keys(v).length === keys.length && keys.every(k => Object.hasOwn(v, k))
const nullable = (v, predicate) => v === null || predicate(v)
const short = (v, n) => typeof v === 'string' && v.length <= n &&
  !/[\u0000-\u0008\u000b\u000c\u000e-\u001f\u007f]/u.test(v)
const hex = (v, n) => typeof v === 'string' &&
  new RegExp(`^[0-9A-F]{${n}}$`).test(v)
export const isUuid = v => typeof v === 'string' &&
  /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(v)

// Reject unknown keys at every level. Never log the request or raw NFC fields.
export function validateSupportPayload(p) {
  if (!exact(p, ['schema', 'anonymousReportId', 'category', 'expectedBrand',
    'description', 'diagnostics', 'appVersion', 'platform', 'osVersion',
    'consentVersion'])) return 'payload'
  if (p.schema !== 1 || p.consentVersion !== '2026-10-26-v1') return 'consentVersion'
  if (!isUuid(p.anonymousReportId)) return 'anonymousReportId'
  if (!['UNREADABLE', 'BRAND_UNKNOWN'].includes(p.category)) return 'category'
  if (!short(p.expectedBrand, 60)) return 'expectedBrand'
  if (!short(p.description, 300)) return 'description'
  if (!short(p.appVersion, 40) || p.appVersion.length === 0) return 'appVersion'
  if (p.platform !== 'android') return 'platform'
  if (!short(p.osVersion, 160)) return 'osVersion'
  const d = p.diagnostics
  if (!exact(d, ['technology', 'initial_system_code', 'pmm', 'system_code_status',
    'system_code_issue', 'system_codes', 'service_probe', 'scan_failure'])) return 'diagnostics'
  if (!['NFC-F', 'unknown'].includes(d.technology)) return 'technology'
  if (!nullable(d.initial_system_code, v => hex(v, 4))) return 'initial_system_code'
  if (!nullable(d.pmm, v => hex(v, 16))) return 'pmm'
  if (!['ok', 'unavailable', 'timed_out', 'invalid_response'].includes(d.system_code_status)) return 'system_code_status'
  if (!nullable(d.system_code_issue, v => issues.has(v))) return 'system_code_issue'
  if (!Array.isArray(d.system_codes) || d.system_codes.length > 32 ||
    !d.system_codes.every(v => hex(v, 4))) return 'system_codes'
  if (!nullable(d.scan_failure, v => failures.has(v))) return 'scan_failure'
  if (d.technology === 'unknown' && (d.scan_failure === null ||
    d.initial_system_code !== null || d.pmm !== null || d.system_codes.length !== 0 ||
    d.service_probe !== null)) return 'unknown_diagnostic'
  if (d.technology === 'NFC-F' && d.scan_failure !== null) return 'scan_failure'
  const probe = d.service_probe
  if (probe !== null) {
    if (!exact(probe, ['target_system_code', 'status', 'issue', 'presence'])) return 'service_probe'
    if (probe.target_system_code !== '0003' ||
      !['ok', 'partial', 'unavailable', 'skipped'].includes(probe.status) ||
      !nullable(probe.issue, v => issues.has(v))) return 'service_probe_status'
    if (!exact(probe.presence, serviceCodes) ||
      !Object.values(probe.presence).every(v => ['present', 'absent', 'unknown'].includes(v))) return 'presence'
  }
  return null
}

// Do not trust Content-Length. Stop reading when the actual byte budget is hit.
export async function readBoundedJson(request, maxBytes = 6000) {
  const reader = request.body?.getReader()
  if (!reader) throw new Error('INVALID_JSON')
  const chunks = []
  let size = 0
  try {
    while (true) {
      const { value, done } = await reader.read()
      if (done) break
      size += value.byteLength
      if (size > maxBytes) {
        await reader.cancel()
        throw new Error('PAYLOAD_TOO_LARGE')
      }
      chunks.push(value)
    }
    const bytes = new Uint8Array(size)
    let offset = 0
    for (const chunk of chunks) { bytes.set(chunk, offset); offset += chunk.byteLength }
    return JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(bytes))
  } finally { reader.releaseLock() }
}
