extends Area2D
class_name IdiotHeadBop

@onready var fill: Polygon2D = $Fill

func _ready() -> void:
	add_to_group("head_bops")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is IdiotPlayer:
		get_tree().call_group("game", "on_head_bop_hit", self)
