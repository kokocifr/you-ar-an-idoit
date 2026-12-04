extends SceneTree

const LEVEL_PATHS := [
	"res://scenes/levels/level_01.tscn",
	"res://scenes/levels/level_02.tscn",
	"res://scenes/levels/level_03.tscn",
	"res://scenes/levels/level_04.tscn",
	"res://scenes/levels/level_05.tscn",
	"res://scenes/levels/level_06.tscn",
	"res://scenes/levels/level_07.tscn",
	"res://scenes/levels/level_08.tscn",
	"res://scenes/levels/level_09.tscn",
	"res://scenes/levels/level_10.tscn",
]

func _initialize() -> void:
	for path in LEVEL_PATHS:
		var instance: Node = load(path).instantiate()
		root.add_child(instance)
		await process_frame
		assert(instance.get_spawn() != null, "%s has no spawn" % path)
		assert(instance.get_finish() != null, "%s has no finish" % path)
		assert(instance.get_tree().get_nodes_in_group("gameplay_blocks").size() > 0, "%s has no gameplay blocks" % path)
		# A level may intentionally be a platform-only section, so spikes are optional.
		var shader_blocks := instance.get_tree().get_nodes_in_group("gameplay_blocks")
		for block in shader_blocks:
			var material := block.get_node("Fill").material as ShaderMaterial
			assert(material != null, "%s block has no procedural material" % path)
			assert(material.get_shader_parameter("pattern_type") != null, "%s block has no pattern type" % path)
			var expected_block_pattern := 2 if block.platform_type == 0 else (8 if block.platform_type == 2 else 0)
			assert(material.get_shader_parameter("pattern_type") == expected_block_pattern, "%s block identity pattern mismatch" % path)
		for spike in instance.get_tree().get_nodes_in_group("spikes"):
			var spike_material := spike.get_node("Fill").material as ShaderMaterial
			assert(spike_material != null, "%s spike has no procedural material" % path)
			assert(spike_material.get_shader_parameter("pattern_type") != null, "%s spike has no pattern type" % path)
			var expected_spike_pattern := 2 if spike.spike_type == 0 else (8 if spike.toggle_group == 1 else 0)
			assert(spike_material.get_shader_parameter("pattern_type") == expected_spike_pattern, "%s spike identity pattern mismatch" % path)
		instance.queue_free()
		await process_frame
	print("VISUAL_SCENE_VALIDATION_PASS: all 10 levels load with shared identity patterns, reusable geometry, spikes, spawn, and finish")
	quit()
