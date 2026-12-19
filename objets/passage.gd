extends Area2D
class_name Passage

@export var avec_cle : bool = false

signal end_of_level()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

## traitement d'une action après un drag'n drop
func action(element : InBag) -> InBag.ActionResult:
	if avec_cle and element.get_meta("name") == "Cle" and acting :
		self.queue_free()
		end_of_level.emit()
		return InBag.ActionResult.CONSUME
	return InBag.ActionResult.NONE
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("take") and acting :
		end_of_level.emit()

var acting : bool = false
var actor : CharacterBody2D
#func _on_area_entered(area: Area2D) -> void:
#	acting = true
#	actor = area
#	print ("porte area entered by ", area)
#	#area.area_entered.emit(self) #FIXME/TODO
#	pass # Replace with function body.
#
#func _on_area_exited(area: Area2D) -> void:
#	if acting :
#		acting = false
#		actor = null
#		print ("porte area exited")
#		#area.area_exited.emit(self) #FIXME/TODO
#		pass # Replace with function body.

func _on_body_entered(body: Node2D) -> void:
	if body is Perso :
		acting = true
		actor = body as CharacterBody2D
		print ("passage area entered by ", body)

func _on_body_exited(body: Node2D) -> void:
	if acting :
		acting = false
		actor = null
		print ("passage area exited by ", body)
