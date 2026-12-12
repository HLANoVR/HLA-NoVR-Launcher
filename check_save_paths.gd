extends SceneTree

func _init() -> void:
	var launcher := Launcher.new()
	var menu := GameMenu.new()
	menu.launcher = launcher
	menu.button_difficulty = Button.new()
	menu.button_dev_commentary = Button.new()
	var fixture := "user://save-check-%s" % OS.get_process_id()
	for folder: String in ["save", "SAVE"]:
		launcher.installation_path = fixture + "/" + folder
		var root := launcher.installation_path + "/game/hlvr/" + folder
		DirAccess.make_dir_recursive_absolute(root + "/s1")
		var file := FileAccess.open(root + "/s1/quick.sav", FileAccess.WRITE)
		file.close()
		var path := root + "/personal.cfg"
		var cfg := "\t\"setting.skill\"\t\"3\"\r\n\r\n// \"setting.skill\" \"2\"\r\n\t\"setting.commentary\" \"1\""
		file = FileAccess.open(path, FileAccess.WRITE)
		file.store_string(cfg)
		file.close()
		menu.vbox_load_game_slot_buttons = VBoxContainer.new()
		menu.retrieve_save_files("s1")
		assert(menu.vbox_load_game_slot_buttons.get_child_count() == 1)
		menu.read_save_cfg_file()
		menu.read_save_cfg_file()
		assert(menu.difficulty == 3 and menu.dev_commentary)
		assert(FileAccess.get_file_as_string(path) == cfg)
		menu._on_button_dev_commentary_pressed()
		assert(FileAccess.get_file_as_string(path) == cfg.replace('"1"', '"0"'))
		menu._on_button_difficulty_pressed()
		assert(FileAccess.get_file_as_string(path) == cfg.replace('"1"', '"0"').replace('"3"', '"0"'))
		menu.vbox_load_game_slot_buttons.free()
		DirAccess.remove_absolute(path)
		DirAccess.remove_absolute(root + "/s1/quick.sav")
	menu.button_difficulty.free()
	menu.button_dev_commentary.free()
	menu.free()
	launcher.free()
	print("Save path checks passed")
	quit()
