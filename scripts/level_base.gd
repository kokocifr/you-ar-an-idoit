extends Node2D
class_name IdiotLevel

@export_enum("one_screen", "side_scroll") var camera_mode := "one_screen"
@export var level_size := Vector2(1100, 650)

func get_spawn() -> Marker2D:
	return get_node_or_null("PlayerSpawn") as Marker2D

func get_finish() -> Area2D:
	return get_node_or_null("Finish") as Area2D
