extends SceneTree

class FakeLauncher extends Launcher:
	var attempts := 0
	var process_id := -1

	func start_update_helper() -> int:
		attempts += 1
		return process_id

func _init() -> void:
	var launcher := FakeLauncher.new()
	var path := "user://test-%s.update" % OS.get_process_id()
	var body := PackedByteArray([0x7f, 0x45, 0x4c, 0x46])
	body.resize(256)
	launcher.os_platform_unix = true
	assert(launcher.valid_update_response(HTTPRequest.RESULT_SUCCESS, 200, body))
	assert(not launcher.valid_update_response(HTTPRequest.RESULT_SUCCESS, 503, body))
	assert(not launcher.valid_update_response(HTTPRequest.RESULT_TIMEOUT, 200, body))
	assert(not launcher.valid_update_response(HTTPRequest.RESULT_SUCCESS, 200, "<html>".repeat(50).to_utf8_buffer()))
	launcher.os_platform_unix = false
	assert(not launcher.valid_update_response(HTTPRequest.RESULT_SUCCESS, 200, body))
	body[0] = 0x4d
	body[1] = 0x5a
	assert(launcher.valid_update_response(HTTPRequest.RESULT_SUCCESS, 200, body))
	assert(not launcher.stage_update(path + "/missing/update", body))
	assert(launcher.attempts == 0)
	assert(not launcher.stage_update(path, body))
	assert(launcher.attempts == 1)
	assert(FileAccess.get_file_as_bytes(path) == body)
	launcher.process_id = 123
	assert(launcher.stage_update(path, body))
	assert(launcher.attempts == 2)
	DirAccess.remove_absolute(path)
	launcher.free()
	print("Update handoff checks passed")
	quit()
