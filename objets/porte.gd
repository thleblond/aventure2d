extends Area2D

signal end_of_level()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

## traitement d'une action après un drag'n drop
func action(element : InBag) -> InBag.ActionResult:
	if element.get_meta("name") == "Cle" :
		self.queue_free()
		end_of_level.emit()
		return InBag.ActionResult.CONSUME
	return InBag.ActionResult.NONE
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

var acting : bool = false
var actor : Area2D
func _on_area_entered(area: Area2D) -> void:
	acting = true
	actor = area
	print ("porte area entered")
	#area.area_entered.emit(self) #FIXME/TODO
	pass # Replace with function body.

func _on_area_exited(area: Area2D) -> void:
	acting = false
	actor = null
	print ("porte area exited")
	#area.area_exited.emit(self) #FIXME/TODO
	pass # Replace with function body.
