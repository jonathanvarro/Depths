"""Build #328's offline art catalogue and conservative cleanup evidence.

No art is moved or deleted. Static production references are evidence of a
binding, not proof an asset is displayed in every area. Dynamic paths remain
protected. Curated records supply approvals, aliases and conversion decisions.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict, deque
import hashlib
import json
import posixpath
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
OUT = ROOT / 'docs/art-library'
TEXT = {'.gd', '.tscn', '.tres', '.json', '.py', '.html', '.md', '.cfg', '.godot', '.gdshader', '.svg', '.import'}
VISUAL = {'.png', '.jpg', '.jpeg', '.webp', '.svg', '.glb', '.gltf', '.fbx', '.blend', '.obj'}
WORLD = {'props', 'dressing', 'features', 'enemies', 'camp'}
STATUS = {'current_3d': 'Current · 3D', 'current_2d': 'Current · 2D',
          'current_art': 'Current · painted art', 'ready': 'Model / art ready',
          'concept': 'Approved concept', 'source': 'Retained sources',
          'archive': 'Archived comparison', 'review': 'Needs review'}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def tracked(root):
    return sorted(p for p in subprocess.check_output(['git', 'ls-files', '-z'], cwd=root).decode().strip('\0').split('\0') if (root/p).is_file())


def clean_gd(text):
    # Comments must not make an old binding look live; preserve # inside strings.
    return '\n'.join(re.sub(r'''("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')|#.*''',
                            lambda m: m[1] or '', line) for line in text.splitlines())


def references(text, file, files):
    """Return exact edges plus conservative directory references; no execution."""
    if file.endswith('.gd'):
        text = clean_gd(text)
    values = re.findall(r'''["']([^"'\n]+)["']''', text)
    constants = {}
    for name, value in re.findall(r'''(?:const|var)\s+(\w+)\s*(?::\s*\w+)?\s*(?::=|=)\s*["']([^"'\n]+)["']''', text):
        constants[name] = value
    expanded = list(values)
    for expr in re.findall(r'''\b[A-Z_][A-Z_0-9]*\s*\+\s*["'][^"'\n]+["']''', text):
        name, literal = re.split(r'\s*\+\s*', expr, maxsplit=1)
        if name in constants:
            expanded.append(constants[name] + literal[1:-1])
    exact, prefixes = set(), set()
    for value in expanded:
        candidates = [value.removeprefix('res://')]
        if not value.startswith(('res://', 'https:', 'http:', 'uid:', 'user:', '#')):
            candidates.append(posixpath.normpath(posixpath.join(posixpath.dirname(file), value)))
        for candidate in candidates:
            if candidate in files:
                exact.add(candidate)
            elif candidate.startswith('art/') and candidate.endswith('/'):
                prefixes.add(candidate)
    # Bare art paths in Python and catalogue documentation protect build inputs.
    for value in re.findall(r'(?:res://)?(art/[\w./+\-]+)', text):
        if value in files:
            exact.add(value)
        elif value.endswith('/'):
            prefixes.add(value)
    # Resolve directory + literal IDs, e.g. Damp Caves dressing pools. These
    # remain labelled inferred; unknown suffixes/prefix-only references are not
    # silently promoted to current objects.
    for prefix in list(prefixes):
        for value in values:
            if re.fullmatch(r'[a-z0-9_/-]+', value):
                candidate = prefix + value + '.tscn'
                if candidate in files:
                    exact.add(candidate)
    return exact, prefixes


def model_aliases(text, files):
    """Read the explicit live Dressing substitutions, not filename versions."""
    text = clean_gd(text)
    constants = dict(re.findall(r'const\s+(\w+)\s*:?=\s*"([^"]+)"', text))
    aliases = {}
    for block, old_prefix in [('MODELS', 'art/dressing/cave-v1/'), ('MODELS_BY_PATH', 'art/dressing/')]:
        match = re.search(r'const\s+' + block + r'\s*:?=\s*\{(.*?)\n\}', text, re.S)
        if not match:
            continue
        for key, expr in re.findall(r'"([^"]+)"\s*:\s*((?:\w+\s*\+\s*)?"[^"]+")', match[1]):
            parts = re.fullmatch(r'(?:(\w+)\s*\+\s*)?"([^"]+)"', expr)
            value = (constants.get(parts[1], '') if parts[1] else '') + parts[2]
            old, new = old_prefix + key + '.tscn', value.removeprefix('res://')
            if old in files and new in files and old != new:
                aliases[old] = new
    return aliases


def analyse(root):
    files = set(tracked(root))
    # Exclude this report/tool from its own evidence, so rebuilding does not
    # turn a catalogue link into a production dependency or cleanup blocker.
    inputs = {p for p in files if not p.startswith(('docs/art-library/', 'tools/art_library/'))
              and p not in {'docs/art-library.md', 'art/README.md'}}
    texts = {}
    for p in sorted(inputs):
        if Path(p).suffix in TEXT and (root / p).is_file():
            texts[p] = (root / p).read_text(encoding='utf-8-sig', errors='replace')
    edges, prefixes, incoming = {}, {}, defaultdict(set)
    for p, text in texts.items():
        edges[p], prefixes[p] = references(text, p, inputs)
        for target in edges[p]:
            incoming[target].add(p)
    aliases = model_aliases(texts.get('scripts/dressing.gd', ''), inputs)
    # Dressing's factory selects MODELS before falling back to the flat scene.
    for script in ['scripts/dressing.gd', 'scripts/fungal_dressing.gd']:
        for old, new in aliases.items():
            if old in edges.get(script, set()):
                edges[script].discard(old)
                edges[script].add(new)
                incoming[old].discard(script)
                incoming[new].add(script)
    roots = {'project.godot', 'scenes/title.tscn', 'scenes/main.tscn'}
    # Events/gear/themes are also loaded by folder listing or selected by area.
    roots |= {p for p in inputs if p.startswith(('data/', 'themes/')) and Path(p).suffix in {'.tres', '.json'}}
    reachable, parent = set(), {}
    queue = deque(sorted(roots & inputs))
    while queue:
        p = queue.popleft()
        if p in reachable:
            continue
        reachable.add(p)
        for target in sorted(edges.get(p, [])):
            parent.setdefault(target, p)
            queue.append(target)
    possible = defaultdict(set)
    for caller, dirs in prefixes.items():
        if caller in reachable:
            for directory in dirs:
                for p in inputs:
                    if p.startswith(directory):
                        possible[p].add(caller)
    return {'files': inputs, 'texts': texts, 'edges': edges, 'incoming': incoming,
            'prefixes': prefixes, 'reachable': reachable, 'possible': possible,
            'aliases': aliases, 'parent': parent}


def descendants(path, analysis):
    seen, queue = set(), [path]
    while queue:
        p = queue.pop()
        if p in seen:
            continue
        seen.add(p)
        queue.extend(analysis['edges'].get(p, set()) - seen)
    return seen


def scene_kind(paths, analysis):
    deps = set().union(*(descendants(p, analysis) for p in paths))
    models = sorted(p for p in deps if p.endswith(('.glb', '.gltf', '.obj')))
    text = '\n'.join(analysis['texts'].get(p, '') for p in deps if p.endswith('.tscn'))
    has_mesh = bool(models or 'type="MeshInstance3D"' in text)
    sprite = bool(re.search(r'type="(?:Animated)?Sprite3D"', text))
    return ('3D' if has_mesh else '2D' if sprite else 'Scripted'), models, deps


def title(path):
    p = Path(path)
    name = p.parent.name if p.stem in {'scene', 'model'} else p.stem
    return re.sub(r'-v\d+$', '', name).replace('-', ' ').replace('_', ' ').capitalize()


def region(path):
    for token, areas in [('damp-', ['Damp Caves']), ('jail-', ['Jail']), ('fortress-', ['Goblin Fortress']),
                         ('cavern-rest', ['Cavern', 'Rest Area']), ('waterworks', ['Drowned Galleries', 'Black Reservoir']),
                         ('reservoir', ['Black Reservoir']), ('fungal', ['Fungal Hollows']), ('hollows', ['Fungal Hollows']),
                         ('mine-', ['Abandoned Mines']), ('camp', ['Camp'])]:
        if token in path:
            return areas
    return ['Shared / review']


def cleanup(root, a):
    removable, duplicates = [], []
    for path in sorted(a['files']):
        if not path.startswith('art/') or not path.endswith('.import'):
            continue
        ancestor = next((p.as_posix() + '/.gdignore' for p in Path(path).parents
                         if p.as_posix() + '/.gdignore' in a['files']), None)
        if not ancestor:
            continue
        text = a['texts'][path]
        source = path.removesuffix('.import')
        uid = re.search(r'uid="([^"]+)"', text)
        explicit = [p for p, body in a['texts'].items() if p != path and
                    (path in body or Path(path).name in body or (uid and uid[1] in body))]
        if source in a['files'] and 'importer="texture"' in text and 'source_file="res://'+source+'"' in text and not explicit:
            removable.append({'path': path, 'sha256': sha((root/path).read_bytes()),
                              'source_retained': source, 'ignored_by': ancestor,
                              'reason': 'Generated texture import metadata under tracked .gdignore; no tracked path/name/UID consumer.',
                              'bytes': (root/path).stat().st_size})
    hashes = defaultdict(list)
    for path in sorted(a['files']):
        if path.startswith('art/') and Path(path).suffix in VISUAL:
            hashes[sha((root/path).read_bytes())].append(path)
    for digest, paths in sorted(hashes.items()):
        if len(paths) > 1:
            duplicates.append({'sha256': digest, 'paths': paths, 'decision': 'Retain pending purpose/link review',
                               'consumers': {p: sorted(a['incoming'].get(p, [])) for p in paths},
                               'dynamic_prefix_consumers': {p: sorted(a['possible'].get(p, [])) for p in paths}})
    return {'removable_metadata': removable, 'duplicate_groups': duplicates,
            'visual_deletion_candidates': [],
            'policy': 'No automatic visual deletion: retained sources, licences, build inputs, comparisons and dynamic lookups may be intentional.'}


def build(root, config):
    a = analyse(root)
    scenes = {p for p in a['files'] if p.startswith('art/') and p.endswith('.tscn') and p.split('/')[1] in WORLD}
    aliases = dict(a['aliases'])
    fallbacks = defaultdict(set)
    for path, text in a['texts'].items():
        if not path.startswith('data/') or 'script_class="EnemyType"' not in text:
            continue
        refs = {ident: uri.removeprefix('res://') for uri, ident in re.findall(r'\[ext_resource type="PackedScene" path="([^"]+)" id="([^"]+)"\]', text)}
        fields = dict(re.findall(r'^(scene|model)\s*=\s*ExtResource\("([^"]+)"\)', text, re.M))
        if fields.keys() >= {'scene', 'model'}:
            old, new = refs[fields['scene']], refs[fields['model']]
            if old in scenes and new in scenes and old != new:
                fallbacks[old].add(new)
    for old, models in fallbacks.items():
        if len(models) == 1:
            aliases[old] = next(iter(models))
    for row in config['objects']:
        for old in row.get('aliases', []):
            assert old in a['files'], old
            aliases[old] = row['scene']
    # Collapse pure scene wrappers (e.g. chests-v1) into their current object.
    for p in scenes:
        text = a['texts'].get(p, '')
        targets = [x for x in a['edges'].get(p, []) if x.endswith('.tscn') and x in scenes]
        if len(targets) == 1 and len(re.findall(r'^\[node ', text, re.M)) == 1 and 'instance=ExtResource' in text:
            aliases[p] = targets[0]
    def canonical(p):
        seen = set()
        while p in aliases:
            assert p not in seen, 'Alias cycle: ' + p
            seen.add(p);p = aliases[p]
        return p
    groups = defaultdict(list)
    for p in sorted(scenes):
        groups[canonical(p)].append(p)
    overrides = {r['scene']: r for r in config['objects']}
    rows = []
    for scene, paths in sorted(groups.items()):
        rule = overrides.get(scene, {})
        kind, models, deps = scene_kind([scene], a)
        active_paths = [p for p in paths if p in a['reachable']]
        status = ('current_3d' if kind == '3D' else 'current_2d' if kind == '2D' else 'review') if scene in a['reachable'] else 'ready' if active_paths and kind == '3D' else 'review'
        if rule.get('status'):
            status = rule['status']
        images = sorted(p for p in deps if p.endswith(('.png', '.svg', '.webp')))
        old_pictures = sorted(p for old in paths for p in a['edges'].get(old, []) if p.endswith('.png'))
        thumbnail = rule.get('thumbnail') or next((p for p in (old_pictures if kind == '3D' else images) if not any(t in p for t in ['-empty', '-used', '-pulse', '/pulse.'])), None)
        source = rule.get('source')
        record = {'id': rule.get('id', scene.removeprefix('art/').removesuffix('.tscn')),
                  'name': rule.get('name', title(scene)), 'category': scene.split('/')[1],
                  'regions': rule.get('regions', region(scene)), 'status': status, 'format': kind,
                  'scene': scene, 'models': models, 'aliases': sorted(p for p in paths if p != scene),
                  'manifest': next((p for p in [str(Path(scene).parent.as_posix())+'/catalog.json'] if p in a['files']), None),
                  'thumbnail': thumbnail, 'thumbnail_role': rule.get('thumbnail_role', 'Painting / texture reference' if thumbnail else ''),
                  'source': source, 'approval': rule.get('approval', 'Current binding is not a separate concept approval'),
                  'action': rule.get('action', 'review' if status == 'current_2d' and scene.split('/')[1] in {'props','dressing','features','enemies'} else 'none'),
                  'priority': rule.get('priority', 90), 'notes': rule.get('notes', ''),
                  'evidence': sorted({caller for p in active_paths for caller in a['incoming'].get(p, []) if caller in a['reachable']}),
                  'active_paths': sorted(active_paths),
                  'binding_state': 'canonical_referenced' if scene in a['reachable'] else 'retained_variant_only' if active_paths else 'unresolved',
                  'dynamic_evidence': sorted({caller for p in paths for caller in a['possible'].get(p, [])}),
                  'retention': 'Keep source, state variants and build inputs; alias does not authorize deletion.'}
        fallback_models = sorted({m for old in paths for m in fallbacks.get(old, [])})
        if fallback_models:
            record['fallback_models'] = fallback_models
            record['action'] = 'none'
            record['notes'] = 'Already has a model binding. The retained sprite is required when enemy_models is off; it is not a missing conversion or obsolete artwork.'
        if not active_paths and not rule.get('status'):
            record['notes'] = 'No resolved production path in this static scan. Dynamic references and library/test use require review.'
        rows.append(record)
    # Painted inventories and interface/portrait families are navigated as kits,
    # rather than hundreds of interchangeable face/colour export variants.
    kits = defaultdict(list)
    for p in sorted(a['files']):
        parts = p.split('/')
        if len(parts) >= 4 and parts[0] == 'art' and parts[1] in {'source','concepts','items','portraits','ui','textures','title','illustrations','third-party','materials','effects','fonts','symbols'}:
            kits['/'.join(parts[:3])].append(p)
    for kit, paths in sorted(kits.items()):
        section = kit.split('/')[1]
        active = [p for p in paths if p in a['reachable']]
        status = 'source' if section == 'source' else 'review' if section == 'concepts' else 'current_art' if active else 'review'
        review = next((p for p in paths if p.endswith('/inspector.html')), None)
        manifest = next((p for p in paths if p.endswith(('/catalog.json','/generation.json','/generation-manifest.json','/manifest.json'))), None)
        preview = next((p for p in paths if Path(p).suffix in {'.png','.svg','.webp'} and not any(x in p for x in ['/frames/','-frame-','browser-','native-'])), None)
        rows.append({'id': kit.removeprefix('art/'), 'name': title(kit+'/scene.tscn'), 'category': section,
                     'regions': region(kit), 'status': status, 'format': 'Library', 'scene': None, 'models': [], 'aliases': [],
                     'thumbnail': preview, 'thumbnail_role': 'Library sample', 'source': kit if section == 'source' else None,
                     'review': review, 'manifest': manifest, 'files': len(paths), 'bytes': sum((root/p).stat().st_size for p in paths),
                     'action': 'none', 'priority': 100, 'notes': 'Retained production inputs.' if section == 'source' else 'Browse the existing kit; a reference scan does not establish approval or obsolescence.',
                     'evidence': sorted({x for p in active for x in a['incoming'].get(p, []) if x in a['reachable']})[:12],
                     'approval': 'See selected concepts and provenance in the linked kit.', 'retention': 'Keep until curated reconciliation.'})
    for record in config.get('concepts', []):
        rows.append(record)
    art = sorted(p for p in a['files'] if p.startswith('art/'))
    report = cleanup(root, a)
    ledger = root/'tools/art_library/removed-metadata.json'
    report['removed_metadata'] = [r for r in json.loads(ledger.read_text(encoding='utf-8')) if not (root/r['path']).exists()] if ledger.exists() else []
    result = {'schema': 1, 'basis': 'Tracked checkout; production references include discovered data/themes and resolved script constants/IDs. Static evidence, not a rendered placement audit.',
              'status_labels': STATUS, 'objects': sorted(rows,key=lambda r:(r.get('priority',100),r['name'],r['id'])),
              'summary': {'tracked_art_files': len(art), 'tracked_art_bytes': sum((root/p).stat().st_size for p in art),
                          'world_scene_files': len(scenes), 'scene_objects_after_aliases': len(groups),
                          'status_counts': dict(sorted(Counter(r['status'] for r in rows).items())),
                          'conversion_queue': sum(r.get('action') not in {'none',None,'keep_2d'} for r in rows),
                          'tracked_3d_exports': sum(p.endswith(('.glb','.gltf')) for p in art)},
              'deliveries': config.get('deliveries', []), 'cleanup': report}
    return result


def remove_metadata(root, candidates):
    """Explicit, narrow cleanup: never remove visual files or recurse directories."""
    root = root.resolve()
    ledger = root/'tools/art_library/removed-metadata.json'
    previous = json.loads(ledger.read_text(encoding='utf-8')) if ledger.exists() else []
    for row in candidates:
        path = (root/row['path']).resolve()
        assert path.is_relative_to(root/'art/source'), path
        assert path.suffix == '.import' and sha(path.read_bytes()) == row['sha256']
        assert (root/row['source_retained']).is_file() and (root/row['ignored_by']).is_file()
    # Write the recoverable ledger before the first removal. If a later unlink
    # fails, the next audit reports only the paths that are actually absent.
    if candidates:
        ledger.parent.mkdir(parents=True,exist_ok=True)
        combined={r['path']:r for r in previous+candidates}
        temporary=ledger.with_suffix('.tmp')
        temporary.write_text(json.dumps(list(combined.values()),indent=2)+'\n',encoding='utf-8')
        temporary.replace(ledger)
    for row in candidates:
        (root/row['path']).unlink()
    return len(candidates)


def validate(root, data):
    ids = [r['id'] for r in data['objects']]
    assert len(ids) == len(set(ids)), 'Duplicate object IDs'
    for r in data['objects']:
        assert r['status'] in STATUS
        for key in ['scene','source','thumbnail','review','manifest']:
            if r.get(key):
                assert (root/r[key]).exists(), (r['id'], key, r[key])
        for p in r.get('models', []) + r.get('aliases', []) + r.get('evidence', []):
            assert (root/p).is_file(), (r['id'],p)
        if r['status'] == 'current_3d':
            assert r['format'] == '3D' and r.get('evidence') and r['binding_state']=='canonical_referenced', r['id']
    assert not data['cleanup']['visual_deletion_candidates']


def write(root, out, data):
    out.mkdir(parents=True, exist_ok=True)
    # Store a complete machine-readable inventory and a separate small queue.
    (out/'catalogue.json').write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    queue = [r for r in data['objects'] if r.get('action') not in {None,'none','keep_2d'}]
    (out/'conversion-queue.json').write_text(json.dumps(queue,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    (out/'cleanup.json').write_text(json.dumps(data['cleanup'],indent=2)+'\n',encoding='utf-8')
    template = (HERE/'index.template.html').read_text(encoding='utf-8')
    encoded = json.dumps(data,ensure_ascii=False).replace('<','\\u003c')
    (out/'index.html').write_text(template.replace('/*CATALOGUE_DATA*/null',encoded),encoding='utf-8')
    report = ['# Art cleanup evidence (#328)', '',
              'Generated from the tracked checkout. Runtime paths and all visual files remain unchanged.', '',
              '## Completed cleanup', '',
              f"Removed {len(data['cleanup']['removed_metadata'])} generated texture-import sidecars ({sum(r['bytes'] for r in data['cleanup']['removed_metadata']):,} bytes) from an already Godot-ignored source folder. Each passed source-file, ignored-parent, path/name consumer and UID-consumer checks. Original masters remain.", '',
              '| Removed metadata | Retained source |', '| --- | --- |']
    for row in data['cleanup']['removed_metadata']:
        report.append(f"| `{row['path']}` | [{Path(row['source_retained']).name}](../../{row['source_retained']}) |")
    report += ['', 'Hashes and exact checks are retained in [cleanup.json](cleanup.json) and `tools/art_library/removed-metadata.json`.', '',
               '## Visual duplication shortlist', '',
               f"{len(data['cleanup']['duplicate_groups'])} groups have byte-identical visuals. None is a confirmed visual deletion candidate: a source, runtime export, build input or linked comparison can legitimately share pixels. The table shows up to twenty groups with the largest duplicated byte count; inspect their recorded consumers before reconciling them.", '',
               '| Same-content copies | Duplicated bytes | Evidence / decision |', '| --- | ---: | --- |']
    groups=sorted(data['cleanup']['duplicate_groups'],key=lambda g:(-(len(g['paths'])-1)*(root/g['paths'][0]).stat().st_size,g['paths'][0]))
    for group in groups[:20]:
        links='<br>'.join(f'[{p}](../../{p})' for p in group['paths'])
        count=sum(len(v) for v in group['consumers'].values())
        dynamic=sum(len(v) for v in group['dynamic_prefix_consumers'].values())
        size=(len(group['paths'])-1)*(root/group['paths'][0]).stat().st_size
        report.append(f'| {links} | {size:,} | {count} exact consumer references; {dynamic} production directory references. Retain until purpose/link review. |')
    report += ['', '## Next reconciliation pass', '',
               '- Use the conversion queue to finish the canonical object before retiring its older variants.',
               '- Keep enemy sprite fallbacks while `enemy_models` remains an option.',
               '- Update known aliases and the callers, review galleries and build recipes together before removing a visual file.',
               '- Keep approved source paintings, editable masters, licences, generation prompts and provenance.',
               '- Refresh pending-delivery records when PRs #324/#327 merge; their absence from this checkout does not mean those assets need recreating.',
               '- No other art deletion is justified by this static audit alone.', '']
    (out/'cleanup-report.md').write_text('\n'.join(report),encoding='utf-8')
    print(json.dumps(data['summary'],indent=2))


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--root',type=Path,default=ROOT);parser.add_argument('--output',type=Path);parser.add_argument('--apply-metadata-cleanup',action='store_true');args=parser.parse_args()
    root=args.root.resolve();config=json.loads((HERE/'registry.json').read_text(encoding='utf-8'))
    data=build(root,config);validate(root,data)
    if args.apply_metadata_cleanup:
        print('Removed generated metadata only:',remove_metadata(root,data['cleanup']['removable_metadata']),flush=True)
        data=build(root,config);validate(root,data)
    write(root,args.output or root/'docs/art-library',data)


if __name__ == '__main__':
    main()
