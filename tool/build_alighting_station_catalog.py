"""Small synchronous picker catalog. No trains, times or service calendars."""
import json
from pathlib import Path
import sys
from build_tokyo_metro_models import build as metro
from build_hanzomon_model import build as hanzomon
from build_rinkai_model import build as rinkai


def render():
    root=Path('assets/data/alighting_timer')
    models=[json.loads((root/(name+'.json')).read_text(encoding='utf-8-sig')) for name in [
        'toei_mita','toei_shinjuku','toei_asakusa','toei_oedo','nagoya_higashiyama',
        'fukuoka_airport','fukuoka_hakozaki','fukuoka_nanakuma']]
    models += [hanzomon('tool/.cache/alighting_timer/hanzomon')]+metro()[0]+[rinkai()]
    keep=['schema','route','timezone','version','sourceSha256','from','to','stations','timeUnit','arrivalPolicy']
    metadata=[]
    for model in models:
        data={key:model[key] for key in keep if key in model}
        data.update(calendar=[],exceptions=[],unverified=[],trips=[])
        metadata.append(json.dumps(data,ensure_ascii=False,separators=(',',':')))
    assert len(metadata)==18
    return '// GENERATED picker metadata only. No train times, keys or tokens.\n'+\
        'const alightingStationCatalogJson = <String>[\n'+\
        ''.join("  r'''"+row+"''',\n" for row in metadata)+'];\n'


if __name__=='__main__':
    target=Path('lib/src/features/alighting_timer/data/alighting_station_catalog.g.dart')
    expected=render()
    if '--check' in sys.argv:
        if target.read_text(encoding='utf-8')!=expected: raise ValueError('Picker metadata out of sync')
    else: target.write_text(expected,encoding='utf-8')
