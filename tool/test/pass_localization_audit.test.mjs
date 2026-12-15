import test from 'node:test'
import assert from 'node:assert/strict'
import { dartStrings, inventory } from '../audit_pass_localization.mjs'

test('Dart inventory excludes comments and normalizes arguments and adjacent literals', () => {
  const code = "// '주석'\nText('성인 운임 ¥${fare} ' '총 $count회'); /* '제외' */"
  const result = dartStrings(code)
  assert.equal(result.length, 1)
  assert.equal(result[0].template, '성인 운임 ¥{arg0} 총 {arg1}회')
  assert.deepEqual(result[0].expressions, ['fare', 'count'])
})

test('Dart inventory handles nested strings inside interpolations', () => {
  const result = dartStrings("'유이레일 ${hours == 24 ? '1일권' : '2일권'}'")
  assert.deepEqual(result.map(r => r.template), ['유이레일 {arg0}', '1일권', '2일권'])
})

test('Dart inventory keeps escaped literal dollars and raw strings literal', () => {
  const result = dartStrings("'금액 \\$value' r'검색 $query'")
  assert.equal(result[0].template, '금액 $value')
  assert.equal(result[1].template, '검색 $query')
  assert.ok(inventory('ui').some(row => row.source === '이동 계획을 입력해 주세요'))
})
