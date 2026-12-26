extends Node

@export var pipe_scene : PackedScene
@export var bpm: float = 97.0
@export var beats_per_pipe : int = 1
@export var song_start_offset : float = 0.0 # will adjust later if needed

var game_running : bool
var game_over : bool
var scroll
var score
const SCROLL_SPEED : float = 20.0
var screen_size : Vector2i
var ground_height : int
var pipes : Array
const PIPE_DELAY : int = 200
const PIPE_RANGE : int = 120
var bird_one_dead : bool = false

var spawn_interval : float
var next_beat_time : float = 4.0
var travel_lead_time : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	
	var seconds_per_beat = 60.0 / bpm
	spawn_interval = seconds_per_beat * beats_per_pipe
	
	var spawn_x = screen_size.x + PIPE_DELAY
	var distance_to_bird = spawn_x - $Bird1.position.x
	travel_lead_time = distance_to_bird / SCROLL_SPEED
	
	new_game()

func new_game():
	# reset vars
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	$ScoreLabel.text = "SCORE: " + str(score)
	$GameOver.hide()
	get_tree().call_group("pipes", "queue_free")
	pipes.clear()
	bird_one_dead = false
	$Bird1.reset()
	
	next_beat_time = song_start_offset
	while next_beat_time < travel_lead_time:
		next_beat_time += spawn_interval
	
func _input(event):
	if game_over == false:
		if game_running == false:
			if (event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT)) \
			or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_W):
				start_game()
		elif event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_W and $Bird1.flying and not bird_one_dead:
				$Bird1.flap()
				check_top($Bird1)

func start_game():
	game_running = true
	$Bird1.flying = true
	$Bird1.flap()
	$MusicPlayer.play()
	$Visualizer.set_process(true)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if game_running:
		var move_amount = SCROLL_SPEED * delta
		scroll += move_amount
		# reset scroll
		if scroll >= screen_size.x:
			scroll = 0
		# move ground node
		$Ground.position.x = -scroll
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED
			
		var song_position = $MusicPlayer.get_playback_position() + AudioServer.get_time_since_last_mix()
		song_position -= AudioServer.get_output_latency()
		
		if song_position + travel_lead_time >= next_beat_time:
			generate_pipes()
			next_beat_time += spawn_interval
	
func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	# Pass the bird that hit the pipe into the signal callback
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)
	
func scored():
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)

func check_top(bird):
	if bird.position.y < 0:
		kill_bird(bird)

func kill_bird(bird):
	if bird == $Bird1 and not bird_one_dead:
		bird_one_dead = true
		$Bird1.falling = true
		$Bird1.flying = false
		
	check_game_over()

func check_game_over():
	if bird_one_dead:
		stop_game()
		
func stop_game():
	$MusicPlayer.stop()
	$GameOver.show()
	$Bird1.flying = false
	game_running = false
	game_over = true

# Make sure your Pipe and Ground scripts emit the body/bird that collided!
func bird_hit(body):
	kill_bird(body)

func _on_ground_hit(body) -> void:
	if body == $Bird1:
		$Bird1.falling = false
		kill_bird($Bird1)

func _on_game_over_restart() -> void:
	new_game()
