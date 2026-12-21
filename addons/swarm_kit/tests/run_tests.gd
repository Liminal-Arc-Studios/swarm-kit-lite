extends SceneTree
## Swarm Kit test runner. No dependencies. From your project folder:
##     godot --headless -s addons/swarm_kit/tests/run_tests.gd
## Runs every test_*.gd in tests/cases/. Exit code 0 = all passed.

const CASES := "res://addons/swarm_kit/tests/cases/"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var passed := 0
	var failures: Array[String] = []
	var files := Array(DirAccess.get_files_at(CASES)).filter(func(f): return f.begins_with("test_") and f.ends_with(".gd"))
	files.sort()
	for file in files:
		print(file)
		var case: SwarmKitTestCase = load(CASES + file).new()
		case.tree = self
		case.root = root
		for m in case.get_method_list():
			var n: String = m["name"]
			if not n.begins_with("test_"):
				continue
			case.current = n
			var before := case.failures.size()
			await case.call(n)
			SwarmKitDamage.resolver = Callable()
			for c in root.get_children():
				c.queue_free()
			await process_frame
			if case.failures.size() == before:
				passed += 1
				print("  PASS ", n)
			else:
				print("  FAIL ", n)
		failures.append_array(case.failures)
	print("\n%d passed, %d failed" % [passed, failures.size()])
	for f in failures:
		print("  - ", f)
	quit(0 if failures.is_empty() else 1)
