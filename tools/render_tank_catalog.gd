extends SceneTree

## Render the catalog cards from the same rig and meshes as the live Garage.
## Set TANK_CARD_OUTPUT to an existing directory to preview without replacing cards.

const PREFIX := "ui_p10_"
const IMAGE_SIZE := 128
# Resolve the tank/controller dependencies in the same order as the game.
const MAIN_SCENE := preload("res://scenes/Main.tscn")

func _initialize() -> void:
	call_deferred("_render_cards")


func _render_cards() -> void:
	var output := OS.get_environment("TANK_CARD_OUTPUT")
	if output.is_empty():
		output = "res://assets/ui"
	if not DirAccess.dir_exists_absolute(output):
		push_error("Tank card output directory does not exist: " + output)
		quit(1)
		return
	root.size = Vector2i(320, 320)
	var rig := TankPreviewRig.new()
	rig.size = Vector2(320, 320)
	root.add_child(rig)
	rig.set_process(false)
	rig._turntable.rotation.y = -0.25
	rig._viewport.get_camera_3d().fov = 41.0
	var loadout := ArsenalCatalog.get_default_loadout()
	for chassis in ArsenalCatalog.get_chassis_list():
		loadout[ArsenalCatalog.SLOT_CHASSIS] = chassis.id
		rig.set_loadout(loadout)
		if not await _save_card(rig, output.path_join(PREFIX + chassis.id + ".png")):
			quit(1)
			return

	loadout[ArsenalCatalog.SLOT_CHASSIS] = ArsenalCatalog.DEFAULT_CHASSIS_ID
	rig._tank.chassis_visual.hide()
	rig._turntable.get_node("ContactShadow").hide()
	var camera := rig._viewport.get_camera_3d()
	camera.position = Vector3(1.18, 1.13, -1.44)
	camera.look_at(Vector3(0, 0.47, -0.21), Vector3.UP)
	camera.fov = 37.0
	for weapon in ArsenalCatalog.get_weapon_list():
		loadout[ArsenalCatalog.SLOT_WEAPON] = weapon.id
		rig.set_loadout(loadout)
		if not await _save_card(rig, output.path_join(PREFIX + weapon.id + ".png")):
			quit(1)
			return
	quit(0)


func _save_card(rig: TankPreviewRig, path: String) -> bool:
	for frame in range(4):
		await process_frame
	await RenderingServer.frame_post_draw
	var image := rig._viewport.get_texture().get_image()
	image.resize(IMAGE_SIZE, IMAGE_SIZE, Image.INTERPOLATE_LANCZOS)
	var error := image.save_png(path)
	if error != OK:
		push_error("Could not save %s (%s)" % [path, error_string(error)])
	return error == OK
