"""Extract the reviewed FY2023 MLIT operator totals, not individual line rows.

Usage: python tool/extract_contactless_ridership.py path/to/001977752.xlsx
Requires openpyxl only for this offline maintenance task (not the app).
"""

import hashlib
import json
import pathlib
import sys
import unicodedata

import openpyxl

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = pathlib.Path(sys.argv[1])
TARGET = ROOT / "docs/research/contactless-operator-order-2026-10-31/ridership.json"
CATALOG = ROOT / "docs/research/contactless-app-data-2026-10-30/catalog.draft.json"

# Explicit spelling/old-name matches only. No fuzzy matching or group-company sums.
ALIASES = {
    "JR東海交通事業": "東海交通事業",
    "アイジーアールいわて銀河鉄道": "ＩＧＲいわて銀河鉄道",
    "一般財団法人青函トンネル記念館": "青函トンネル記念館",
    "一般財団法人札幌市交通事業振興公社": "札幌市交通事業振興公社",
    "小湊鐵道": "小湊鉄道",
    "神戸六甲鉄道": "六甲山観光",
}


def normalize(name):
    return "".join(unicodedata.normalize("NFKC", name).split())


sheet = openpyxl.load_workbook(SOURCE, read_only=True, data_only=True).worksheets[0]
assert sheet.cell(4, 9).value == "合計"
assert sheet.cell(6, 9).value == "千人"
totals = {}
for row_number, row in enumerate(sheet.iter_rows(max_col=9, values_only=True), 1):
    # A = operator; B-only rows are its constituent lines and must not be added.
    if isinstance(row[0], str) and isinstance(row[8], (int, float)):
        name = normalize(row[0])
        assert name not in totals, f"Ambiguous operator: {name}"
        totals[name] = (row[0], row_number, row[8])

operators = json.loads(CATALOG.read_text(encoding="utf-8"))["operators"]
records, unmatched = [], []
for operator in operators:
    lookup = normalize(ALIASES.get(operator["nameJa"], operator["nameJa"]))
    match = totals.get(lookup)
    if match is None:
        unmatched.append({"operatorId": operator["id"], "nameJa": operator["nameJa"]})
        continue
    name, row, passengers = match
    assert passengers >= 0
    records.append({
        "operatorId": operator["id"],
        "nameKo": operator["nameKo"],
        "statisticalNameJa": name,
        "sourceRow": row,
        "annualPassengersThousand": passengers,
    })

assert len(records) == 175 and len(unmatched) == 1
assert unmatched[0]["nameJa"] == "こうべ未来都市機構"
records.sort(key=lambda record: (-record["annualPassengersThousand"], record["operatorId"]))
payload = {
    "schema": 1,
    "fiscalYear": 2023,
    "checkedOn": "2026-10-31",
    "metric": "annual_passengers_thousand_operator_total",
    "source": "https://www.mlit.go.jp/tetudo/content/001977752.xlsx",
    "sourcePage": "https://www.mlit.go.jp/tetudo/tetudo_tk1_000074.html",
    "sourceSha256": hashlib.sha256(SOURCE.read_bytes()).hexdigest(),
    "sheet": sheet.title,
    "operators": records,
    "unmatched": unmatched,
}
TARGET.parent.mkdir(parents=True, exist_ok=True)
TARGET.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Extracted {len(records)} operator totals; {len(unmatched)} unranked.")
