"""Wrappers, static scenes and original code-native map/bestiary contours."""
import hashlib
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'art/enemies/hollows-grove-v1';URI='res://art/enemies/hollows-grove-v1/'
DRESS=ROOT/'art/dressing/hollows-remains-v1';DURI='res://art/dressing/hollows-remains-v1/'


def main():
    source=(ART/'surface.gdshader').read_text()
    fade=source.replace('render_mode diffuse_burley','render_mode depth_prepass_alpha, diffuse_burley').replace(' // Normal bodies are opaque. Only the explicit fade sibling writes alpha.',' ALPHA=opacity; // Explicit cached fade only.')
    (ART/'surface-fade.gdshader').write_text(fade)
    catalog=json.loads((ART/'catalog.json').read_text())
    for row in catalog['assets']:
        ident=row['id'];bounds=', '.join('"%s": AABB(%s)'%(k,', '.join(f'{n:.6f}' for n in v)) for k,v in row['pose_bounds'].items())
        held=[p for p in ['wind_up','brace','guard','drift'] if p in row['clips']]
        row['loops']=['idle']+(['drift'] if row['ambient'] else ['walk','run'])+[p for p in held if p!='drift']
        row['scene']=URI+ident+'.tscn'
        text='[gd_scene load_steps=3 format=3]\n'+f'[ext_resource type="Script" path="{URI}actor.gd" id="script"]\n[ext_resource type="PackedScene" path="{URI}{ident}.glb" id="model"]\n'
        text+='[node name="HollowsCreature" type="Node3D"]\nscript=ExtResource("script")\n'
        text+=f'pose_bounds={{{bounds}}}\nambient={str(row["ambient"]).lower()}\nmetadata/asset_id="{ident}"\nmetadata/visual_height={row["height"]:.6f}\n'
        if held:text+='held_poses=PackedStringArray('+','.join('"'+p+'"' for p in held)+')\n'
        text+='[node name="Model" parent="." instance=ExtResource("model")]\n'
        (ART/(ident+'.tscn')).write_text(text)
    props=json.loads((DRESS/'catalog.json').read_text())
    for row in props['assets']:
        ident=row['id'];row['scene']=DURI+ident+'.tscn'
        text=f'[gd_scene load_steps=3 format=3]\n[ext_resource type="Script" path="{DURI}appearance.gd" id="script"]\n[ext_resource type="PackedScene" path="{DURI}{ident}.glb" id="model"]\n[node name="RootedRemains" type="Node3D"]\nscript=ExtResource("script")\nmetadata/asset_id="{ident}"\n[node name="Model" parent="." instance=ExtResource("model")]\n'
        (DRESS/(ident+'.tscn')).write_text(text)
    shapes={
        'shelfbound':'<path d="M56 9L70 9L74 24L69 33L71 60L82 79L83 116L72 116L64 86L54 116L43 116L47 78L51 48L36 43L21 39L23 32L44 26L22 23L25 16L49 18Z"/><path d="M76 54L94 45L99 10L103 10L100 117L94 117L94 56L78 65Z"/>',
        'fallen-explorer':'<path d="M45 24Q49 8 66 10L83 23L78 40L89 57L79 78L83 115L70 115L62 88L51 115L39 115L46 75L32 72L35 44L21 39L25 30Z"/><path d="M34 53L24 77L14 106L19 110L34 85L43 61Z"/>',
        'root-brute':'<path d="M23 38L13 20L40 30L57 19L78 30L106 20L97 43L111 59L119 102L90 110L81 74L72 93L78 113L61 115L54 91L43 113L26 112L28 83L10 105L4 82L12 56Z"/>',
        'hollow-sentinel':'<path d="M47 20L49 7L68 8L75 20L68 36L91 34L102 53L94 63L83 53L86 83L83 116L69 116L62 88L53 116L40 116L42 80L44 44L32 56L23 53L29 36Z"/><path d="M18 7L23 7L23 116L17 116L17 35L4 30L6 15L17 18Z"/>',
        'flower-knight':'<path d="M53 27Q29 21 35 7Q49 1 59 15Q66 0 78 5Q93 18 73 27L67 40L82 45L81 63L74 76L76 116L66 116L61 86L56 116L46 116L47 76L40 59L45 44L55 39Z"/><path d="M24 9L28 1L32 9L29 20L29 119L25 119Z"/><path d="M89 49L107 37L117 72L100 108L86 82Z"/>',
        'fairy-light':'<path d="M63 11Q105 26 98 63Q95 88 70 100L65 122L60 121L58 103Q20 88 27 59Q31 35 63 11ZM62 25Q39 43 39 65Q37 84 59 94Q84 85 87 62Q90 41 62 25Z" fill-rule="evenodd"/><circle cx="63" cy="65" r="13"/>'}
    icons=ROOT/'art/ui/hollows-grove-v1';icons.mkdir(parents=True,exist_ok=True)
    for row in catalog['assets']:
        ident=row['id']
        for role,size in [('map',32),('bestiary',128)]:
            path=icons/(ident+'-'+role+'.svg')
            path.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 128 128"><g fill="#e6dac1">{shapes[ident]}</g></svg>\n')
            row['map_symbol' if role=='map' else 'bestiary_thumbnail']='res://'+path.relative_to(ROOT).as_posix()
    for path,data in [(ART/'catalog.json',catalog),(DRESS/'catalog.json',props)]:path.write_text(json.dumps(data,indent=2)+'\n')
    # Preserve all original painting hashes; record the owner's subsequent review.
    path=ROOT/'art/concepts/hollows-grove-turnarounds-v1/generation.json';data=json.loads(path.read_text())
    data['stage']='Six turnaround proportions approved for modelling; production geometry has separate validation.'
    data['owner_approval']={'date':'2026-11-29','quote':'Yes, these proportions are great','scope':'Six turnaround proportions and shared metric scale proposal, not automatic final model/style approval.'}
    data['validation']['owner_review']='approved proportions in chat 2026-11-29'
    for row in data['assets']:
        row['approval']='proportions approved for modelling'
        assert hashlib.sha256((path.parent/row['file']).read_bytes()).hexdigest()==row['sha256']
    path.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n')
    print('Prepared six wrappers, three static scenes and twelve original SVG contours; approval recorded.')


if __name__=='__main__':main()
