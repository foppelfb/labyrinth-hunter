extends SceneTree
## godot --headless --path . -s res://tests/run_tests.gd [-- --only=maze] [-- --fail-sample]

## A script error aborts a test silently, so count them as failures.
class ErrorCounter extends Logger:
	var count := 0

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String,
			_editor_notify: bool, error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_SCRIPT:
			count += 1


var _errors := ErrorCounter.new()


func _initialize() -> void:
	OS.add_logger(_errors)
	_run.call_deferred()


func _run() -> void:
	Engine.set_meta("settings_path", "user://test_settings.cfg")
	DirAccess.remove_absolute("user://test_settings.cfg")
	Engine.set_meta("progress_path", "user://test_progress.cfg")
	Engine.set_meta("online_url", "")  # tests never use the network
	var args := OS.get_cmdline_user_args()
	var only := ""
	for a in args:
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	var total := 0
	var failed := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not file.begins_with("test_") or file == "test_case.gd" or not file.ends_with(".gd"):
			continue
		if only != "" and not file.contains(only):
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			print("FAIL ", file, ": does not load")
			failed += 1
			continue
		for method in script.get_script_method_list():
			var name: String = method.name
			if not name.begins_with("test_"):
				continue
			DirAccess.remove_absolute("user://test_progress.cfg")  # every test starts at level 1
			Engine.set_meta("online_url", "")
			Engine.remove_meta("online_transport")
			var case = script.new()
			case.tree = self
			var errors_before := _errors.count
			await case.call(name)
			if _errors.count > errors_before:
				case.failures.append("script error")
			for child in root.get_children():
				child.free()
			total += 1
			if case.failures.is_empty():
				continue
			failed += 1
			print("FAIL ", file, " ", name, ": ", ", ".join(case.failures.slice(0, 5)))
	if args.has("--fail-sample"):
		total += 1
		failed += 1
		print("FAIL sample: deliberate failure")
	print("%d tests, %d failed" % [total, failed])
	quit(1 if failed > 0 or total == 0 or _errors.count > 0 else 0)
