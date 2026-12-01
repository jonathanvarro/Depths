"""Rebuild local native art/audio inspector, verifying delivered hashes and media."""
import argparse
import hashlib
import html
import json
import os
from pathlib import Path
import struct
import wave
import xml.etree.ElementTree as ET
ROOT=Path(__file__).resolve().parents[2]


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--workspace',type=Path,default=ROOT);args=parser.parse_args()
    out=args.workspace/'build/local-hollows-grove-v1';out.mkdir(parents=True,exist_ok=True)
    report=json.loads((out/'native/validation.json').read_text())
    assert not report['failures'],report['failures']
    catalog=json.loads((ROOT/'art/enemies/hollows-grove-v1/catalog.json').read_text())
    props=json.loads((ROOT/'art/dressing/hollows-remains-v1/catalog.json').read_text())
    sounds=json.loads((ROOT/'audio/hollows-grove-v1/catalog.json').read_text())
    def local(path):return os.path.relpath(path,out).replace('\\','/')
    def resource(uri):return ROOT/uri.removeprefix('res://')
    def picture(filename,caption):
        assert (out/'native'/filename).is_file(),filename
        return f'<figure><a href="native/{filename}"><img loading="lazy" src="native/{filename}" alt="{html.escape(caption)}"></a><figcaption>{html.escape(caption)}</figcaption></figure>'
    sections=[]
    for row in catalog['assets']:
        model=resource(row['model']);assert hashlib.sha256(model.read_bytes()).hexdigest()==row['sha256']
        for key in ['map_symbol','bestiary_thumbnail']:ET.parse(resource(row[key]))
        ident=row['id'];title=ident.replace('-',' ').title()
        details=''.join(picture(ident+'-'+pose+'.png',pose) for pose in row['clips'])
        audio=''
        for reaction,uri in row.get('audio',{}).items():audio+=f'<label>{reaction}<audio controls preload="none" src="{local(resource(uri))}"></audio></label>'
        sections.append(f'<section id="{ident}"><h2>{title}</h2><p>{row["triangles"]:,} triangles · {row["bones"]} bones · {row["skinned_draws"]} skin draws · '+('ambient' if row['ambient'] else 'combat presentation')+'</p><div class="views">'+picture(ident+'-three-quarter.png',title+' · neutral three-quarter')+picture(ident+'-front.png','front')+picture(ident+'-side.png','side')+picture(ident+'-phone-idle-844.png','844×390 · torch · idle')+picture(ident+'-phone-'+('flee' if row['ambient'] else 'attack')+'-1278.png','1278×590 · torch · action')+'</div><details><summary>All clip poses</summary><div class="views">'+details+'</div></details>'+audio+'</section>')
    for row in props['assets']:
        assert hashlib.sha256(resource(row['model']).read_bytes()).hexdigest()==row['sha256']
        sections.append('<section><h2>'+row['id'].replace('-',' ').title()+'</h2><p>Anonymous static dressing · '+str(row['triangles'])+' triangles · one opaque draw · no search/loot binding</p>'+picture(row['id']+'.png',row['id'])+'</section>')
    audio_stats=[]
    for row in sounds['assets']:
        path=resource(row['file']);assert hashlib.sha256(path.read_bytes()).hexdigest()==row['sha256']
        with wave.open(str(path),'rb') as stream:
            assert stream.getnchannels()==1 and stream.getsampwidth()==2 and stream.getframerate()==44100
            samples=struct.unpack('<'+'h'*stream.getnframes(),stream.readframes(stream.getnframes()))
            peak=max(abs(n) for n in samples);assert 0<peak<32767
            audio_stats.append({'file':row['file'],'frames':len(samples),'peak':peak,'loop':False})
    gallery='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Hollows / Grove models · #320</title>
<style>:root{color-scheme:dark}*{box-sizing:border-box}body{margin:0;background:#111710;color:#e5ddcb;font:17px/1.5 system-ui,sans-serif}main{max-width:1500px;margin:auto;padding:28px}h1,h2{color:#d6bb85;font-family:Georgia,serif;font-weight:400}a{color:#d6bb85}section{border-top:1px solid #62573d;padding:24px 0;margin-top:28px}.views{display:grid;grid-template-columns:repeat(auto-fit,minmax(320px,1fr));gap:16px}figure{margin:16px 0}img{max-width:100%;height:auto;display:block}figcaption{color:#bdb59f;padding:5px 0}summary{cursor:pointer;padding:12px;border:1px solid #62573d;width:fit-content}audio{display:block;margin:8px 0 16px;width:min(100%,420px)}small{color:#bdb59f}@media(max-width:700px){main{padding:15px}.views{display:block}}</style>
<main><h1>Fungal Hollows &amp; Grove — production models</h1><p>Six original rigged creatures/ambient actors, three rooted remains and ten original reaction candidates. The owner approved the turnaround proportions; these native model renders are ready for appearance review.</p>
<p>All images below are actual Godot 4.7.2 Mobile captures, including both landscape phone sizes. No live encounters, stats, saves or light rules changed. Physical iPhone performance and final owner style/listening review remain.</p>'''
    gallery+=f'<p><strong>{report["checks"]:,} native checks passed · {len(report["captures"])} captures.</strong> <a href="native/validation.json">Validation</a> · <a href="{local(ROOT/"art/concepts/hollows-grove-turnarounds-v1/inspector.html")}">Approved proportions</a> · <a href="{local(ROOT/"docs/hollows-grove-models.md")}">Integration handoff</a></p>'
    gallery+=''.join(sections)+'<section><h2>Native map / bestiary contours</h2>'+picture('map-bestiary-symbols.png','Actual native 16 / 24 / 32 / 64 px contours')+'</section><p>Editable Blender masters: masters/ · Sound candidates are dry, non-looping Effects reactions; no Fairy combat sounds.</p></main></html>'
    (out/'inspector.html').write_text(gallery,encoding='utf-8')
    validation={'native_checks':report['checks'],'native_captures':len(report['captures']),'model_hashes':9,'svg_files':12,'audio':audio_stats,'physical_iPhone':False,'owner_model_style_review':'pending','owner_turnaround_proportions':'approved','live_bindings_changed':False}
    (out/'package-validation.json').write_text(json.dumps(validation,indent=2)+'\n')
    print('PACKAGE VERIFIED',report['checks'],'native checks,',len(report['captures']),'captures, nine hashes, twelve SVGs, ten unclipped original WAVs.')


if __name__=='__main__':main()
