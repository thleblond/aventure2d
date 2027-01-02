extends Node2D
class_name WorkPlace

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Wizz.hide()
	pass # Replace with function body.

var building : bool = false
var outilbuilt : String
signal new_inbag(inbag : InBag)
signal back_to_inventory(inbag : InBag)

var text64x64 := load("res://resources/void64x64.tres")

func addinbag(element : InBag):
	var textrect = TextureRect.new()
	textrect.set_meta("name",element.get_meta("name"))
	textrect.texture = text64x64
	textrect.add_child(element)
	element.position = Vector2.ZERO
	%HBoxContainer.add_child(textrect)
	return textrect
	
## Traitement de l'action d'un InBag externe avec le Workplace
func action(element : InBag) -> InBag.ActionResult:
	if building :
		# On est déjà en train d'agir, on ignore
		return InBag.ActionResult.NONE
	
	element.get_parent().remove_child(element) # cela déclenche aussi le retrait dans la liste des dropzones
	addinbag(element)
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
			for textrect in %HBoxContainer.get_children():
				if textrect.get_meta("name") == elt :
					found = true
					break
			if found == false :
				foundall = false
				break
		if foundall == true :
			return outil
	return ""

func transform(outil : String):
	# On recherche parmi les éléments à construire
	for elt in constructions[outil]["elts"] :
		for textrect in %HBoxContainer.get_children():
			if textrect.get_meta("name") == elt :
				# On supprime le textrect et le inbag contenu, car on va le consommer
				# TODO : il faudrait tenir compte de maxusage...
				%HBoxContainer.remove_child(textrect)
				textrect.queue_free()
				break
	# puis on ajoute l'élément créé dans le workplace
	addinbag(buildinbag(outil))

# TODO à refactorer car pas élégant de manipuler ici un Objet temporaire et un InBagIcon
## Fabrique un objet InBag et son InBagIcon à partir du nom
func buildinbag(outil) -> InBag:
	# et il faut créer le InBag, en passant par un "Objet" et un "InbagIcon"...
	var objet : Objet = load(constructions[outil]["res"]).instantiate()
	var inbagicon : InBagIcon = load("res://inbags/inbagicon.tscn").instantiate()
	inbagicon.create(objet)
	objet.queue_free()
	inbagicon.hide()
	
	var inbag : InBag = InBagFactory.get_inbag(objet.name)
	inbag.createfrom(inbagicon)
	# Avertit qu'un InBag vient d'être créé (a priori pour préparer l'ajout dans l'inventaire)
	new_inbag.emit(inbag)
	return inbag

## Vide ce qui reste encore dans le HBox des éléments déjà posés
func reset():
	for elt in %HBoxContainer.get_children():
		var inbag : InBag = elt.get_child(0)
		var gpos = inbag.global_position
		#print(gpos, " in reset")
		%HBoxContainer.remove_child(elt)
		elt.remove_child(inbag)
		elt.queue_free()
		# renvoie le inbag dans le Canvas spécial des inbag en mouvement
		Utils.find_level(self).addinbag(inbag, gpos)
		back_to_inventory.emit(inbag,gpos)

func _on_close_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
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
