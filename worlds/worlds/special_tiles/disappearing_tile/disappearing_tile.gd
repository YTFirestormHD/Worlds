class_name DisappearingTile
extends StaticBody2D

@export var disappear_duration: float = 3.0 #how long the tile is supposed to disappear for

@onready var sprite: Node2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

@export var texture_past: Texture2D
@export var texture_present: Texture2D
@export var texture_future: Texture2D

func _ready() -> void:

	var handler = get_tree().get_first_node_in_group("dimension_handler")
	if handler:
		handler.dimension_changed.connect(_on_dimension_changed)
		_on_dimension_changed(handler.current_tml)


func _on_dimension_changed(dimension_name: String) -> void:
	match dimension_name:
		"tml_past":
			if texture_past: sprite.texture = texture_past
		"tml_present":
			if texture_present: sprite.texture = texture_present
		"tml_future":
			if texture_future: sprite.texture = texture_future

# this is (so far only) called by a remote_interact_tile
func trigger() -> void:
	
	if not sprite.visible: #only run function if the block is not already gone
		return
	
	#"disable" block (make invisible and disable collisions)
	sprite.visible = false
	collision.set_deferred("disabled", true)
	
	#wait
	await get_tree().create_timer(disappear_duration).timeout
	
	#enable block
	sprite.visible = true
	collision.set_deferred("disabled", false)
