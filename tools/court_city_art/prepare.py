from pathlib import Path
import json,shutil
root=Path(__file__).resolve().parents[2];out=root/'build/local-court-city-v1';project=out/'project';project.mkdir(parents=True,exist_ok=True)
data=json.loads((root/'art/source/court-city-v1/generation.json').read_text(encoding='utf-8'));surfaces=[a for a in data['assets'] if a['kind']=='surface']
for a in surfaces:
 for ext in ['.png','.tres','.png.import']:
  src=(root/a['source']).with_suffix(ext)
  if src.exists():dst=project/src.relative_to(root);dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,dst)
surface_data={'assets':[{**a,'role':'wall' if a['id'].endswith('-wall') else 'floor'} for a in surfaces]}
(project/'manifest.json').write_text(json.dumps(surface_data),encoding='utf-8');(project/'all-sources.json').write_text(json.dumps(data),encoding='utf-8')
for name in ['materials.gd','sources.gd']:shutil.copyfile(root/'tools/court_city_art'/name,project/name)
(project/'project.godot').write_text('config_version=5\n[application]\nconfig/name="Court City source review"\n[rendering]\nrenderer/rendering_method="mobile"\n',encoding='utf-8');(out/'.gdignore').touch();print(project)
