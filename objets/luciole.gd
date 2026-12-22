extends CharacterBody2D
class_name Luciole

func _ready():
	if $FlyingComp.direction > 0 :
		$Sprite2D.flip_h = true
	set_meta("name","Luciole")

var acting : bool = false
var actor : Area2D
var captured : bool = false

func _on_area_entered(area: Area2D) -> void:
	acting = true
	actor = area
	#print ("luciole area entered")

func _on_area_exited(area: Area2D) -> void:
	acting = false
	actor = null
	#print ("luciole area exited")

## traitement d'une action après un drag'n drop
func action(element : InBag) -> InBag.ActionResult:
	if element.get_meta("name") == "Lanterne" and not captured :
		set_collision_mask_value(4,true) # se cogne contre la paroi de la lanterne
		set_collision_mask_value(2,false) # ne se cogne plus contre le perso
		set_collision_layer_value(3,false) # ne se cogne plus contre le perso
		self.get_parent().remove_child(self)
		element.capture(self)
		#$FlyingComp.slowdown(5.0)
		$FlyingComp.noise = 0.5 #TODO : check
		$PointLight2D.energy *= 0.8
		$PointLight2D.texture_scale = 4.0
		return InBag.ActionResult.NONE
	return InBag.ActionResult.NONE


func newcapture(elt : Luciole) :
		$PointLight2D.texture_scale = 2.0
		$PointLight2D.texture.width += 50
		$PointLight2D.texture.height += 50

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if captured :
		pass
	else:
		$PointLight2D.energy = randf_range(0.5,1.0)  #TODO : améliorer
		pass
