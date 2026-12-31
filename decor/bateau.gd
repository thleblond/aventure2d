extends CharacterBody2D
class_name Bateau

const SPEED = 40.0

var direction : int

var cam : Camera2D :
	set(value):
		$MovingInDecor.cam = value
	
func _init():
	pass
	
func _ready():
	pass

func _physics_process(delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	
	# C'est MovingInDecor qui s'occupe des déplacements
	pass
