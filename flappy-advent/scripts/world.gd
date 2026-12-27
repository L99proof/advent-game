extends Node


const obstacle1 = preload("uid://dfs8xnh3xxy5m")
const obstacle2 = preload("uid://ciro8ro5hr1b1")
#loading our icicles scene so we can make copies of it

const SPACING = 450.0
#how far apart each pair of icicles is

const SPAWN_AHEAD = 1500.0
#how far in front of santa we create icicles

var GAP_Y_MIN = 110
var GAP_Y_MAX = -70
#the lowest and highest the centre of the gap can be.
#(the playable area is from y=64 to y=576, our gap is 220 tall,
#and i left a 30px margin so the gap never touches the floor or ceiling)

var next_icicle_x = 900.0
#where the very first pair goes

var icicle_list = []
#all the icicles that currently exist, oldest first
var gap = 150
var game_over = false
var can_restart = false
#space between the top and bottom obstacles
@onready var player: CharacterBody2D = $santa
@onready var score_label: Label = $UI/ScoreLabel
@onready var message_label: Label = $UI/MessageLabel

func _ready() -> void:
	player.died.connect(_on_player_died)

func _process(delta: float) -> void:
	if player.started and not game_over:
		message_label.hide()
	score_label.text = "score: " + str(Globals.score)
	#keep creating icicles until we've got enough in front of santa
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	#delete the oldest icicles once they're way behind santa.
	#(they're stored oldest first, so we only ever need to check the first one!)
	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()
	if can_restart and Input.is_action_just_pressed("jump"):
		Globals.score = 0
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var oby1 = obstacle1.instantiate()
	var oby2 = obstacle2.instantiate()
	var location = randf_range(GAP_Y_MIN, GAP_Y_MAX)
	oby1.position = Vector2(x, location)
	if gap < 215:
		gap = 150 * (1+(player.global_position.x/50000))
	if GAP_Y_MIN > 75:
		GAP_Y_MAX -= 1
		GAP_Y_MIN -= 1
	oby1.get_child(-1).scored.connect(_on_scored) #NEW
	oby2.position = Vector2(x, (location - gap))
	#randf_range picks a random decimal number between the two we give it
	add_child(oby1)
	add_child(oby2)
	icicle_list.append(oby1)
	icicle_list.append(oby2)

func _on_scored() -> void: #NEW
	Globals.score += 1
	score_label.text = str(Globals.score)
func _on_player_died() -> void: #NEW
	game_over = true
	message_label.text = "we NEED to deliver these presents santa\npress jump to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	#"await" pauses this function for half a second so you can't instantly restart
	#by accident while you're still spamming the jump button
	can_restart = true
