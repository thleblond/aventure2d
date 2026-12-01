extends Area2D
class_name Objet

@export var autocatch : bool = false
var catchable : bool = false
var body : CharacterBody2D = null

# Actions dans l'inventaire
var dragged : bool = false
var dropable : bool = false
var dropzone : Node2D
var startpos : Vector2
@export var maxusage : int = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.hide()
	pass # Replace with function body.

func get_sprite():
	return $Sprite2D

func toinventory() -> TextureRect:
	var inbag = InBag.new()
	inbag.create(self)
	return inbag


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("take") and catchable and body != null:
		body.take(self)
		self.queue_free()
	pass
	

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
