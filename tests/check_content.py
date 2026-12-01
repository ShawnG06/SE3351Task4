from pathlib import Path
import json,re
root=Path(__file__).resolve().parents[1]
mod=root/'3351 Project - TEB'/'worldmods'/'weve_tour'
data=json.loads((mod/'pois.json').read_text())
assert len(data['pois'])==12
assert len({p['id'] for p in data['pois']})==12
assert all(sum(p['building']==b for p in data['pois'])==4 for b in ['TEB','SEB','ACEB'])
assert json.loads((root/'companion'/'data.js').read_text().removeprefix('window.WEVE_DATA = ').rstrip(';\n'))==data
for p in data['pois']:
 assert all(isinstance(p['position'][a],(int,float)) for a in ['x','y','z'])
 if p['photo']:assert (mod/'textures'/'photos'/p['photo']).is_file()
print('PASS: 12 unique destinations, four per building, companion parity, coordinates and configured photographs')
