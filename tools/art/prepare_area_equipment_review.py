"""Isolated native UI project using a read-only snapshot of gear code/data."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
sys.dont_write_bytecode=True
from build_area_equipment import bind
ROOT=Path(__file__).resolve().parents[2]


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--workspace',type=Path,required=True);parser.add_argument('--output',type=Path);args=parser.parse_args()
    shared=args.workspace.resolve();out=args.output.resolve() if args.output else shared/'build/local-area-equipment-v1';project=out/'project'
    project.mkdir(parents=True,exist_ok=True);(out/'.gdignore').touch()
    # Only copy into the explicitly named ignored review project. Never mutate shared sources.
    for folder in ['scripts','data']:
        shutil.copytree(shared/folder,project/folder,dirs_exist_ok=True)
    for file in ['project.godot','icon.svg','icon.svg.import']:shutil.copy2(ROOT/file,project/file)
    for folder in ['art','audio','themes','scenes','tools']:
        link=project/folder;target=ROOT/folder
        if not link.exists():
            result=subprocess.run(['powershell','-NoProfile','-Command',f"New-Item -ItemType Junction -Path '{link}' -Target '{target}' | Out-Null"],capture_output=True,text=True)
            if result.returncode:raise RuntimeError(result.stderr)
        assert link.resolve()==target.resolve(),link
    mapping=json.loads((ROOT/'art/items/area-equipment-v1/bindings.json').read_text())
    data=project/'data/equipment/bases.json';source_hash=hashlib.sha256((shared/'data/equipment/bases.json').read_bytes()).hexdigest()
    binding=bind(data,mapping)
    assert hashlib.sha256((shared/'data/equipment/bases.json').read_bytes()).hexdigest()==source_hash
    manifest={'shared_base_sha256':source_hash,'binding_validation':binding,'shared_sources_unchanged':True,
              'snapshot':'Gear scripts/data copied into ignored private project; art/tools are isolated-checkout junctions. Source checkout is read only.',
              'source_hashes':{p:hashlib.sha256((shared/p).read_bytes()).hexdigest() for p in ['scripts/gear_model.gd','scripts/boon.gd','data/equipment/bases.json']}}
    (out/'snapshot.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print('Prepared isolated native review, five icon-only fields; shared code/data unchanged:',project)


if __name__=='__main__':main()
