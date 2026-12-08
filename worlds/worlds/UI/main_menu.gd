extends Control

signal new_game
signal continue_game
signal load_game
signal confirmed

@export var main_menu: Control
@export var panel: Panel
@export var test_bg: TextureRect
@export var ui: Control
@export var fade: ColorRect

@export var main_group: Control
@export var title: Label
@export var menu_buttons: VBoxContainer
@export var continue_button: Button
@export var new_game_button: Button
@export var settings_button: Button
@export var load_button: Button
@export var quit_button: Button

@export var info: VBoxContainer
@export var copyright: Label
@export var version: Label

@export var settings_group: Control
@export var settings: Label

@export var master_vol: HSlider
@export var music_vol: HSlider
@export var sfx_vol: HSlider
@export var fullscreen_button: CheckButton
@export var vsync_button: CheckButton
@export var settings_back: Button

@export var load_group: Control
@export var label: Label
@export var load_back: Button

@export var confirm_group: Control
@export var confirm_text: Label
@export var h_box_container: HBoxContainer
@export var yes: Button
@export var no: Button

@export var music_player: AudioStreamPlayer
@export var ambience_player: AudioStreamPlayer
@export var sfx_player: AudioStreamPlayer

@export var select_sound: AudioStream
@export var back_sound: AudioStream
@export var hover_sound: AudioStream

const SAVE_PATH := "res://settings.cfg"

const FADE_TIME := 0.5

enum MenuPage {
	MAIN,
	SETTINGS,
	LOAD,
	CONFIRM
}

var current_page: MenuPage = MenuPage.MAIN
var transition_locked := false
var confirmation_action: String = ""

var settings_data := {
	"master" : 1.0,
	"music" : 1.0,
	"sfx" : 1.0,
	"fullscreen" : true,
	"vsync" : false
}


func _play_sfx(sound_name: String):
	match sound_name:
		"hover":
			sfx_player.stream = hover_sound
		"select":
			sfx_player.stream = select_sound
		"back":
			sfx_player.stream = back_sound
	if sfx_player.stream:
		sfx_player.play()


func _play_music():
	if music_player.stream:
		music_player.play()


func _set_bus_volume(bus_name: String, value: float):
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	if value <= 0.001:
		AudioServer.set_bus_mute(bus_index,true)
	else:
		AudioServer.set_bus_mute(bus_index,false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))


func _save_settings():
	var config := ConfigFile.new()
	for key in settings_data:
		config.set_value(
			"settings",
			key,
			settings_data[key]
		)
	config.save(SAVE_PATH)


func _load_settings():
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
		
	for key in settings_data:
		settings_data[key] = config.get_value(
			"settings",
			key,
			settings_data[key]
		)


func _apply_settings():
	master_vol.value = settings_data["master"]
	music_vol.value = settings_data["music"]
	sfx_vol.value = settings_data["sfx"]
	fullscreen_button.button_pressed = settings_data["fullscreen"]
	vsync_button.button_pressed = settings_data["vsync"]
	
	_set_bus_volume("Master",settings_data["master"])
	_set_bus_volume("Music",settings_data["music"])
	_set_bus_volume("SFX",settings_data["sfx"])


func _on_fullscreen_toggled(enabled: bool):
	settings_data["fullscreen"] = enabled
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_save_settings()


func _on_vsync_toggled(enabled: bool):
	settings_data["vsync"] = enabled
	if enabled:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_save_settings()


func _on_master_vol_change(value: float):
	settings_data["master"] = value
	_set_bus_volume("Master",value)
	_save_settings()


func _on_music_vol_change(value: float):
	settings_data["music"] = value
	_set_bus_volume("Music",value)
	_save_settings()


func _on_sfx_vol_change(value: float):
	settings_data["sfx"] = value
	_set_bus_volume("SFX",value)
	_save_settings()

func _setup_settings():
	master_vol.min_value = 0
	master_vol.max_value = 1
	master_vol.step = 0.05
	
	music_vol.min_value = 0
	music_vol.max_value = 1
	music_vol.step = 0.05
	
	sfx_vol.min_value = 0
	sfx_vol.max_value = 1
	sfx_vol.step = 0.05

