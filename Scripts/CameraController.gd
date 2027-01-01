extends Node

@export var player_body: CharacterBody3D

@export var fps_cam: Camera3D
@export var orbit_cam: Camera3D

var sel_cam: Camera3D

@export_enum("FPS", "Orbit") var camera_type = "FPS"

# Mouse look sensitivity (radians per pixel of mouse movement).
@export var mouse_sensitivity: float = 0.0025
# Lower vertical look limit in degrees (looking down).
@export var min_pitch_deg: float = -80.0
# Upper vertical look limit in degrees (looking up).
@export var max_pitch_deg: float = 80.0

# Tracks vertical look angle (pitch) in radians.
var _pitch: float = 0.0

func _ready() -> void:
	# Capture the cursor so mouse motion drives camera rotation.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	#Assigns FPS cam as default
	sel_cam = fps_cam

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		match camera_type:
			"FPS":
				FPS(event)

			"Orbit":
				pass
	# Release the cursor when Escape / ui_cancel is pressed.
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
func FPS(event: InputEvent) -> void:
	#Rotate player body horiz
	player_body.rotate_y(-event.relative.x * mouse_sensitivity)
	
	#Rotate cam vert
	sel_cam.rotate_x(-event.relative.y * mouse_sensitivity)

	# Update and clamp vertical pitch to prevent flipping.
	_pitch = clamp(
		_pitch - event.relative.x * mouse_sensitivity,
		deg_to_rad(min_pitch_deg),
		deg_to_rad(max_pitch_deg)
	)
	sel_cam.rotation.x = _pitch
	
