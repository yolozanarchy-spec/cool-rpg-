"""Capture the source-driven HTML reconstruction, never a Roblox Studio session."""
from pathlib import Path
from playwright.sync_api import sync_playwright
import sys,json,threading,http.server,functools
class QuietHandler(http.server.SimpleHTTPRequestHandler):
 def log_message(self,*args): pass
server=http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(QuietHandler,directory=str(Path(__file__).resolve().parents[1]/"handoff/v12-ui")))
threading.Thread(target=server.serve_forever,daemon=True).start()
ROOT=Path(__file__).resolve().parents[1];OUT=ROOT/'handoff/v12-ui'
snapshots=json.loads((OUT/'ui-snapshots.json').read_text())
with sync_playwright() as p:
 browser=p.chromium.launch(executable_path='/usr/bin/chromium',headless=True,args=['--no-sandbox','--enable-webgl','--use-angle=swiftshader','--enable-unsafe-swiftshader'])
 page=browser.new_page(viewport={'width':1440,'height':1030},device_scale_factor=1)
 errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
 page.goto('http://127.0.0.1:'+str(server.server_port)+'/viewer.html',wait_until='load')
 for s in ([] if "--diagram-only" in sys.argv else snapshots):
  page.set_viewport_size({'width':s['width'],'height':s['height']+157})
  page.evaluate('(id)=>window.show(id)',s['id'])
  page.evaluate('window.scrollTo(0,0)');page.screenshot(path=str(OUT/'screenshots'/(s['id']+'.png')),full_page=True)
 if (OUT/"lobby-layout.svg").exists():
  page.set_viewport_size({"width":1440,"height":960});page.set_content("<!doctype html><html><body style=\"margin:0;background:#0a1524\">"+(OUT/"lobby-layout.svg").read_text()+"</body></html>");page.screenshot(path=str(OUT/"screenshots/32-lobby-layout.png"),full_page=True)
 assert not errors,errors
 browser.close()
server.shutdown()
print('PASS:',len(snapshots),'labeled PNG reconstructions captured; actual source widgets/data, approximate browser fonts/3D lighting')
