extends Node3D
## Floor-two growth: cosmetic, seeded, outside encounters and usable places.
const BaseDressing:=preload("res://scripts/dressing.gd")
const Settings:=preload("res://scripts/settings.gd")
const ART:="res://art/dressing/"
const WALL:=["cave-v1/wall-fungus","landmarks-v1/wall-roots","cave-v1/flowstone","cave-v1/cracks-rubble"]
const ROOF:=["cave-v2/moss-curtain","landmarks-v1/root-curtain-b","cave-v1/stalactite-single"]
const EDGE:=["cave-v2/floor-fungus","cave-v1/stalagmite-stub","cave-v1/stalagmite-broken"]
const FLOOR:=["cave-v1/puddle-small","cave-v1/floor-gravel"]
const HEIGHTS:={"wall-fungus":0.85,"wall-roots":1.15,"flowstone":1.25,"cracks-rubble":0.45}
const PULSE:=preload("res://art/effects/ambient-v1/fungus-pulse.tres")
const DRIP:=preload("res://art/effects/ambient-v1/drip.tres")
const Hollows:=preload("res://scripts/hollows.gd")
const GLOW_CAPS:="res://art/dressing/cave-growth-3d-v1/mushroom-clump.tscn"
const GLOW_SHELF:="res://art/dressing/cave-growth-3d-v1/shelf-fungus.tscn"
## The rooted remains (#320): anonymous, never searchable. Against a wall at
## a room's edge, the walking centre clear; about one clear wall cell in
## this many, from its own dice so the other pieces stay put.
const REMAINS:=["res://art/dressing/hollows-remains-v1/seated-husk.tscn","res://art/dressing/hollows-remains-v1/cloak-helmet-mound.tscn","res://art/dressing/hollows-remains-v1/buried-ribs.tscn"]
const REMAINS_EVERY:=28
## The glowing rooms' light (#304): a soft cold green from the caps.
const GLOW_COLOUR:=Color("#9fbf86")
const GLOW_ENERGY:=0.85
var _motion:=true
var _animations:Array[AnimatedSprite3D]=[]
var _drips:Array[Node3D]=[]

static func clear_cell(map,cell:Vector2i,avoid:Dictionary) -> bool:
	return BaseDressing._clear(map,cell) and not avoid.has(cell) and not map.encounter_zones.has(cell)

static func dress(level:Node3D,map,depth:int,seed:int,cell_size:float,wall_height:float,avoid:Dictionary={}) -> int:
	var root=load("res://scripts/fungal_dressing.gd").new()
	root.name="Dressing"
	level.add_child(root)
	var rng:=RandomNumberGenerator.new();rng.seed=hash([seed,depth,"fungal-caverns"])
	for y in map.height:
		for x in map.width:
			var cell:=Vector2i(x,y)
			if not clear_cell(map,cell,avoid) or rng.randi()%3!=0:continue
			var sides:=BaseDressing._wall_sides(map,cell)
			if sides.is_empty():continue
			var side:Vector2i=sides[rng.randi()%sides.size()]
			var centre:=Vector3(x*cell_size,0,y*cell_size)
			var roll:=rng.randi()%10
			var id:String
			var at:Vector3
			var yaw:=0.0
			if roll<5:
				id=WALL[rng.randi()%WALL.size()]
				at=centre+Vector3(side.x,0,side.y)*(cell_size/2.0-0.025)
				at.y=HEIGHTS[id.get_file()]
				yaw=BaseDressing._yaw_facing(-side)
			elif roll<7:
				id=ROOF[rng.randi()%ROOF.size()]
				at=centre+Vector3(side.x,0,side.y)*cell_size*0.34
				at.y=wall_height-0.02
				if id.ends_with("moss-curtain") and rng.randi()%3==0:id+="-lit"
			elif roll<9:
				id=EDGE[rng.randi()%EDGE.size()]
				at=centre+Vector3(side.x,0,side.y)*cell_size*0.38
				if id.ends_with("floor-fungus") and rng.randi()%3==0:id+="-lit"
			else:
				id=FLOOR[rng.randi()%FLOOR.size()]
				at=centre+Vector3(side.x,0,side.y)*cell_size*0.24
				yaw=rng.randi_range(0,3)*PI/2.0
			var model:String=BaseDressing.MODELS_BY_PATH.get(id,"")  # a 3D piece where there is one (#243; the rest from #302's kit)
			var piece:Node3D=load(model if model!="" else ART+id+".tscn").instantiate()
			if model!="" and "glow_enabled" in piece and (id.ends_with("-lit") or id.ends_with("wall-fungus")):
				piece.glow_enabled=true  # the caverns' fungus glows (mood only)
				piece.set_motion(Settings.get_value("flashes"))
			elif model!="" and piece.has_method("set_motion"):
				piece.set_motion(Settings.get_value("flashes"))  # the lit moss curtain's slow pulse (#302)
			piece.position=at;piece.rotation.y=yaw
			piece.set_meta("dressing_id",id.get_file());piece.set_meta("cell",cell)
			piece.set_meta("mount","wall" if roll<5 else ("ceiling" if roll<7 else ("edge" if roll<9 else "floor")))
			root.add_child(piece)
			if id.ends_with("puddle-small") and model=="":piece.get_node("Sprite").modulate*=Color(0.7,0.76,0.6,1)
			if id.ends_with("wall-fungus") and model=="":
				root._effect(piece,PULSE,Vector3(0,0,0.03),0.0045,0.5)
			elif id.ends_with("flowstone") and rng.randi()%2==0:
				# A solid drip from the roof in front of the flowstone (#302's
				# drip, falling to this floor; still when effects are off).
				var drip:Node3D=load(BaseDressing.MINE_DRY+"drip.tscn").instantiate()
				drip.fall_distance=wall_height-0.04
				drip.phase_offset=posmod(hash(cell),28)/10.0  # not from the dressing dice, so the other pieces stay put
				drip.position=Vector3(at.x,wall_height,at.z)-Vector3(side.x,0,side.y)*0.12
				drip.set_meta("dressing_id","drip");drip.set_meta("cell",cell);drip.set_meta("mount","ceiling")
				root.add_child(drip)
				root._drips.append(drip)
				drip.set_motion(Settings.get_value("flashes"))
			for sprite:AnimatedSprite3D in piece.find_children("*","AnimatedSprite3D",true,false):
				sprite.frame=rng.randi()%sprite.sprite_frames.get_frame_count(&"loop")
				root._animations.append(sprite)
	root._dress_glow(map,cell_size,wall_height,avoid,rng)
	root._dress_remains(map,seed,depth,cell_size,avoid)
	root._motion=not Settings.get_value("flashes");root._sync_motion()
	return root.get_child_count()

