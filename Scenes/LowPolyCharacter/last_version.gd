extends CharacterBody3D

@onready var armature: Node3D = $Armature
@onready var animation_tree: AnimationTree = $AnimationTree

@onready var spring_arm_pivot: Node3D = $SpringArmPivot
@onready var spring_arm_3d: SpringArm3D = %SpringArm3D

const SPEED = 5.0
const LERP_VAL = .15


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	if event is InputEventMouseMotion:
		spring_arm_pivot.rotate_y(-event.relative.x * .005)
		spring_arm_3d.rotate_x(-event.relative.y * .005)
		spring_arm_3d.rotation.x = clamp(spring_arm_3d.rotation.x, -PI/4, PI/4)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta


	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	direction = direction.rotated(Vector3.UP,spring_arm_pivot.rotation.y)
	if direction:
		velocity.x = lerp(velocity.x,direction.x * SPEED, LERP_VAL)
		velocity.z = lerp(velocity.z,direction.z * SPEED, LERP_VAL)
		armature.rotation.y = lerp_angle(armature.rotation.y, atan2(-velocity.x, -velocity.z), LERP_VAL)
	else:
		velocity.x = lerp(velocity.x,0.0, LERP_VAL)
		velocity.z = lerp(velocity.z,0.0, LERP_VAL)
	animation_tree.set("parameters/BlendSpace1D/blend_position",velocity.length() / SPEED)
	move_and_slide()
