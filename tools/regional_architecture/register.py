"""Register source proposals only; leave existing assets and live bindings alone."""
import json
from pathlib import Path
root = Path(__file__).resolve().parents[2]
manifest = 'art/source/regional-architecture-v1/generation.json'
assets = json.loads((root / manifest).read_text(encoding='utf-8'))['assets']
path = root / 'tools/art_library/registry.json'
registry = json.loads(path.read_text(encoding='utf-8'))
for asset in assets:
    ident = 'architecture.source.' + asset['id']
    record = dict(id=ident, name=asset['name'], category='props',
        regions=[asset['region']], status='source', format='Source painting',
        scene=None, models=[], aliases=[], source=asset['source'],
        thumbnail=asset['source'], thumbnail_role='Owner-approved 2D source, not a model render',
        review='art/concepts/regional-architecture-v1/inspector.html',
        manifest=manifest, approval='Owner approved all three selected 2D paintings on 2026-12-01; model/gameplay review remains.',
        action='model_from_source', priority=48,
        notes=asset['handoff'] + ' Coordinated Claude conversion only. See docs/regional-architecture-sources.md.')
    existing = next((r for r in registry['objects'] if r['id'] == ident), None)
    if existing is None:
        registry['objects'].append(record)
    else:
        existing.update(record)
path.write_text(json.dumps(registry, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
print('Registered three source proposals; no runtime bindings changed')
