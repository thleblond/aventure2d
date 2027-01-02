extends Area2D
class_name Objet

var inbagicontscn = preload("res://inbags/inbagicon.tscn")

@export var autocatch : bool = false
var catchable : bool = false
var body : CharacterBody2D = null

# Actions dans l'inventaire
var dragged : bool = false
var dropable : bool = false
var dropzone : Node2D
var startpos : Vector2
@export var maxusage : int = 1

@export var vmax : float = 0.0
const VMAX_LIGHT = 150.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_collision_layer_value(3,true)
	set_collision_mask_value(1,true)
	set_collision_mask_value(2,true) # interaction avec le joueur
	$Label.hide()
	pass # Replace with function body.

func get_sprite():
	return $Sprite2D

func as_inbagicon() -> InBagIcon:
	var inbagicon : InBagIcon = inbagicontscn.instantiate()
	inbagicon.create(self)
	return inbagicon


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("take") and catchable and body != null:
		body.take(self)
		self.queue_free()

func _on_body_entered(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		catchable = true
		body = abody
		$Label.show()

func _on_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		catchable = false
		body = null
		$Label.hide()

const GROUND_POSITION_Y = 580.0
var velocity : Vector2 = Vector2.ZERO
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if vmax != 0.0 and position.y < GROUND_POSITION_Y :
		if vmax < VMAX_LIGHT :
			velocity.x = randf_range(-50.0,50.0)
		velocity.y += get_gravity() * delta
		if velocity.y > vmax :
			velocity.y = vmax
		position.y = min(position.y + velocity.y * delta, GROUND_POSITION_Y) 
		position.x = position.x + velocity.x * delta
		#print (velocity.y, " --> ", position.y)
	else:
		position.y = GROUND_POSITION_Y
