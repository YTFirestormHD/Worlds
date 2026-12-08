class_name BounceTile
extends InteractiveTile



@export var bounce_force: float = 500.0

@export var frames_past : SpriteFrames
@export var frames_present : SpriteFrames
@export var frames_future : SpriteFrames

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@onready var collision_shape: CollisionShape2D = $StaticBody2D/CollisionShape2D


func interact(player: CharacterBody2D) -> void:
	$AnimatedSprite2D.play("bounce")
	player.velocity.y = (-bounce_force) #change player velocity to move upward


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	
	var handler = get_tree().get_first_node_in_group("dimension_handler")
	if handler:
		handler.dimension_changed.connect(_on_dimension_changed)
		#set current texture
		_on_dimension_changed(handler.current_tml)


func _on_dimension_changed(dimension_name:String) -> void:
	
	#save current animation state
	var current_anim := sprite.animation
	var current_frame := sprite.frame
	var frame_progress := sprite.frame_progress
	var was_playing := sprite.is_playing()
	
	#change sprite_frames (=texture)
	match dimension_name:
		"tml_past":
			if frames_past:
				sprite.sprite_frames = frames_past
		"tml_present":
			if frames_present:
				sprite.sprite_frames = frames_present
		"tml_future":
			if frames_future:
				sprite.sprite_frames = frames_future
	
	#load animation state
	sprite.animation = current_anim
	sprite.set_frame_and_progress(current_frame, frame_progress)
	if was_playing:
		sprite.play()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_animated_sprite_2d_animation_finished() -> void:
	#return to default texture after playing animation
	$AnimatedSprite2D.frame = 0

func _on_animated_sprite_2d_frame_changed() -> void:
	
	#while playing the animation, the collision shape needs to take different sizes
	#according to the current frame
	match $AnimatedSprite2D.frame:
		0:
			collision_shape.shape.size.y = 16
			collision_shape.position.y = 0
		1:
			collision_shape.shape.size.y = 22
			collision_shape.position.y = -3
		2:
			collision_shape.shape.size.y = 24
			collision_shape.position.y = -4
		3:
			collision_shape.shape.size.y = 22
			collision_shape.position.y = -3
		4:
			collision_shape.shape.size.y = 20
			collision_shape.position.y = -2
