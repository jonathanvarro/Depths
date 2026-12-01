"""Regression fixtures for unsafe unused-asset conclusions (#328)."""
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import build_catalogue as lib


class CatalogueSafety(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory(prefix='depths-catalogue-')
        self.root=Path(self.temp.name);self.files=set()

    def tearDown(self):
        self.temp.cleanup()

    def put(self,path,text=''):
        file=self.root/path;file.parent.mkdir(parents=True,exist_ok=True);file.write_text(text,encoding='utf-8');self.files.add(path)

    def analyse(self):
        with patch.object(lib,'tracked',return_value=sorted(self.files)):
            return lib.analyse(self.root)

    def test_comments_do_not_mark_old_art_current(self):
        self.put('scenes/main.tscn','[ext_resource path="res://scripts/main.gd"]')
        self.put('scripts/main.gd','# load("res://art/props/old/scene.tscn")\nconst LIVE="res://art/props/new/scene.tscn"')
        self.put('art/props/old/scene.tscn');self.put('art/props/new/scene.tscn')
        a=self.analyse();self.assertIn('art/props/new/scene.tscn',a['reachable']);self.assertNotIn('art/props/old/scene.tscn',a['reachable'])

    def test_dynamic_directory_is_protected_without_claiming_live(self):
        self.put('scenes/main.tscn','[ext_resource path="res://scripts/dynamic.gd"]')
        self.put('scripts/dynamic.gd','const DIR="res://art/props/pool/"\nfunc choose(id): return load(DIR+id+".tscn")')
        self.put('art/props/pool/unseen.tscn')
        a=self.analyse();self.assertIn('art/props/pool/unseen.tscn',a['possible']);self.assertNotIn('art/props/pool/unseen.tscn',a['reachable'])

    def test_dressing_substitution_resolves_instead_of_converting_twice(self):
        self.put('scenes/main.tscn','[ext_resource path="res://scripts/dressing.gd"]')
        self.put('scripts/dressing.gd','const DIR := "res://art/dressing/cave-v1/"\nconst M := "res://art/dressing/model/"\nconst MODELS := {\n"root": M + "root.tscn",\n}\nconst WALL := ["root"]')
        self.put('art/dressing/cave-v1/root.tscn');self.put('art/dressing/model/root.tscn')
        a=self.analyse();self.assertIn('art/dressing/model/root.tscn',a['reachable']);self.assertNotIn('art/dressing/cave-v1/root.tscn',a['reachable'])

    def test_sprite_and_model_share_one_object_and_keep_fallback(self):
        self.put('data/enemies/rat.tres','[gd_resource script_class="EnemyType"]\n[ext_resource type="PackedScene" path="res://art/enemies/flat/rat.tscn" id="s"]\n[ext_resource type="PackedScene" path="res://art/enemies/solid/rat.tscn" id="m"]\nscene = ExtResource("s")\nmodel = ExtResource("m")')
        self.put('art/enemies/flat/rat.tscn','[node type="Sprite3D"]')
        self.put('art/enemies/solid/rat.tscn','[ext_resource path="res://art/enemies/solid/rat.glb"]')
        self.put('art/enemies/solid/rat.glb','binary fixture')
        with patch.object(lib,'tracked',return_value=sorted(self.files)):
            result=lib.build(self.root,{'objects':[]})
        self.assertEqual(len(result['objects']),1)
        row=result['objects'][0];self.assertEqual(row['status'],'current_3d');self.assertEqual(row['action'],'none');self.assertEqual(row['aliases'],['art/enemies/flat/rat.tscn'])

    def metadata(self):
        self.put('art/source/kit/.gdignore')
        self.put('art/source/kit/stone.png','retained master')
        self.put('art/source/kit/stone.png.import','importer="texture"\nuid="uid://stonefixture"\nsource_file="res://art/source/kit/stone.png"')

    def test_existing_unbound_replacement_is_ready_not_live(self):
        self.put('data/events/object.tres','prop="res://art/props/flat/object.tscn"')
        self.put('art/props/flat/object.tscn','[node type="Sprite3D"]')
        self.put('art/props/solid/object.tscn','[node type="MeshInstance3D"]')
        config={'objects':[{'scene':'art/props/solid/object.tscn','aliases':['art/props/flat/object.tscn'],'action':'hookup_review'}]}
        with patch.object(lib,'tracked',return_value=sorted(self.files)):result=lib.build(self.root,config)
        row=result['objects'][0];self.assertEqual(row['status'],'ready');self.assertEqual(row['binding_state'],'retained_variant_only');self.assertEqual(row['action'],'hookup_review')

    def test_only_ignored_generated_metadata_can_be_removed(self):
        self.metadata();self.put('art/items/live.png.import','importer="texture"');self.put('art/items/live.png','runtime')
        result=lib.cleanup(self.root,self.analyse());self.assertEqual([r['path'] for r in result['removable_metadata']],['art/source/kit/stone.png.import']);self.assertEqual(result['visual_deletion_candidates'],[])
        self.assertEqual(lib.remove_metadata(self.root,result['removable_metadata']),1)
        self.assertTrue((self.root/'art/source/kit/stone.png').is_file());self.assertTrue((self.root/'art/items/live.png.import').is_file())

    def test_uid_consumer_blocks_metadata_removal(self):
        self.metadata();self.put('scenes/main.tscn','[ext_resource uid="uid://stonefixture" path="res://art/source/kit/stone.png"]')
        self.assertEqual(lib.cleanup(self.root,self.analyse())['removable_metadata'],[])

    def test_explicit_tool_consumer_blocks_metadata_removal(self):
        self.metadata();self.put('tools/check.py','read("art/source/kit/stone.png.import")')
        self.assertEqual(lib.cleanup(self.root,self.analyse())['removable_metadata'],[])

    def test_changed_metadata_aborts_before_deleting_anything(self):
        self.metadata();rows=lib.cleanup(self.root,self.analyse())['removable_metadata']
        (self.root/rows[0]['path']).write_text('changed')
        with self.assertRaises(AssertionError):lib.remove_metadata(self.root,rows)
        self.assertTrue((self.root/rows[0]['path']).exists())

    def test_byte_duplicate_does_not_mean_unused(self):
        self.put('art/source/a.png','same');self.put('art/items/a.png','same')
        self.put('data/item.tres','icon="res://art/items/a.png"')
        result=lib.cleanup(self.root,self.analyse());self.assertEqual(len(result['duplicate_groups']),1);self.assertEqual(result['visual_deletion_candidates'],[])


if __name__=='__main__':unittest.main()
