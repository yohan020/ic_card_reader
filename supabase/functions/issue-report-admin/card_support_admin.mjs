import { clampInteger } from './query_parameters.mjs'
import { readBoundedJson, serviceCodes } from '../card-support-report/validation.mjs'

export const supportStatuses = ['RECEIVED', 'REVIEWING', 'RESOLVED']
const categories = ['UNREADABLE', 'BRAND_UNKNOWN']
const issues = ['timed_out', 'platform_error', 'invalid_response', 'system_not_selected', 'system_query_failed', 'other']
const failures = ['unsupportedTag', 'tagLost', 'noHistory', 'invalidResponse', 'unknown']
const object = v => v !== null && typeof v === 'object' && !Array.isArray(v)
const text = (v, max) => typeof v === 'string' ? v.slice(0, max) : ''
const hex = (v, size) => typeof v === 'string' && new RegExp(`^[0-9A-F]{${size}}$`).test(v) ? v : null
const enumOrNull = (v, values) => values.includes(v) ? v : null
const uuid = v => typeof v === 'string' && /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(v)
const json = (body, status = 200) => Response.json(body, { status,
  headers: { 'Cache-Control': 'no-store, max-age=0', Pragma: 'no-cache' } })

// Only selected metadata crosses the admin API, even for manually edited rows.
// Never return the reporter Auth UUID, unknown payload keys or native responses.
export function sanitizeSupportReport(row) {
  const p = object(row.report_payload) ? row.report_payload : {}
  const d = object(p.diagnostics) ? p.diagnostics : {}
  const probe = object(d.service_probe) ? d.service_probe : null
  return {
    id: row.id, category: enumOrNull(row.category, categories),
    created_at: row.created_at, updated_at: row.updated_at,
    review_status: enumOrNull(row.review_status, supportStatuses),
    review_note: text(row.review_note, 2000),
    reviewed_at: row.reviewed_at, resolved_at: row.resolved_at,
    report_payload: {
      schema: 1, anonymousReportId: row.id,
      category: enumOrNull(row.category, categories),
      expectedBrand: text(p.expectedBrand, 60), description: text(p.description, 300),
      appVersion: text(p.appVersion, 40), platform: text(p.platform, 20),
      osVersion: text(p.osVersion, 160), consentVersion: text(p.consentVersion, 80),
      diagnostics: {
        technology: d.technology === 'NFC-F' ? 'NFC-F' : 'unknown',
        initial_system_code: hex(d.initial_system_code, 4), pmm: hex(d.pmm, 16),
        system_code_status: enumOrNull(d.system_code_status, ['ok', 'unavailable', 'timed_out', 'invalid_response']),
        system_code_issue: enumOrNull(d.system_code_issue, issues),
        system_codes: Array.isArray(d.system_codes) ? d.system_codes.filter(v => hex(v, 4)).slice(0, 32) : [],
        service_probe: probe === null ? null : {
          target_system_code: '0003',
          status: enumOrNull(probe.status, ['ok', 'partial', 'unavailable', 'skipped']),
          issue: enumOrNull(probe.issue, issues),
          presence: Object.fromEntries(serviceCodes.map(code => [code,
            enumOrNull(probe.presence?.[code], ['present', 'absent', 'unknown']) ?? 'unknown'])),
        },
        scan_failure: enumOrNull(d.scan_failure, failures),
      },
    },
  }
}

export function validateSupportReview(p) {
  if (!object(p) || Object.keys(p).length !== 3 ||
    !['id', 'reviewStatus', 'reviewNote'].every(k => Object.hasOwn(p, k))) return 'INVALID_SUPPORT_REVIEW'
  if (!uuid(p.id)) return 'INVALID_REPORT_ID'
  if (!supportStatuses.includes(p.reviewStatus)) return 'INVALID_REVIEW_STATUS'
  if (p.reviewNote !== null && (typeof p.reviewNote !== 'string' ||
    p.reviewNote.length > 2000 || /[\u0000]/u.test(p.reviewNote))) return 'INVALID_REVIEW_NOTE'
  return null
}

export async function listCardSupportReports(request, client) {
  const url = new URL(request.url)
  const status = url.searchParams.get('status')
  const category = url.searchParams.get('category')
  if (status !== null && !supportStatuses.includes(status)) return json({ error: 'INVALID_REVIEW_STATUS' }, 400)
  if (category !== null && !categories.includes(category)) return json({ error: 'INVALID_CATEGORY' }, 400)
  const { data, error } = await client.rpc('admin_list_card_support_reports', {
    p_limit: clampInteger(url.searchParams.get('limit'), 1, 200, 200),
    p_review_status: status, p_category: category,
  })
  if (error || !object(data) || !Array.isArray(data.reports)) return json({ error: 'SUPPORT_LIST_FAILED' }, 500)
  return json({ reports: data.reports.filter(object).map(sanitizeSupportReport),
    count: Number.isInteger(data.count) && data.count >= 0 ? data.count : data.reports.length })
}

export async function updateCardSupportReport(request, client, reviewerId) {
  let payload
  try { payload = await readBoundedJson(request, 9000) }
  catch { return json({ error: 'INVALID_SUPPORT_REVIEW' }, 400) }
  const errorCode = validateSupportReview(payload)
  if (errorCode !== null) return json({ error: errorCode }, 400)
  const { data, error } = await client.rpc('admin_update_card_support_review', {
    p_report_id: payload.id, p_review_status: payload.reviewStatus,
    p_review_note: payload.reviewNote?.trim() || null, p_reviewer_user_id: reviewerId,
  })
  if (error) return json({ error: error.code === 'P0002' ? 'REPORT_NOT_FOUND' : 'SUPPORT_UPDATE_FAILED' }, error.code === 'P0002' ? 404 : 500)
  if (!object(data)) return json({ error: 'SUPPORT_UPDATE_FAILED' }, 500)
  return json({ report: sanitizeSupportReport(data) })
}
