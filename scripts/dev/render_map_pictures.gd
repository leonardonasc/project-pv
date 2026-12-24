extends SceneTree
## Refaz os desenhos do mapa do mundo e o fundo do menu principal a partir das cenas.
## Rodar com janela, depois de mudar um mapa ao ar livre:
##   godot --path . --script scripts/dev/render_map_pictures.gd
## Vão para assets/ porque derivam da arte dos pacotes, que não pode ser redistribuída.

const ATLAS := "res://resources/world/map/world_atlas.tres"
const FOLDER := "res://assets/generated/world_map/"
const TITLE_MAP := &"village"
const TITLE_AREA := Rect2i(96, 64, 720, 420)


func _initialize() -> void:
	call_deferred("_render")


func _render() -> void:
	var atlas := load(ATLAS) as WorldAtlas
	var open := atlas.without(root.get_node("WorldManager").closed_maps)
	for region in atlas.regions:
		var pixels := (open if region in open.regions else atlas).tile_pixels()
		var map := (load("res://scenes/levels/%s.tscn" % region.map_id) as PackedScene).instantiate() as WorldMap
		map.get_node("Player").free()
		var view := SubViewport.new()
		view.size = map.map_size_tiles * WorldMap.TILE
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		root.add_child(view)
		view.add_child(map)
		for _frame in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var picture := view.get_texture().get_image()
		if region.map_id == TITLE_MAP:
			picture.get_region(TITLE_AREA).save_png(FOLDER + "title.png")
		picture.resize(map.map_size_tiles.x * pixels, map.map_size_tiles.y * pixels, Image.INTERPOLATE_LANCZOS)
		picture.save_png(FOLDER + "%s.png" % region.map_id)
		view.free()
	quit()
