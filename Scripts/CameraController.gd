extends Node3D

# Optional player body to rotate horizontally (yaw) instead of rotating this node on Y.
@export var player_body: Node3D

@export_enum("FPS", "Orbit") var camera_type: int = 0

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
	# Auto-assign the parent if it is a CharacterBody3D and none was exported.
	if player_body == null and get_parent() is CharacterBody3D:
		player_body = get_parent() as CharacterBody3D

func _unhandled_input(event: InputEvent) -> void:
	
	match camera_type:
		"FPS":
			FPS(event)

		"Orbit":
			pass
			
func FPS(event: InputEvent) -> void:
	# Rotate on mouse movement while the cursor is captured.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# Apply horizontal yaw to the player body if present, otherwise to this node.
		if player_body:
			player_body.rotate_y(-event.relative.x * mouse_sensitivity)
		else:
			rotate_y(-event.relative.x * mouse_sensitivity)

		# Update and clamp vertical pitch to prevent flipping.
		_pitch = clamp(
			_pitch - event.relative.y * mouse_sensitivity,
			deg_to_rad(min_pitch_deg),
			deg_to_rad(max_pitch_deg)
		)
		rotation.x = _pitch
	# Release the cursor when Escape / ui_cancel is pressed.
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
func get_yaw_basis() -> Basis:
	# Explicitly typed as Node3D to avoid Variant inference warnings with :=.
	var source: Node3D = player_body if player_body else self
	# Build a horizontal basis from the source's world Y rotation for movement alignment.
	return Basis(Vector3.UP, source.global_rotation.y)
