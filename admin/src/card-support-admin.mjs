import { formatDateTime } from './domain.mjs'
import { filterSupportReports, presenceLabels, supportCategoryLabels,
  supportDiagnosticFields, supportStatusMeta } from './card-support-domain.mjs'

export function createCardSupportAdmin({ request, onSessionExpired }) {
  const el = Object.fromEntries(['summary', 'count', 'search', 'status-filter',
    'category-filter', 'loading', 'list', 'empty', 'detail', 'created', 'title',
    'badge', 'fields', 'services', 'json', 'review-form', 'review-status', 'note',
    'save', 'notice'].map(id => [id, document.getElementById(`support-${id}`)]))
  let reports = [], selectedId = null, totalCount = 0
  let sequence = 0, epoch = 0, busy = false
  el.search.addEventListener('input', renderList)
  for (const name of ['status-filter', 'category-filter']) el[name].addEventListener('change', load)
  el['review-form'].addEventListener('submit', save)

  function reset() {
    epoch++; sequence++; reports = []; selectedId = null; totalCount = 0; busy = false
    el.search.value = ''; el['status-filter'].value = ''; el['category-filter'].value = ''
    el.notice.textContent = ''; el.fields.replaceChildren(); el.services.replaceChildren()
    el.json.textContent = ''; el.note.value = ''; el.detail.hidden = true; el.empty.hidden = false
    el.save.disabled = false; el['review-status'].disabled = false; el.note.disabled = false
    el.save.textContent = '변경사항 저장'
    el.list.replaceChildren(); el.summary.replaceChildren(); el.count.textContent = '0건'
  }

  async function load() {
    const current = ++sequence, currentEpoch = epoch
    el.loading.hidden = false; el.loading.textContent = '카드 인식 문의를 불러오는 중입니다.'
    el.notice.textContent = ''; el.list.replaceChildren()
    // Do not leave a previous selected record visible on a failed refresh.
    el.detail.hidden = true; el.empty.hidden = false
    try {
      const params = new URLSearchParams({ queue: 'card-support', limit: '200' })
      if (el['status-filter'].value) params.set('status', el['status-filter'].value)
      if (el['category-filter'].value) params.set('category', el['category-filter'].value)
      const body = await request(`?${params}`, { method: 'GET' })
      if (current !== sequence || currentEpoch !== epoch) return
      reports = Array.isArray(body.reports) ? body.reports : []
      totalCount = Number.isInteger(body.count) ? body.count : reports.length
      if (!reports.some(r => r.id === selectedId)) selectedId = null
      renderSummary(); renderList(); renderDetail()
    } catch (error) {
      if (current !== sequence || currentEpoch !== epoch) return
      reports = []; selectedId = null; totalCount = 0
      renderSummary(); renderDetail(); el.count.textContent = '0건'
      if (error.status === 401 || error.status === 403) { onSessionExpired(error); return }
      el.loading.hidden = false
      el.loading.textContent = `카드 인식 문의를 불러오지 못했습니다. ${error.message}`
    }
  }

  function renderSummary() {
    el.summary.replaceChildren()
    for (const [status, meta] of Object.entries(supportStatusMeta)) {
      const button = node('button', `summary-card tone-${meta.tone}`)
      button.type = 'button'
      button.append(node('span', 'summary-label', meta.label),
        node('strong', '', String(reports.filter(r => r.review_status === status).length)),
        node('span', 'summary-hint', '불러온 문의'))
      button.addEventListener('click', () => { el['status-filter'].value = status; load() })
      el.summary.append(button)
    }
  }

  function renderList() {
    const filtered = filterSupportReports(reports, el.search.value)
    el.list.replaceChildren()
    el.count.textContent = `표시 ${filtered.length} / 전체 ${totalCount}건`
    el.loading.hidden = filtered.length > 0
    el.loading.textContent = reports.length === 0 ? '접수된 카드 인식 문의가 없습니다.' : '검색 조건에 맞는 문의가 없습니다.'
    for (const report of filtered) {
      const item = node('div', `report-item${report.id === selectedId ? ' selected' : ''}`)
      const button = node('button', 'report-content')
      button.type = 'button'; button.disabled = busy
      const heading = node('div', 'report-list-heading')
      heading.append(node('span', 'report-type', supportCategoryLabels[report.category] ?? '유형 미확인'), badge(report.review_status))
      button.append(heading, node('strong', 'support-brand', report.report_payload?.expectedBrand || '카드 종류 입력 없음'),
        node('time', 'report-date', formatDateTime(report.created_at)))
      button.addEventListener('click', () => { selectedId = report.id; renderList(); renderDetail() })
      item.append(button); el.list.append(item)
    }
  }

  function renderDetail() {
    const report = reports.find(r => r.id === selectedId)
    el.empty.hidden = !!report; el.detail.hidden = !report
    if (!report) {
      el.fields.replaceChildren(); el.services.replaceChildren(); el.json.textContent = ''; el.note.value = ''
      return
    }
    el.created.textContent = `접수 ${formatDateTime(report.created_at)}`
    el.title.textContent = supportCategoryLabels[report.category] ?? '카드 인식 문의'
    const status = badge(report.review_status)
    el.badge.className = status.className; el.badge.textContent = status.textContent
    el.fields.replaceChildren()
    for (const [label, value] of supportDiagnosticFields(report)) appendField(el.fields, label, value)
    el.services.replaceChildren()
    const presence = report.report_payload?.diagnostics?.service_probe?.presence ?? {}
    for (const [code, value] of Object.entries(presence)) {
      if (/^[0-9A-F]{4}$/.test(code)) appendField(el.services, code, presenceLabels[value] ?? '확인 불가')
    }
    el.services.hidden = el.services.childElementCount === 0
    el.json.textContent = JSON.stringify(report.report_payload, null, 2)
    el['review-status'].value = report.review_status
    el.note.value = report.review_note ?? ''
  }

  async function save(event) {
    event.preventDefault()
    const report = reports.find(r => r.id === selectedId)
    if (!report || busy) return
    busy = true; const currentEpoch = epoch
    el.save.disabled = true; el['review-status'].disabled = true; el.note.disabled = true
    el.save.textContent = '저장 중…'; el.notice.textContent = ''
    renderList()
    try {
      await request('?queue=card-support', { method: 'PATCH', body: JSON.stringify({
        id: report.id, reviewStatus: el['review-status'].value, reviewNote: el.note.value,
      }) })
      if (currentEpoch !== epoch) return
      await load()
      if (currentEpoch === epoch) el.notice.textContent = '처리 상태와 관리자 메모를 저장했습니다.'
    } catch (error) {
      if (currentEpoch !== epoch) return
      if (error.status === 401 || error.status === 403) { onSessionExpired(error); return }
      el.notice.textContent = `저장하지 못했습니다. ${error.message}`
    } finally {
      if (currentEpoch === epoch) {
        busy = false; el.save.disabled = false; el['review-status'].disabled = false
        el.note.disabled = false; el.save.textContent = '변경사항 저장'; renderList()
      }
    }
  }
  return { load, reset }
}

function node(tag, className = '', text = '') {
  const element = document.createElement(tag)
  element.className = className; element.textContent = text
  return element
}
function appendField(list, label, value) {
  const row = node('div')
  row.append(node('dt', '', label), node('dd', '', String(value ?? '확인 불가')))
  list.append(row)
}
function badge(status) {
  const meta = supportStatusMeta[status] ?? { label: '상태 미확인', tone: 'gray' }
  return node('span', `status-badge tone-${meta.tone}`, meta.label)
}
