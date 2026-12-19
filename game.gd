extends Node2D

var levels = [{ "name" : "montagne" }, \
			  {"name" : "grotte" } \
			] 
var _level = 0
var joueur : CharacterBody2D
var uilevel : Container
var nodelevel : Node2D
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	joueur = $Perso
	joueur.hide()
	uilevel = $UILevel
	uilevel.hide()
	
	$UIGame.show()
	$UIGame/Start.grab_focus()
	warp_mouse_to_control($UIGame/Start) # FIXME : ça ne semble pas marcher

func warp_mouse_to_control(ctrl: Control) -> void:
	var target_pos := ctrl.get_global_rect().get_center()
	get_viewport().warp_mouse(target_pos)

func endoflevel(success : bool):
	if success :
		nextlevel()
	pass # TODO

func nextlevel():
	_level += 1
	
	# Récupérer l'UI (avec l'inventaire)
	joueur.get_parent().remove_child(joueur)
	# Récupérer le joueur
	uilevel.get_parent().remove_child(uilevel)
	
	remove_child(nodelevel)
	nodelevel.queue_free()
	
	# lancer le level
	startlevel(_level)
	

func startlevel(level : int):
	var tscn = load("res://level_"+levels[level]["name"]+".tscn")
	nodelevel = tscn.instantiate()
	nodelevel.end_of_level.connect(endoflevel.bind(),) #TODO
	
	# Charger le level
	nodelevel.build(joueur,uilevel)
	
	# Mettre le joueur au début
	joueur.position = Vector2(138,601)
	# Mettre l'UI au premier plan
	uilevel.reset()
	
	add_child(nodelevel)
	
	# lancer la scène
	pass

func _on_start_pressed() -> void:
	$UIGame.hide()
	joueur.get_parent().remove_child(joueur)
	uilevel.get_parent().remove_child(uilevel)
	startlevel(_level)

func find_node(nom : String, innode : Node2D = null):
	if innode == null :
		innode = self
	if innode.name == nom :
		return innode
	else :
		for child in innode.get_children() :
			if not child is Node2D : continue
			var found = find_node(nom, child)
			if found != null :
				return found
		return null

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# traitement des modes triche (Chtrl+Fxx)
	if Input.is_action_just_pressed("cheat"):
		for i in ["baton", "plume", "hache", "fleur", "cle", "champignon"]:
			var tscn = load("res://objets/"+i+".tscn")
			uilevel.addtoinventory(tscn.instantiate())
		uilevel.workplace.show()
		var entree = find_node("EntreeGrotte")
		if entree != null :
			entree.position.x = 300

	if Input.is_action_just_pressed("nextlevel"):
		nextlevel()
