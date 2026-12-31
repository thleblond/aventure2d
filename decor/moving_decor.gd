extends Node
class_name MovingInDecor

## objet de décor concerné par le mouvement
@export var body : CharacterBody2D
## Vitesse moyenne de l'objet 
@export var speed = 40.0
## Variabilité (en %age) de la vitesse
@export_range(0.0,0.9,0.05,"suffix :%") var pct_delta : float = 0.1
## Position haute de l'objet
@export var min_y_pos : float = 30.0
## Position basse de l'objet
@export var max_y_pos : float = 120.0

## Ecart max par rapport au centre de la caméra avant destruction
const OUT = 700 # TODO fonction de la fenêtre

var direction : int

var cam : Camera2D :
	set(value):
		cam = value
		body.global_position = cam.get_screen_center_position()
		body.global_position.y = randi_range(min_y_pos,max_y_pos)
		body.global_position.x -= 600*direction
	
func _init():
	direction = randi_range(0,1)*2-1
	
func _ready():
	body.motion_mode = 1
	body.velocity = Vector2(direction*speed,0)*randf_range(0.8,1.2)
	var sprite = body.get_node_or_null("Sprite2D")
	var animatedsprite = body.get_node_or_null("AnimatedSprite2D")
	if direction > 0 :
		if sprite != null : sprite.flip_h = true
		if animatedsprite != null: animatedsprite.flip_h = true
	if animatedsprite != null: animatedsprite.play()

func _physics_process(delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	body.move_and_slide()

func _process(_delta : float) -> void:
	# Gère la disparition quand on sort du cadre de la caméra
	if cam == null or \
	   body.global_position.x > cam.get_screen_center_position().x + OUT*1.1 or \
	   body.global_position.x < cam.get_screen_center_position().x - OUT*1.1 :
			body.queue_free()
