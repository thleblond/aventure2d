extends Area2D

var incontact : bool = false
@export var interact = true
var body : CharacterBody2D = null
var disappearing : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$AnimatedSprite2D.animation = "fondre"
	$AnimatedSprite2D.frame = 0
	pass # Replace with function body.

## traitement d'une action après un drag'n drop
func action(element : InBag) -> InBag.ActionResult:
	if element.get_meta("name") == "Hache" and incontact and not disappearing :
		interaction()
		return InBag.ActionResult.CONSUME
	return InBag.ActionResult.NONE

func interaction():
	disappearing = true
	$AnimatedSprite2D.play("fondre")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_body_entered(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		incontact = true
		body = abody
		$Label.show()

func _on_body_exited(abody: Node2D) -> void:
	if abody.is_in_group("perso"):
		incontact = false
		body = null
		$Label.hide()

var acting : bool = false
var actor : Area2D
func _on_area_entered(area: Area2D) -> void:
	if incontact:
		acting = true
		actor = area
		print ("bonhommme area entered")
		#area.area_entered.emit(self) #FIXME/TODO
		pass # Replace with function body.

func _on_area_exited(area: Area2D) -> void:
	acting = false
	actor = null
	print ("bonhommme area exited")
	#area.area_exited.emit(self) #FIXME/TODO
	pass # Replace with function body.


func _on_animation_finished() -> void:

	# Faire apparaitre la carotte et le baton
	var tscn : Resource
	var node : Node2D
	
	# 2 batons
	tscn = load("res://objets/baton.tscn")
	node = tscn.instantiate()
	node.position = self.position + Vector2(-32, -40)
	get_parent().add_child(node)
	node = tscn.instantiate()
	node.position = self.position + Vector2(-32, -40)
	get_parent().add_child(node)
	
	# 1 carotte
	tscn = load("res://objets/carotte.tscn")
	node = tscn.instantiate()
	node.position = self.position + Vector2(40, -40)
	get_parent().add_child(node)
	
	# Et on disparait !
	self.queue_free()
