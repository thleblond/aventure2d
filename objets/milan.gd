extends CharacterBody2D
class_name Milan

const SPEED = 80.0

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
	$ExplodeSprite2D.hide()

var acting : bool = false
var actor : Area2D
func _on_area_entered(area: Area2D) -> void:
	acting = true
	actor = area
	#print ("milan area entered")
	#area.area_entered.emit(self) #FIXME/TODO
	pass # Replace with function body.

func _on_area_exited(area: Area2D) -> void:
	acting = false
	actor = null
	#print ("milan area exited")
	#area.area_exited.emit(self) #FIXME/TODO
	pass # Replace with function body.

## traitement d'une action après un drag'n drop
func action(element : InBag) -> InBag.ActionResult:
	if element.get_meta("name") == "Baton" and not exploding and not vanishing :
		interaction()
		return InBag.ActionResult.CONSUME
	return InBag.ActionResult.NONE

var exploding : bool = false
var vanishing : bool = false

func interaction():
	velocity /= 10 #Vector2.ZERO
	exploding = true
	$ExplodeSprite2D.show()
	$ExplodeSprite2D.play("explode")

const NB_PLUMES = 3
func _on_explode_finished() -> void:
	if exploding :
		$ExplodeSprite2D.play("vanish")
		$AnimatedSprite2D.hide()
		exploding = false
		vanishing = true
	elif vanishing :
		# Faire apparaitre les plumes
		var tscn : Resource
		var node : Node2D
		tscn = load("res://objets/plume.tscn")
		for i in range(0,NB_PLUMES):
			node = tscn.instantiate()
			node.name = "Plume"
			get_parent().add_child(node)
			node.global_position = self.global_position + Vector2(randi_range(-30,30), randi_range(40,50))
		self.queue_free()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	move_and_slide()
