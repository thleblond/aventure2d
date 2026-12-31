extends Node2D

var levels = [{ "name" : "montagne" }, \
			  {"name" : "grotte" }, \
			  {"name" : "plage" } \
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
	if nodelevel.destroy_on_leave : 
		nodelevel.queue_free()
	
	# lancer le level
	startlevel(_level)
	

func startlevel(level : int):
	var tscn = load("res://levels/level_"+levels[level]["name"]+".tscn")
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

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# traitement des modes triche (Chtrl+Fxx)
	if nodelevel != null and \
	   Input.is_action_just_pressed("cheat") and nodelevel.has_method("cheat"):
		nodelevel.cheat()
	
	if nodelevel == null and Input.is_action_just_pressed("start"):
		_on_start_pressed()
		
	if Input.is_action_just_pressed("nextlevel"):
		if nodelevel == null : # Si on a fait Ctrl+F11 avant le début, on démarre
			_on_start_pressed()
		else:
			nextlevel()
