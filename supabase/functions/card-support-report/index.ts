import { withSupabase } from 'npm:@supabase/server@^1'
import { isUuid, readBoundedJson, validateSupportPayload } from './validation.mjs'

export default {
  fetch: withSupabase({ auth: 'user' }, async (request, context) => {
    if (request.method !== 'POST') {
      return Response.json({ error: 'METHOD_NOT_ALLOWED' }, { status: 405 })
    }
    let payload
    try { payload = await readBoundedJson(request) }
    catch (error) {
      const tooLarge = error instanceof Error && error.message === 'PAYLOAD_TOO_LARGE'
      return Response.json({ error: tooLarge ? 'PAYLOAD_TOO_LARGE' : 'INVALID_JSON' },
        { status: tooLarge ? 413 : 400 })
    }
    const field = validateSupportPayload(payload)
    if (field !== null) return Response.json({ error: 'INVALID_REPORT', field }, { status: 400 })
    const userId = context.userClaims?.id
    if (!isUuid(userId)) return Response.json({ error: 'INVALID_AUTH_USER' }, { status: 401 })
    const { data: blocked, error: blockError } = await context.supabaseAdmin.rpc(
      'is_issue_reporter_blocked', { p_reporter_auth_user_id: userId })
    if (blockError) return Response.json({ error: 'BLOCK_CHECK_FAILED' }, { status: 500 })
    if (blocked === true) return Response.json({ error: 'REPORTER_BLOCKED' }, { status: 403 })
    const { data: quota, error: quotaError } = await context.supabaseAdmin.rpc(
      'consume_issue_report_quota', { p_anonymous_user_id: userId })
    if (quotaError) return Response.json({ error: 'QUOTA_CHECK_FAILED' }, { status: 500 })
    if (quota !== true) return Response.json({ error: 'REPORT_RATE_LIMITED' },
      { status: 429, headers: { 'Retry-After': '600' } })
    const { data, error } = await context.supabaseAdmin.from('card_support_reports')
      .insert({ id: payload.anonymousReportId, category: payload.category,
        report_payload: payload, reporter_auth_user_id: userId })
      .select('id').single()
    if (error?.code === '23505') return Response.json({ error: 'REPORT_ALREADY_RECEIVED' }, { status: 409 })
    if (error) return Response.json({ error: 'STORE_FAILED' }, { status: 500 })
    return Response.json({ reportId: data.id }, { status: 202 })
  }),
}
