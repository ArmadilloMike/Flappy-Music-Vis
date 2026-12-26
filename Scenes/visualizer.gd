extends Node2D

@export var pipe_texture: Texture2D
@export var bar_count: int = 24
@export var min_freq: float = 20.0
@export var max_freq: float = 8000.0
@export var min_db: float = 60.0
@export var max_height: float = 250.0
@export var bar_alpha: float = 0.25

var spectrum: AudioEffectSpectrumAnalyzerInstance
var bottom_bars: Array[Sprite2D] = []
var top_bars: Array[Sprite2D] = []

func _ready() -> void:
	var bus_idx = AudioServer.get_bus_index("Music")
	spectrum = AudioServer.get_bus_effect_instance(bus_idx, 0)
	
	var screen_size = get_viewport_rect().size
	var spacing = screen_size.x / float(bar_count)
	var bar_scale_x = (spacing * 0.8) / pipe_texture.get_width()
	
	for i in range(bar_count):
		var bottom_sprite = Sprite2D.new()
		bottom_sprite.texture = pipe_texture
		bottom_sprite.centered = false
		bottom_sprite.flip_v = true
		bottom_sprite.rotation_degrees = 180
		bottom_sprite.position = Vector2(i * spacing + (spacing * 0.8), screen_size.y)
		bottom_sprite.scale.x = bar_scale_x
		bottom_sprite.modulate = Color(1, 1, 1, bar_alpha)
		
		add_child(bottom_sprite)
		bottom_bars.append(bottom_sprite)
		
		var top_sprite = Sprite2D.new()
		top_sprite.texture = pipe_texture
		top_sprite.centered = false
		top_sprite.position = Vector2(i * spacing, 0)
		top_sprite.scale.x = bar_scale_x
		top_sprite.modulate = Color(1, 1, 1, bar_alpha)
		
		add_child(top_sprite)
		top_bars.append(top_sprite)
		
func _process(delta: float) -> void:
	if not spectrum:
		return
		
	var prev_hz = min_freq
	for i in range(bar_count):
		var hz = min_freq * pow(max_freq / min_freq, float(i + 1) / bar_count)
		var magnitude = spectrum.get_magnitude_for_frequency_range(prev_hz, hz).length()
		
		var energy = clamp((min_db + linear_to_db(magnitude)) / min_db, 0.0, 1.0)
		var target_scale_y = (energy * max_height) / pipe_texture.get_height()
		
		var smooth_scale = lerp(bottom_bars[i].scale.y, target_scale_y, 15.0 * delta)
		bottom_bars[i].scale.y = smooth_scale
		top_bars[i].scale.y = smooth_scale
		
		prev_hz = hz
