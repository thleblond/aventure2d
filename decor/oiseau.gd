extends CharacterBody2D
class_name Oiseau

const SPEED = 120.0

var direction : int

var cam : Camera2D :
	set(value):
		cam = value
		global_position = cam.get_screen_center_position()
		global_position.y = randi_range(30,120)
		global_position.x -= 600*direction
	
func _init():
	direction = randi_range(0,1)*2-1
	velocity = Vector2(direction*SPEED,0)*randf_range(0.8,1.2)
	
func _ready():
	if direction > 0 :
		$AnimatedSprite2D.flip_h = true
	$AnimatedSprite2D.play()
	pass

func _physics_process(delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	move_and_slide()
