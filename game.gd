extends Node2D

var levels = ["montagne" , "grotte" ]
var level = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func nextlevel():
	# Récupérer le joueur
	pass
	# Et le mettre dans la scène, au début
	pass
	# Récupérer l'UI (avec l'inventaire)
	pass
	# Et le mettre dans la scène, au début
	pass
	# lancer la scène
	pass

func _on_start_pressed() -> void:
	$UI.hide()
	var tscn = load("res://level_"+levels[level]+".tscn")
	var nodelevel = tscn.instantiate()
	
	# Créer le joueur
	
	add_child(nodelevel)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
