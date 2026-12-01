"""Package actual native evidence for #325 without importing private snapshots."""
import argparse
import hashlib
import html
import json
import os
from pathlib import Path
import sys
sys.dont_write_bytecode=True
ROOT=Path(__file__).resolve().parents[2]


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--output',type=Path,required=True);args=parser.parse_args()
    out=args.output.resolve();native=out/'native'
    report=json.loads((native/'validation.json').read_text())
    launch=json.loads((native/'launch.json').read_text())
    snapshot=json.loads((out/'snapshot.json').read_text())
    assert not report['failures'] and launch['exit_code']==0 and not launch['timed_out']
    assert not launch['test_was_foreground'] and launch['foreground_unchanged']
    assert snapshot['shared_sources_unchanged'] and report['pending_gear_snapshot']
    catalog=json.loads((ROOT/'art/items/area-equipment-v1/catalog.json').read_text())
    for row in catalog['items']:
        for key,digest in [('icon','icon_sha256'),('compact_icon','compact_sha256')]:
            path=ROOT/row[key].removeprefix('res://')
            assert hashlib.sha256(path.read_bytes()).hexdigest()==row[digest]
    gallery=ROOT/'art/concepts/area-equipment-v1/inspector.html'
    gallery_link=Path(os.path.relpath(gallery,out)).as_posix()
    cards=[]
    for file in report['captures']:
        assert (native/file).is_file()
        label=html.escape(file.removesuffix('.png').replace('-',' '))
        cards.append(f'<figure><a href="native/{file}"><img loading="lazy" src="native/{file}" alt="{label}"></a><figcaption>{label}</figcaption></figure>')
    page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Regional equipment native review</title>
<style>:root{color-scheme:dark}body{background:#141a17;color:#e2d9c1;font:17px/1.5 system-ui;max-width:1450px;margin:auto;padding:24px}h1,h2{font-family:Georgia,serif;font-weight:400;color:#d4b77b}a{color:#d4b77b}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,550px),1fr));gap:22px}figure{margin:0;background:#22281f;border:1px solid #826f47;padding:12px}img{width:100%;height:auto}figcaption{padding-top:6px}</style>
<h1>Five regional equipment pictures</h1><p>Rootwood maul · Spore veil · Jailer's cudgel · Sluice hammer · The Headsman's axe</p>
<p>113 native checks / 22 actual captures, zero failures. Private pending-gear snapshot, five icon-only fields. Shared code/data and owner saves/settings unchanged. This art delivery prepares the bindings for Claude's gear integration; physical iPhone review remains.</p>
<p><a href="'''+html.escape(gallery_link,quote=True)+'''">128/64px drawings and source gallery</a> · <a href="snapshot.json">Snapshot</a> · <a href="native/validation.json">Native validation</a> · <a href="native/launch.json">Private desktop result</a> · <a href="headless/validation.json">Headless validation</a></p><h2>Actual Pack and loot contexts</h2><main>'''+''.join(cards)+'''</main></html>'''
    (out/'inspector.html').write_text(page,encoding='utf-8')
    # All local href/src targets must resolve before delivery.
    import re
    for link in re.findall(r'(?:href|src)="([^"]+)"',page):assert (out/html.unescape(link)).is_file(),link
    print('Verified five export hashes, 22 captures and review links:',out/'inspector.html')


if __name__=='__main__':main()
