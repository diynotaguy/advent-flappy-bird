extends Node2D

signal scored

var score : int = 0

@onready var top : Node = $Top_icicle
@onready var bottom : Node = $Bottom_icicle
@onready var score_zone : Node = $Score_zone/CollisionShape2D

func _ready() -> void:
	print(top.position, bottom.position, score_zone.shape.get_rect().size)

func _on_score_zone_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		scored.emit()
		score += 1
	
	if score % 5 == 0 and score != 0:
		top.position += Vector2(0,50)
		bottom.y += Vector2(0, -50)
		score_zone.shape.get_rect().size -= Vector2(0, 100)
