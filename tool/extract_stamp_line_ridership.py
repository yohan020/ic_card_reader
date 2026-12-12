"""Read-only MLIT FY2023 extraction. No workbook edits; app-side facts only."""
import hashlib
import json
import pathlib
import sys
import unicodedata
import openpyxl

root = pathlib.Path(__file__).resolve().parent.parent
source = pathlib.Path(sys.argv[1])
sheet = openpyxl.load_workbook(source, read_only=True, data_only=True).worksheets[0]
assert sheet.cell(4, 9).value == '合計'
assert sheet.cell(6, 9).value == '千人'
assert hashlib.sha256(source.read_bytes()).hexdigest() == 'ec76ba538f81c1d85df1a4581ce3a316097f4b1be2691762a1ffa770bca1c12e'
operator = None
rows = []
for number, row in enumerate(sheet.iter_rows(max_col=9, values_only=True), 1):
    if isinstance(row[0], str) and isinstance(row[8], (int, float)):
        operator = row[0]
    if operator and isinstance(row[1], str) and isinstance(row[8], (int, float)):
        rows.append(dict(operator=operator, route=row[1], annualPassengersThousand=row[8], sourceRow=number))
target = root / 'docs/research/station-stamps-2026-11-15/line-order/source-routes.json'
target.parent.mkdir(parents=True, exist_ok=True)
target.write_text(json.dumps(dict(fiscalYear=2023, source='https://www.mlit.go.jp/tetudo/content/001977752.xlsx', rows=rows), ensure_ascii=False, indent=2), encoding='utf-8')
print(f'Extracted {len(rows)} route rows; no operator-total substitution.')

if len(sys.argv) > 2:
    jr_path = pathlib.Path(sys.argv[2])
    assert hashlib.sha256(jr_path.read_bytes()).hexdigest() == '7a192b87165d0ec34e46c16bff189e7faf740c4f3e985cab44803fdbc637ae88'
    jr = openpyxl.load_workbook(jr_path, read_only=True, data_only=True).worksheets[0]
    assert jr.cell(1, 4).value == '平均通過数量'
    jr_rows = []
    for col in (1, 6, 11):
        owner = None
        for number, row in enumerate(jr.iter_rows(min_col=col, max_col=col+3, values_only=True), 1):
            name, _, _, density = row
            if isinstance(name, str) and '旅客鉄道' in name:
                owner = name
            elif owner and isinstance(name, str) and isinstance(density, (int, float)):
                jr_rows.append(dict(operator=owner, route=name, density=density, sourceRow=number, sourceColumn=col))
    assert len(set(r['operator'] for r in jr_rows)) == 6
    jr_target = target.with_name('source-jr-routes.json')
    jr_target.write_text(json.dumps(dict(fiscalYear=2023, source='https://www.mlit.go.jp/tetudo/content/001977445.xlsx', sha256=hashlib.sha256(jr_path.read_bytes()).hexdigest(), rows=jr_rows), ensure_ascii=False, indent=2), encoding='utf-8')
    print(f'Extracted {len(jr_rows)} JR route-density rows across six companies.')
