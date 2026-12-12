"""Reuses already-reviewed app station names; never exports timetable rows."""
import json
from pathlib import Path
import sys
import zipfile
import csv
import io
from build_tokyo_metro_models import build


def labels():
    models, _ = build()
    names = json.loads(Path('assets/data/pass_comparison/odpt_pass_data.json').read_text(encoding='utf-8-sig'))['stations']
    metro_names = {s['nameJa']: (s['nameKo'], s['nameEn']) for s in names if 'odpt.Operator:TokyoMetro' in s['operators']}
    external = {
        '三鷹':'미타카','八千代緑が丘':'야치요미도리가오카','東葉勝田台':'도요카쓰타다이',
        '取手':'도리데','我孫子':'아비코','柏':'가시와','松戸':'마쓰도','唐木田':'가라키다',
        '向ヶ丘遊園':'무코가오카유엔','本厚木':'혼아쓰기','伊勢原':'이세하라','成城学園前':'세이조가쿠엔마에',
        '相模大野':'사가미오노','箱根湯本':'하코네유모토','所沢':'도코로자와','保谷':'호야','小手指':'고테사시',
        '清瀬':'기요세','石神井公園':'샤쿠지이코엔','飯能':'한노','西武秩父':'세이부치치부',
        '川越市':'가와고에시','森林公園':'신린코엔','志木':'시키','小川町':'오가와마치',
        '元町･中華街':'모토마치추카가이','元町・中華街':'모토마치추카가이','横浜':'요코하마','菊名':'기쿠나',
        '奥沢':'오쿠사와','元住吉':'모토스미요시','鳩ヶ谷':'하토가야','浦和美園':'우라와미소노',
        '草加':'소카','竹ノ塚':'다케노쓰카','北春日部':'기타카스카베','日吉':'히요시','新横浜':'신요코하마',
        '武蔵小杉':'무사시코스기','西谷':'니시야','湘南台':'쇼난다이','海老名':'에비나','大和':'야마토',
        '津田沼':'쓰다누마','北越谷':'기타코시가야','東武動物公園':'도부도부쓰코엔',
        '南栗橋':'미나미쿠리하시','久喜':'구키','中央林間':'주오린칸','長津田':'나가쓰타','鷺沼':'사기누마',
    }
    with zipfile.ZipFile('tool/.cache/alighting_timer/hanzomon/TokyoMetro-Train-GTFS.zip') as z:
        en = {r['field_value']:r['translation'] for r in csv.DictReader(io.TextIOWrapper(z.open('translations.txt'),encoding='utf-8-sig'))
              if r['language']=='en' and r['field_name']=='trip_headsign'}
    headsigns = {t[3] for m in models for t in m['trips']}
    all_names = dict(metro_names)
    for ja in sorted(headsigns):
        if ja not in all_names:
            # The published headsign omits the station's bracketed alias (Harajuku).
            aliases = [v for k,v in metro_names.items() if k.split('〈')[0] == ja]
            if len(aliases) == 1:
                all_names[ja] = aliases[0]
                continue
            assert ja in external and ja in en, f'Unreviewed headsign: {ja}'
            all_names[ja] = (external[ja], en[ja])
    canonical = {}
    aliases = {'S-06':'I-10','A-08':'I-04','E-07':'I-12','E-11':'A-17','E-13':'S-11','E-20':'A-09','E-27':'S-01',
               'Z-06':'S-05','Z-07':'I-10','Z-08':'I-09','Z-12':'S-13'}
    for file in ['toei_mita','toei_shinjuku','toei_asakusa','toei_oedo']:
        for code, ja in json.loads(Path(f'assets/data/alighting_timer/{file}.json').read_text(encoding='utf-8-sig'))['stations']:
            canonical.setdefault(ja, aliases.get(code, code))
    from build_hanzomon_model import build as hanzomon
    for code, ja in hanzomon('tool/.cache/alighting_timer/hanzomon')['stations']:
        canonical.setdefault(ja, aliases.get(code, code))
    display, ko_en, links = {}, {}, {}
    for model in models:
        for code, ja in model['stations']:
            assert ja in metro_names, f'Unreviewed station name: {ja}'
            ko_en[code] = metro_names[ja]
            display[code] = code.removeprefix('TM-')
            links[code] = canonical.setdefault(ja, code)
    # Station metadata is reused from the existing reviewed pass dataset, not raw timetables.
    lines = ['// GENERATED from reviewed station names and official GTFS stop identities.',
             'const metroAlertStationNames = <String, (String, String)>{']
    q = lambda text: "'" + text.replace('\\', '\\\\').replace("'", "\\'").replace('$', r'\$') + "'"
    for code, (ko, en) in ko_en.items():
        lines.append(f'  {q(code)}: ({q(ko)}, {q(en)}),')
    lines += ['};', 'const metroAlertCanonicalCodes = <String, String>{']
    lines += [f'  {q(k)}: {q(v)},' for k,v in links.items()]
    lines += ['};', 'const metroAlertDisplayCodes = <String, String>{']
    lines += [f'  {q(k)}: {q(v)},' for k,v in display.items()]
    lines += ['};', 'const metroAlertNamesByJapanese = <String, (String, String)>{']
    lines += [f'  {q(ja)}: ({q(ko)}, {q(en)}),' for ja,(ko,en) in all_names.items()]
    lines += ['};', '']
    return '\n'.join(lines)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    # This generated file contains names/codes only, no time rows or credentials.
    target=Path('lib/src/features/alighting_timer/data/metro_alert_station_names.g.dart')
    expected=labels()
    if '--check' in sys.argv:
        if target.read_text(encoding='utf-8') != expected:
            raise ValueError('Metro station labels/canonical identities out of sync')
    else:
        target.write_text(expected, encoding='utf-8')
