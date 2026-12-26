extends Node2D

@export var pipe_texture: Texture2D
@export var bar_count: int = 24
@export var min_freq: float = 20.0
@export var max_freq: float = 8000.0
@export var min_db: float = 60.0
@export var max_height: float = 350.0
@export var bar_alpha: float = 0.25

var spectrum: AudioEffectSpectrumAnalyzerInstance
var bars: Array[Sprite2D]

func _ready() -> void:
	var bus_idx = AudioServer.get_bus_index("Music")
	spectrum = AudioServer.get_bus_effect_instance(bus_idx, 0)
	
	var screen_size = get_viewport_rect().size
	var spacing = screen_size.x / float(bar_count)
	
	for i in range(bar_count):
		var sprite = Sprite2D.new()
		sprite.texture = pipe_texture
		sprite.centered = false
		sprite.position = Vector2(i * spacing, screen_size.y)
		sprite.scale.x = (spacing * 0.8) / pipe_texture.get_width()
		sprite.modulate = Color(1,1,1, bar_alpha)
		
		sprite.rotation_degrees = 180
		sprite.position.x += spacing * 0.8
		
		add_child(sprite)
		bars.append(sprite)
		
func _process(delta: float) -> void:
	if not spectrum:
		return
		
	var prev_hz = min_freq
	for i in range(bar_count):
		var hz = min_freq * pow(max_freq / min_freq, float(i + 1) / bar_count)
		var magnitude = spectrum.get_magnitude_for_frequency_range(prev_hz, hz).length()
		
		var energy = clamp((min_db + linear_to_db(magnitude)) / min_db, 0.0, 1.0)
		var target_scale_y = (energy * max_height) / pipe_texture.get_height()
		
		bars[i].scale.y = lerp(bars[i].scale.y, max(0.05, target_scale_y), 15.0 * delta)
		prev_hz = hz
