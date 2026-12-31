extends Area2D

var incontact : bool = false
@export var interact = true
var body : CharacterBody2D = null
var disappearing : bool = false
@export var workplace : WorkPlace

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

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

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("take") and incontact and body != null:
		workplace.show()