func _setup_groups():
	var groups: Array[Control] = [
		main_group,
		settings_group,
		load_group,
		confirm_group
	]
	for group in groups:
		if group == null:
			continue
		group.hide()
		group.modulate.a = 0.0
		group.mouse_filter = Control.MOUSE_FILTER_PASS


func _show_group(group: Control):
	if transition_locked:
		return
	transition_locked = true
	var groups: Array[Control] = [
		main_group,
		settings_group,
		load_group,
		confirm_group
	]
	for item in groups:
		if item == group or item == null:
			continue
		if item.visible:
			var old_tween := create_tween()
			old_tween.tween_property(item, "modulate:a", 0.0, 0.15)
			old_tween.tween_callback(func():
				item.hide()
				)
	group.show()
	group.modulate.a = 0.0
	group.position.y += 12
	
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(group, "modulate:a", 1.0, FADE_TIME).set_trans(Tween.TRANS_SINE)
	tween.tween_property(group, "position:y", group.position.y - 12, FADE_TIME).set_trans(Tween.TRANS_CUBIC)
	tween.chain().tween_callback(func():
		transition_locked = false
		)


func _hide_groups():
	var groups: Array[Control] = [
		main_group,
		settings_group,
		load_group,
		confirm_group
	]
	for group in groups:
		group.hide()


func _switch_page(group: Control, page: MenuPage):
	current_page = page
	_show_group(group)


func _return_to_main():
	_switch_page(main_group,MenuPage.MAIN)
	continue_button.grab_focus()
	_play_sfx("back")


func _on_continue():
	continue_game.emit()


func _on_new_game():
	confirmation_action = "new_game"
	confirm_text.text = "all progress will be lost"
	_switch_page(confirm_group,MenuPage.CONFIRM)
	no.grab_focus()


func _on_quit():
	confirmation_action = "quit"
	confirm_text.text = "close the game"
	_switch_page(confirm_group,MenuPage.CONFIRM)
	no.grab_focus()


func _on_settings():
	_switch_page(settings_group, MenuPage.SETTINGS)
	settings_back.grab_focus()


func _fade_new_game():
	transition_locked = true
	fade.show()
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.8)
	tween.tween_callback(func():
		new_game.emit()
	)


func _fade_quit():
	transition_locked = true
	_hide_groups()
	fade.show()
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.8)
	tween.tween_callback(func():
		get_tree().quit()
	)


func _confirm_yes():
	match confirmation_action:
		"new_game":
			_fade_new_game()
		"quit":
			_fade_quit()


func _confirm_no():
	confirmation_action = ""
	_return_to_main()


func _on_button_hover(button: Button):
	_play_sfx("hover")


func _on_button_focus(button: Button):
	_play_sfx("hover")


func _on_button_pressed(button: Button):
	_play_sfx("select")


func _on_load_game():
	_switch_page(load_group, MenuPage.LOAD)
	load_back.grab_focus()


func _setup_buttons():
	var buttons: Array[Button] = [
		continue_button,
		new_game_button,
		load_button,
		settings_button,
		quit_button,
		settings_back,
		load_back,
		yes,
		no
	]
	for button in buttons:
		if button == null:
			continue
		button.mouse_entered.connect(_on_button_hover.bind(button))
		button.focus_entered.connect(_on_button_focus.bind(button))
		button.pressed.connect(_on_button_pressed.bind(button))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if current_page == MenuPage.MAIN:
			_on_quit()
		else:
			_return_to_main()
		get_viewport().set_input_as_handled()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_buttons()
	_setup_groups()
	_setup_settings()
	_load_settings()
	_apply_settings()
	
	fade.color = Color.BLACK
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.show()
	var intro := create_tween()
	intro.tween_property(fade, "color:a", 0.0, 0.75).set_trans(Tween.TRANS_SINE)
	intro.tween_callback(func():
		fade.hide()
		)
	
	_play_music()
	_show_group(main_group)
	current_page = MenuPage.MAIN
	#continue_button.grab_focus()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
