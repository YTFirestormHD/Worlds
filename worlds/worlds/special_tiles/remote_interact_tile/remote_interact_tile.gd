class_name RemoteInteractTile
extends InteractiveTile

signal activated

@export var frames_past: SpriteFrames
@export var frames_present: SpriteFrames
@export var frames_future: SpriteFrames

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var in_range: bool = false


func _ready() -> void:

	var handler = get_tree().get_first_node_in_group("dimension_handler")
	if handler:
		handler.dimension_changed.connect(_on_dimension_changed)
		_on_dimension_changed(handler.current_tml)

func _on_dimension_changed(dimension_name: String) -> void:
	var current_anim := sprite.animation
	var current_frame := sprite.frame
	var frame_progress := sprite.frame_progress
	var was_playing := sprite.is_playing()
	
	match dimension_name:
		"tml_past":
			if frames_past: sprite.sprite_frames = frames_past
		"tml_present":
			if frames_present: sprite.sprite_frames = frames_present
		"tml_future":
			if frames_future: sprite.sprite_frames = frames_future
	
	sprite.animation = current_anim
	sprite.set_frame_and_progress(current_frame, frame_progress)
	if was_playing:
		sprite.play()

func interact(player: CharacterBody2D) -> void:
	in_range = true


func leave(player: CharacterBody2D) -> void:
	in_range = false


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("tile_interact") and in_range:
		sprite.play("activate")
		activated.emit()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
