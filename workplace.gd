extends PanelContainer

signal back_to_inventory(elt : InBag)
signal new_in_inventory(elt : Objet)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Wizz.hide()
	pass # Replace with function body.

var building : bool = false
var outilbuilt : String

func action(element : InBag) -> InBag.ActionResult:
	if building :
		# On est déjà en train d'agir, on ignore
		return InBag.ActionResult.NONE
	
	element.get_parent().remove_child(element) # cela déclenche aussi le retrait dans la liste des dropzones
	$HBoxContainer.add_child(element)
	element.position = Vector2.ZERO
	element.dragging = false
	outilbuilt = checktransform()
	if outilbuilt != "" :
		building = true
		$Wizz.show()
		%AnimatedSprite2D.play("wizz")
		# et on attend la fin de l'animation wizz pour tranformer réellement
	return InBag.ActionResult.INUSE

var constructions = {
	"Soupe" : {"res" : "res://objets/soupe.tscn", "elts" : ["Champignon", "Fleur"] },
	"Arme" : {"res" : "res://objets/plume.tscn", "elts" : ["Hache"] }
}

func checktransform() -> String:
	for outil in constructions.keys() :
		var foundall : bool = true
		for elt in constructions[outil]["elts"] :
			var found : bool = false
			for inbag in $HBoxContainer.get_children():
				if inbag.get_meta("name") == elt :
					found = true
					break
			if found == false :
				foundall = false
				break
		if foundall == true :
			return outil
	return ""

func transform(outil : String):
	for elt in constructions[outil] :
		for inbag in $HBoxContainer.get_children():
			if inbag.get_meta("name") == elt :
				# On supprime l'elt, car on va l'utiliser
				$HBoxContainer.remove_child(inbag)
				inbag.queue_free()
				break
	
	# et il faut créer le InBag, en pasant par un "Objet"...
	var objettscn = load(constructions[outil]["res"])
	var objet = objettscn.instantiate()
	
	var inbagtscn = load("res://inbag.tscn")
	var inbag : InBag = inbagtscn.instantiate()
	inbag.createfrom(objet)
	
	$HBoxContainer.add_child(inbag)
	
## Vide ce qui reste encore dans le HBox des éléments déjà posés
func reset():
	for inbag in $HBoxContainer.get_children():
		var gpos = inbag.global_position
		#print(gpos, " in reset")
		$HBoxContainer.remove_child(inbag)
		# renvoie le inbag dans l'ui
		back_to_inventory.emit(inbag,gpos)

func _on_close_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton :
		var eventbutton : InputEventMouseButton = event as InputEventMouseButton
		if eventbutton.pressed :
			self.hide()
			# et nettoyer ce qui a été posé
			reset()

func _on_area_entered(_area: Area2D) -> void:
	#print(_area)
	pass # Replace with function body.

func _on_area_exited(_area: Area2D) -> void:
	pass # Replace with function body.

func _on_animated_finished() -> void:
	if building :
		# fin du wizz
		transform(outilbuilt)
		building = false
		%AnimatedSprite2D.play("unwizz")
		# et on attend la fin du unwizz
	else:
		# fin du unwizz
		# on renvoie ce qui reste dans le bag
		reset()
		$Wizz.hide()
		hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
