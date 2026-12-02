"""Prepare a tiny ignored material review; canonical source PNG bytes stay untouched."""
from pathlib import Path
import json,shutil
root=Path(__file__).resolve().parents[2];out=root/'build/local-painted-batch2-v1';project=out/'project';project.mkdir(parents=True,exist_ok=True)
relative=Path('art/textures/painted-batch2-v1');shutil.copytree(root/relative,project/relative,dirs_exist_ok=True)
water=Path('art/textures/drowned-water-v1/water.gdshader');(project/water).parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(root/water,project/water)
shutil.copyfile(root/'tools/painted_batch2/check.gd',project/'check.gd')
shutil.copyfile(root/'art/source/painted-batch2-v1/generation.json',project/'manifest.json')
(project/'project.godot').write_text('config_version=5\n[application]\nconfig/name="Depths painted surface review"\n[rendering]\nrenderer/rendering_method="mobile"\nrenderer/rendering_method.mobile="mobile"\n',encoding='utf-8')
(out/'.gdignore').touch();print(project)
