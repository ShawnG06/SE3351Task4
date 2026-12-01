from pathlib import Path
import json
r=Path(__file__).resolve().parents[1]
d=json.loads((r/'3351 Project - TEB/worldmods/weve_tour/pois.json').read_text())
(r/'companion/data.js').write_text('window.WEVE_DATA = '+json.dumps(d,indent=2)+';\n',encoding='utf-8')