## The Hollows' glowing rooms (#304, hollows.gd): glowing caps along the
## walls and one soft light that really lights the room (the rule that
## counts it as the party's light is Hollows.in_glow, not this).
func _dress_glow(map,cell_size:float,wall_height:float,avoid:Dictionary,rng:RandomNumberGenerator) -> void:
	for room:Array in Hollows.pockets(map):
		var centre:=Vector3.ZERO
		for c:Vector2i in room:centre+=Vector3(c.x*cell_size,0,c.y*cell_size)
		centre/=room.size()
		var light:=OmniLight3D.new()
		light.name="GlowPocket"
		light.light_color=GLOW_COLOUR;light.light_energy=GLOW_ENERGY
		light.omni_range=cell_size*(1.6+sqrt(room.size())*0.55)
		light.omni_attenuation=1.4
		light.shadow_enabled=false
		light.position=centre+Vector3(0,wall_height*0.55,0)
		light.set_meta("dressing_id","glow-pocket");light.set_meta("cell",room[0]);light.set_meta("mount","light")
		add_child(light)
		var edges:Array=room.filter(func(c):return BaseDressing._clear(map,c) and not avoid.has(c) and not BaseDressing._wall_sides(map,c).is_empty())
		var placed:=0
		for c:Vector2i in edges:
			if placed>=clampi(room.size()/3,2,5) or rng.randi()%2==0:continue
			var sides:=BaseDressing._wall_sides(map,c)
			var side:Vector2i=sides[rng.randi()%sides.size()]
			var on_wall:=placed%2==1
			var piece:Node3D=load(GLOW_SHELF if on_wall else GLOW_CAPS).instantiate()
			var at:=Vector3(c.x*cell_size,0,c.y*cell_size)+Vector3(side.x,0,side.y)*(cell_size/2.0-0.03 if on_wall else cell_size*0.36)
			if on_wall:at.y=0.9
			piece.position=at
			piece.rotation.y=BaseDressing._yaw_facing(-side) if on_wall else rng.randf()*TAU
			piece.glow_enabled=true
			piece.set_motion(Settings.get_value("flashes"))
			piece.set_meta("dressing_id","glow-"+("shelf" if on_wall else "caps"));piece.set_meta("cell",c);piece.set_meta("mount","wall" if on_wall else "edge")
			add_child(piece)
			placed+=1

func _dress_remains(map,seed:int,depth:int,cell_size:float,avoid:Dictionary) -> void:
	var rng:=RandomNumberGenerator.new();rng.seed=hash([seed,depth,"rooted-remains"])
	var taken:={}
	for child in get_children():
		if child.has_meta("cell"):taken[child.get_meta("cell")]=true
	for y in map.height:
		for x in map.width:
			var cell:=Vector2i(x,y)
			if rng.randi()%REMAINS_EVERY!=0 or taken.has(cell) or not clear_cell(map,cell,avoid) or not map._is_room_cell(cell):continue
			var sides:=BaseDressing._wall_sides(map,cell)
			if sides.is_empty():continue
			var side:Vector2i=sides[rng.randi()%sides.size()]
			var path:String=REMAINS[rng.randi()%REMAINS.size()]
			var piece:Node3D=load(path).instantiate()
			piece.position=Vector3(x*cell_size,0,y*cell_size)+Vector3(side.x,0,side.y)*cell_size*(0.39 if path.ends_with("seated-husk.tscn") else 0.26)
			piece.rotation.y=BaseDressing._yaw_facing(-side)  # +Z out from the wall
			piece.set_meta("dressing_id",path.get_file().get_basename());piece.set_meta("cell",cell);piece.set_meta("mount","floor")
			add_child(piece)
			taken[cell]=true

func _effect(parent:Node3D,frames:SpriteFrames,at:Vector3,pixel:float,alpha:float) -> void:
	var sprite:=AnimatedSprite3D.new()
	sprite.sprite_frames=frames;sprite.animation=&"loop";sprite.position=at;sprite.pixel_size=pixel
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.shaded=frames==DRIP;sprite.modulate.a=alpha
	parent.add_child(sprite)

func _process(_delta:float) -> void:
	_sync_motion()

func _sync_motion() -> void:
	var motion:bool=Settings.get_value("flashes")
	if motion==_motion:return
	_motion=motion
	for drip in _drips:
		drip.set_motion(motion)
	for sprite:AnimatedSprite3D in _animations:
		if motion:sprite.visible=true;sprite.play(&"loop")
		else:
			sprite.pause()
			sprite.visible=sprite.sprite_frames!=DRIP
