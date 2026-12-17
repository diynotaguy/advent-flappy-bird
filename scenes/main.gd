extends Node2D

var icicles_scene = preload("res://scenes/icicles.tscn")
#loading our icicles scene so we can make copies of it

const SPACING = 450.0
#how far apart each pair of icicles is

const SPAWN_AHEAD = 1500.0
#how far in front of santa we create icicles

const SAFETY_MARGIN : int = 75
const ICICLE_GAP : int = 220

var next_icicle_x = 900.0
#where the very first pair goes
var icicle_list = []
#all the icicles that currently exist, oldest first

var score : int = 0
var high_score : int = 0
var game_over : bool = false
var can_restart : bool = false

@onready var player : Node = $Player
@onready var score_label : Node = $User_interface/Score_label
@onready var message_label : Node = $User_interface/Message_label

func _ready() -> void:
	player.died.connect(_on_death)

func _process(delta: float) -> void:
	if player.started and not game_over:
		message_label.hide()
	
	#keep creating icicles until we've got enough in front of santa
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	#delete the oldest icicles once they're way behind santa.
	#(they're stored oldest first, so we only ever need to check the first one!)
	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()
		
	if Input.is_action_just_pressed("jump") and can_restart:
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(-256+SAFETY_MARGIN+ICICLE_GAP/2, 256-SAFETY_MARGIN-ICICLE_GAP/2))
	icicles.scored.connect(_on_scored)
	#randf_range picks a random decimal number between the two we give it
	add_child(icicles)
	icicle_list.append(icicles)
	
func _on_scored():
	score += 1
	score_label.text = str(score)
	if score % 5 == 0 and score != 0:
		icicles_scene = preload("res://scenes/icicles.tscn")

func _on_death() -> void:
	game_over = true
	if high_score < score:
		high_score = score
		message_label.text = "You died :/\njump to play again\nNew high score: " + str(high_score) + "!!"
	else:
		message_label.text = "You died :/\njump to play again\nHigh score: " + str(high_score)
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true
