#!/bin/bash
# Xuất game: build/web (đưa lên máy chủ) và build/TheLastTrain.html (một file, mở trực tiếp).
# Dùng: GODOT=/đường/dẫn/godot shell/build.sh
set -e
cd "$(dirname "$0")/.."
rm -rf build/web; mkdir -p build/web
"${GODOT:-godot}" --headless --path . --export-release Web "$PWD/build/web/index.html"
python3 - <<'P'
import base64,gzip,os
d='build/web/';h=open(d+'index.html',encoding='utf-8').read()
h=h.replace('<!--SIMPLE-->','<script>\n'+open('shell/simple.js',encoding='utf-8').read()+'</script>')
js=open(d+'index.js',encoding='utf-8').read()
tags='';names={};txt={}
for i,n in enumerate(['index.wasm','index.pck','index.audio.worklet.js','index.audio.position.worklet.js']):
    b=base64.b64encode(gzip.compress(open(d+n,'rb').read(),9)).decode();names[n]=f'f{i}'
    if i<2:
        # Mỗi file .txt tối đa 24 triệu ký tự (vài nơi giới hạn 32 MB một file); trang tự ghép lại
        parts=[b[k:k+24000000] for k in range(0,len(b),24000000)];txt[n]=[]
        for k,x in enumerate(parts):
            f=n.replace('.','_')+(str(k+1) if k else '')+'.txt';open(d+f,'w').write(x);txt[n].append(f)
    tags+=f'<script type="text/plain" id="f{i}">{b}</script>\n'
import json
one=h.replace('<!--FILES-->',tags+f'<script>window.EMBED={json.dumps(names)}</script>').replace('<script src="index.js"></script>','<script>'+js.replace('</script','<\\/script')+'</script>')
open('build/TheLastTrain.html','w',encoding='utf-8').write(one)
for n in ('index.wasm','index.pck'): os.remove(d+n)
open(d+'index.html','w',encoding='utf-8').write(h.replace('<!--FILES-->','<script>window.EMBED='+json.dumps({n:'+'.join(f) for n,f in txt.items()})+'</script>'))
P
ls -la build build/web
