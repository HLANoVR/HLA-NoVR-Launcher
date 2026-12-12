extends SceneTree

func _init() -> void:
	var launcher := Launcher.new()
	var menu := GameMenu.new()
	menu.launcher = launcher
	launcher.installation_path = "user://bindings-test-%s" % OS.get_process_id()
	var dir := launcher.installation_path + "/game/hlvr/scripts/vscripts"
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir + "/bindings.lua"
	var source := "JUMP_ALT = \"A\"\r\n\r\n-- JUMP = \"B\"\r\n  JUMP\t= \"SPACE\" -- jump = action\r\nINVERT_MOUSE_Y = true\r\nMOUSE_SENSITIVITY = 35"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(source)
	file.close()
	menu.write_to_bindings_file("JUMP", "J")
	var expected := source.replace("\"SPACE\"", "\"J\"")
	assert(FileAccess.get_file_as_string(path) == expected)
	menu.write_to_bindings_file("JUMP", "J")
	menu.write_to_bindings_file("UNKNOWN", 0)
	menu.button_invert_y = Button.new()
	menu.slider_mouse_sensitivity = HSlider.new()
	menu.label_mouse_sensitivity = Label.new()
	menu.slider_mouse_sensitivity.value_changed.connect(func(_value): assert(false))
	for i in 2:
		menu.read_bindings_file()
		assert(menu.invert_y and menu.slider_mouse_sensitivity.value == 35)
	assert(FileAccess.get_file_as_string(path) == expected)
	menu.write_to_bindings_file("INVERT_MOUSE_Y", false)
	assert(FileAccess.get_file_as_string(path) == expected.replace("true", "false"))
	menu.button_invert_y.free()
	menu.slider_mouse_sensitivity.free()
	menu.label_mouse_sensitivity.free()
	menu.free()
	launcher.free()
	DirAccess.remove_absolute(path)
	print("Binding file checks passed")
	quit()
