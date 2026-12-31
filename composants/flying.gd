extends Node
class_name FlyingComp

@export var body : CharacterBody2D
@export var sprite : Sprite2D
@export var animated_sprite : AnimatedSprite2D
@export var speed : float = 80.0
@export var altitude_moyenne : float = 75.0
@export var altitude_ecart : float = 45.0
# pourcentage d'écart de la vitesse initiale par rapport à la moyenne
@export_range(0.0, 1.0, 0.05) var speed_factor : float = 0.2
# pourcentage d'écart de variation de la vitesse actuelle à chaque cycle
@export_range(0.0, 1.0, 0.05) var noise : float = 0.0

enum OnCollideBehaviour {STOP, DESTROY, CHANGE}
## Comportement lors d'une collision
@export var on_collide : OnCollideBehaviour = OnCollideBehaviour.CHANGE

const OUT = 600 # TODO fonction de la fenêtre

var cam : Camera2D :
	set(value):
		cam = value
		body.global_position = cam.get_screen_center_position()
		body.global_position.y = randi_range(altitude_moyenne-altitude_ecart,altitude_moyenne+altitude_ecart)
		body.global_position.x -= OUT*direction 

var direction : int
var _velocity : Vector2

func _init():
	direction = randi_range(0,1)*2-1
	_velocity = Vector2(direction*speed,0)*(1-randf_range(0,speed_factor))

func slowdown(factor : float):
	_velocity /= factor

func speedup(factor : float):
	_velocity *= factor

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cam = body.get_viewport().get_camera_2d()
	#assert(cam != null,"Cam non initialisée")

func _process(_delta : float) -> void:
	if cam == null or \
	   body.global_position.x > cam.get_screen_center_position().x + OUT*1.1 or \
	   body.global_position.x < cam.get_screen_center_position().x - OUT*1.1 :
			body.queue_free()

func _physics_process(delta: float) -> void:
	if body: # Only move, if a character body is assigned
		if noise != 0.0 :
			# Modifie la vitesse et un peu la direction
			_velocity *= (1 + delta*randf_range(-noise,noise))
			_velocity = _velocity.rotated(delta*PI/4*randf_range(-noise,noise)) 
			
		body.velocity = _velocity # set the velocity of the character body
		if body.move_and_slide() : # move and slide the character body
			# il y a eu collision
			match on_collide :
				OnCollideBehaviour.STOP :
					_velocity = Vector2.ZERO
				OnCollideBehaviour.DESTROY :
					body.queue_free()
				OnCollideBehaviour.CHANGE :
					var kine : KinematicCollision2D = body.get_last_slide_collision()
					if sign(kine.get_normal().x) != direction :
						direction *= -1
						if sprite : sprite.flip_h = not sprite.flip_h
						elif animated_sprite : animated_sprite.flip_h = not animated_sprite.flip_h
						_velocity *= -1 # changement de direction complète
		
		if body.is_on_ceiling(): # if character body hits a wall, change direction
			pass # TODO
