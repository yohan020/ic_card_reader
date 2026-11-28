export const supportStatusMeta = Object.freeze({
  RECEIVED: { label: '신규 접수', tone: 'blue' },
  REVIEWING: { label: '확인 중', tone: 'amber' },
  RESOLVED: { label: '처리 완료', tone: 'green' },
})
export const supportCategoryLabels = Object.freeze({
  UNREADABLE: '카드 읽기 오류', BRAND_UNKNOWN: '카드 종류 구분',
})
export const presenceLabels = Object.freeze({ present: '존재', absent: '없음', unknown: '확인 불가' })

export function filterSupportReports(reports, search) {
  const needle = search.trim().toLocaleLowerCase('ko-KR')
  if (!needle) return reports
  return reports.filter(r => [r.id, r.category, supportCategoryLabels[r.category],
    r.review_note, JSON.stringify(r.report_payload ?? {})].join(' ').toLocaleLowerCase('ko-KR').includes(needle))
}
export function supportDiagnosticFields(report) {
  const p = report.report_payload ?? {}
  const d = p.diagnostics ?? {}
  const queryLabels = { ok: '정상 확인', partial: '일부 확인', skipped: '조회 생략',
    unavailable: '확인 불가', timed_out: '시간 초과', invalid_response: '응답 형식 오류' }
  return [
    ['접수 번호', report.id], ['카드 종류 (사용자 입력)', p.expectedBrand || '입력 없음'],
    ['문제 설명', p.description || '입력 없음'],
    ['NFC 종류', d.technology ?? '확인 불가'],
    ['초기 시스템 코드', d.initial_system_code ?? '확인 불가'],
    ['시스템 목록', d.system_codes?.join(', ') || '확인 불가'],
    ['시스템 조회', queryLabels[d.system_code_status] ?? '확인 불가'],
    ['시스템 오류 코드', d.system_code_issue ?? '없음'],
    ['제조 정보 (PMm)', d.pmm ?? '확인 불가'],
    ['서비스 조회', queryLabels[d.service_probe?.status] ?? '확인 불가'],
    ['서비스 오류 코드', d.service_probe?.issue ?? '없음'],
    ['스캔 오류 종류', d.scan_failure ?? '없음'],
    ['앱 버전', p.appVersion || '확인 불가'], ['플랫폼', p.platform || '확인 불가'],
    ['OS 버전', p.osVersion || '확인 불가'], ['동의 문서 버전', p.consentVersion || '확인 불가'],
  ]
}
