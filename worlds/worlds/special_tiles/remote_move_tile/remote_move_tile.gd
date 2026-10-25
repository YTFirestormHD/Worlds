class_name RemoteMoveTile
extends InteractiveTile

var in_range: bool = false


func interact(player: CharacterBody2D) -> void:
	in_range = true


func leave(player: CharacterBody2D) -> void:
	in_range = false


func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("tile_interact") and in_range:
		print("you interacted successfully")
		for i in self.get_children():
			remove_child(i)


func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
