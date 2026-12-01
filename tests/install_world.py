from pathlib import Path
import subprocess
r=Path(__file__).resolve().parents[1]
w=r/'3351 Project - TEB'
bootstrap=w/'worldmods'/'weve_install_once'
assert not bootstrap.exists(), 'Existing installer bootstrap needs review'
bootstrap.mkdir()
try:
 (bootstrap/'mod.conf').write_text('name = weve_install_once\ndepends = weve_tour\n')
 (bootstrap/'init.lua').write_text('core.register_on_mods_loaded(function() core.after(0,function() core.registered_chatcommands.weve_install.func("SE3351"); core.after(8,function() core.request_shutdown("WEVE installed",false,0) end) end) end)')
 result=subprocess.run([r'C:\Users\shawn\AppData\Local\luanti\5.17.0\bin\luanti.exe','--server','--world',str(w),'--config',str(r/'evidence/sprint2/test.conf'),'--logfile',str(r/'evidence/sprint2/install.log')],capture_output=True,text=True,timeout=45)
 print('Engine exit:',result.returncode)
 print('\n'.join(line for line in (r/'evidence/sprint2/install.log').read_text(errors='replace').splitlines() if 'WEVE_' in line or 'ERROR' in line))
 assert result.returncode==0, result.stderr[-3000:]
finally:
 for name in ['mod.conf','init.lua']:
  p=bootstrap/name
  if p.exists():p.unlink()
 bootstrap.rmdir()
