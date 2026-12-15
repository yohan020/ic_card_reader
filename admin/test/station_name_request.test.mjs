import test from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { stripTypeScriptTypes } from 'node:module'
import { filterReports, issueTypeLabels, manualKoreanStationCandidates, reportFields } from '../src/domain.mjs'

// Run the actual Edge Function validator and hash without fetching npm modules
// or contacting Supabase. The request handler itself is not invoked.
const source = readFileSync(new URL('../../supabase/functions/ic-card-report/index.ts', import.meta.url), 'utf8')
const isolated = source.replace("import { withSupabase } from 'npm:@supabase/server@^1'", 'const withSupabase = (_options, handler) => handler')
const runtime = stripTypeScriptTypes(`${isolated}\nexport { validatePayload, createDeduplicationKey }`, { mode: 'strip' })
const { validatePayload, createDeduplicationKey } = await import(`data:text/javascript;base64,${Buffer.from(runtime).toString('base64')}`)

const fixture = (language = 'ENGLISH', scope = 'BOTH') => ({
  anonymousReportId: '12345678-1234-4234-8234-123456789012',
  anonymousRawRecord: '00000000000000000000000000000000',
  issueType: `${language}_STATION_NAME_REQUEST`,
  regionCode: 0, boardingLineCode: 1, boardingStationCode: 2,
  alightingLineCode: 1, alightingStationCode: 3,
  currentTransactionType: 'RAIL', usageDate: null, balance: 0,
  calculatedAmount: null, additionalDescription: null,
  stationIssueScope: scope, parserVersion: 'test', stationDatabaseVersion: 'test',
  appVersion: 'test', platform: 'android', osVersion: 'test',
  [`suggested${language === 'ENGLISH' ? 'English' : 'Korean'}BoardingStationName`]: scope === 'ALIGHTING' ? null : language === 'ENGLISH' ? 'Tenjin' : '덴진',
  [`suggested${language === 'ENGLISH' ? 'English' : 'Korean'}AlightingStationName`]: scope === 'BOARDING' ? null : language === 'ENGLISH' ? 'Hakata' : '하카타',
})

test('English and legacy Korean requests accept optional names in each station scope', () => {
  for (const language of ['ENGLISH', 'KOREAN']) {
    for (const scope of ['BOARDING', 'ALIGHTING', 'BOTH']) {
      const p = fixture(language, scope)
      assert.equal(validatePayload(p), null)
      const prefix = language === 'ENGLISH' ? 'English' : 'Korean'
      p[`suggested${prefix}BoardingStationName`] = null
      p[`suggested${prefix}AlightingStationName`] = null
      assert.equal(validatePayload(p), null)
    }
  }
  const legacy = fixture('KOREAN', 'BOARDING')
  delete legacy.suggestedKoreanBoardingStationName
  legacy.suggestedKoreanStationName = '덴진'
  assert.equal(validatePayload(legacy), null)
})

test('language mixing, hidden station values, wrong types, and unrelated corrections are rejected', () => {
  for (const mutate of [
    p => p.suggestedKoreanBoardingStationName = '덴진',
    p => p.suggestedKoreanStationName = '덴진',
    p => p.suggestedEnglishBoardingStationName = 42,
    p => p.suggestedEnglishBoardingStationName = 'x'.repeat(81),
    p => p.suggestedEnglishBoardingStationName = '',
    p => p.stationIssueScope = null,
    p => p.additionalDescription = 'unrelated',
    p => p.suggestedBusCompanyName = 'unrelated',
    p => p.correctedBoardingStation = { name: 'x', city: 'y' },
    p => p.suggestedTransactionType = 'BUS',
    p => p.idm = 'forbidden',
    p => p.issueType = 'OTHER',
    p => p.issueType = 'KOREAN_STATION_NAME_REQUEST',
  ]) {
    const p = fixture()
    mutate(p)
    assert.notEqual(validatePayload(p), null)
  }
  for (const language of ['ENGLISH', 'KOREAN']) {
    const prefix = language === 'ENGLISH' ? 'English' : 'Korean'
    for (const [scope, direction] of [['BOARDING', 'Alighting'], ['ALIGHTING', 'Boarding']]) {
      const p = fixture(language, scope)
      p[`suggested${prefix}${direction}StationName`] = 'wrong scope'
      assert.notEqual(validatePayload(p), null)
    }
  }
})

test('deduplication keeps English suggestions and languages distinct while preserving Korean keys', async () => {
  const first = fixture()
  const changed = { ...first, suggestedEnglishBoardingStationName: 'Tenjin Station' }
  assert.notEqual(await createDeduplicationKey(first), await createDeduplicationKey(changed))
  assert.notEqual(await createDeduplicationKey(first), await createDeduplicationKey(fixture('KOREAN')))
  assert.equal(await createDeduplicationKey(first), await createDeduplicationKey({ ...first, suggestedKoreanBoardingStationName: null }))
})

test('admin separates English filters and labels and never offers a Korean CSV candidate', () => {
  const english = { id: 'en', issue_type: 'ENGLISH_STATION_NAME_REQUEST', report_payload: fixture() }
  const korean = { id: 'ko', issue_type: 'KOREAN_STATION_NAME_REQUEST', report_payload: fixture('KOREAN') }
  assert.equal(issueTypeLabels[english.issue_type], '역명 영어 표기 추가 요청')
  assert.deepEqual(filterReports([english, korean], { issueType: english.issue_type }), [english])
  assert.deepEqual(reportFields(english).filter(([label]) => label.includes('영어 표기')), [
    ['제안 승차역 영어 표기', 'Tenjin'], ['제안 하차역 영어 표기', 'Hakata'],
  ])
  assert.deepEqual(manualKoreanStationCandidates(english), [])
  const old = reportFields(korean).filter(([label]) => label.includes('한글 표기'))
  assert.deepEqual(old, [['제안 승차역 한글 표기', '덴진'], ['제안 하차역 한글 표기', '하카타']])
  const html = readFileSync(new URL('../index.html', import.meta.url), 'utf8')
  assert.match(html, /option value="ENGLISH_STATION_NAME_REQUEST"/)
  const migration = readFileSync(new URL('../../supabase/migrations/202611110001_issue_report_english_station_name_request.sql', import.meta.url), 'utf8')
  assert.equal(migration.match(/'ENGLISH_STATION_NAME_REQUEST'/g).length, 2)
  assert.match(migration, /reporter_identity_available/)
  assert.match(migration, /reporter_is_blocked/)
  const adminSource = readFileSync(new URL('../../supabase/functions/issue-report-admin/index.ts', import.meta.url), 'utf8')
  assert.match(adminSource, /'ENGLISH_STATION_NAME_REQUEST'/)
})
