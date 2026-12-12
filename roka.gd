extends CharacterBody2D

@export var speed: float = 150.0
@export var target_height: float = 128.0
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var last_direction: String = "depan"

## Dimatikan sementara saat popup kuis terbuka.
var bisa_bergerak: bool = true

func _ready() -> void:
	add_to_group("roka")

func _physics_process(_delta: float) -> void:
	var input_dir: Vector2 = Vector2.ZERO
	if bisa_bergerak:
		input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	velocity = input_dir * speed
	move_and_slide()
	
	if input_dir != Vector2.ZERO:
		if abs(input_dir.x) > abs(input_dir.y):
			if input_dir.x > 0:
				last_direction = "kanan"
			else:
				last_direction = "kiri"
		else:
			if input_dir.y > 0:
				last_direction = "depan"
			else:
				last_direction = "belakang"
		
		anim.play("walk_" + last_direction)
	else:
		anim.play("idle_" + last_direction)
	
	_normalize_sprite_size()

func _normalize_sprite_size() -> void:
	if anim.sprite_frames == null:
		return
	var current_tex: Texture2D = anim.sprite_frames.get_frame_texture(anim.animation, anim.frame)
	if current_tex != null and current_tex.get_height() > 0:
		var scale_factor: float = target_height / float(current_tex.get_height())
		anim.scale = Vector2(scale_factor, scale_factor)
