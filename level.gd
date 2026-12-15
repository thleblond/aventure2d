@abstract
class_name Level
extends Node2D

@onready var cam : Camera2D = $Camera2D
var ui : Control
var joueur : CharacterBody2D
var refspritesol : Sprite2D

var reachcenter : bool = false

var saisons : Dictionary
var saisonskeys : Array
var saison_now : Dictionary
var saison_next : Dictionary

var window_width : int = 1142  # TODO : retrouver la valeur autrement

## Nombre de tableaux déjà remplis (par l'herbe)
var nbgrounds = 1

signal end_of_level(success : bool)

func _init():
	pass

func build(initjoueur, initui):
	if initjoueur == null :
		var tscn = load("res://perso.tscn")
		joueur = tscn.instantiate()
		joueur.position = $StartPosMarker.position
	else :
		joueur = initjoueur
	add_child(joueur)
	joueur.show()
		
	if initui == null :
		var tscn = load("res://ui.tscn")
		ui = tscn.instantiate()
		ui.size = Vector2(1142,648)  # TODO récupérer cette valeur
	else : 
		ui = initui
	$Camera2D.add_child(ui)
	ui.show()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (joueur == null or ui == null) :
		build(joueur,ui)
	
	initjournuit()
	initneige()
	
	joueur.taken.connect(objecttaken.bind())
	joueur.inventaire_keypad.connect(ui.goto_inventaire.bind())
	ui.in_inventaire.connect(disableperso.bind())
	if get_node_or_null("Place"):
		var place = get_node_or_null("Place")
		place.ui = ui

var journuit : CanvasModulate
func initjournuit():
	journuit = get_node_or_null("CanvasJourNuit")
	if journuit != null :
		journuit.color = Color.WHITE
		journuit.show()

var neige : CPUParticles2D
func initneige():
	neige = get_node_or_null("Neige")
	if neige != null :
		neige.emitting = false

func disableperso(x: bool):
	joueur.hold = true

func showinfoplayer(val = null) :
	if val != null :
		joueur.get_node("Label1").text = "%f" % [val]
	else :
		joueur.get_node("Label1").text = "%f" % [joueur.global_position.x ]
		joueur.get_node("Label2").text = "%f" % [cam.position.x]
		joueur.get_node("Label3").text = "%f" % [cam.get_screen_center_position().x ]

func objecttaken(element : Area2D):
	ui.addtoinventory(element)
	
func objectuse():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	process_saison()
	movecamera()
	changelight()

@abstract func has_saison()
@abstract func process_saison()

func movecamera():
	var center = cam.get_screen_center_position()
	var persopos = joueur.global_position
	var winsize = get_viewport().get_visible_rect().size
	if not reachcenter and persopos.x >= center.x - winsize.x/6 :
		# on a dépassé le 1er tiers de l'écran, on y restera
		reachcenter = true
	
	if persopos.x > center.x + winsize.x/6 :
		# on a atteint les 2 tiers, il faut commencer à scroller
		#cam.position.x = (persopos.x - (center.x + winsize.x/6))*2 - 1
		cam.position.x = persopos.x - winsize.x*2/3
		#showinfoplayer()
		if (cam.position.x - 1) / window_width >= nbgrounds - 1 :
			addground() # Ici on n'utilise pas le parallax
		
	elif reachcenter and persopos.x < center.x - winsize.x/6 :
		cam.position.x = persopos.x - winsize.x/3
		pass


const STARTNIGHT = 3000.0
const STOPNIGHT = 5000.0
const MIDNIGHT = (STOPNIGHT+STARTNIGHT)/2
const HALFNIGHT = (STOPNIGHT-STARTNIGHT)/2

# FIXME : doit dépendre du composant
const NIGHTCOLOR = Color(0.0,0.06,0.114)
const DAYCOLOR = Color(1.0,1.0,0.8)

func changelight():
	var persopos = joueur.global_position
	if persopos.x > STARTNIGHT and persopos.x < STOPNIGHT :
		var factor : float = (HALFNIGHT-abs(persopos.x-MIDNIGHT))/HALFNIGHT
		var fr : float =  1.0 - factor*(1.0-NIGHTCOLOR.r)
		var fg : float =  1.0 - factor*(1.0-NIGHTCOLOR.g)
		var fb : float =  1.0 - factor*(1.0-NIGHTCOLOR.b)
		if journuit != null :
			journuit.color = Color(fr,fg,0.8*fb,1.0)
		showinfoplayer(fr)
	pass

func addground():
	var newsprite : Sprite2D = refspritesol.duplicate()
	newsprite.position = refspritesol.position + nbgrounds*Vector2(window_width,0)

	if has_saison() :
		var png : String = saison_next["res"]
		newsprite.texture = load(png)
	else:
		# On garde la texture copiée
		pass
	
	nbgrounds += 1
	$Sol0.add_child(newsprite)
	$Sol0/CollisionShape.shape.size.x = window_width * nbgrounds
	$Sol0/CollisionShape.position.x = window_width * nbgrounds / 2
	
	if neige != null :
		if saison_next["neige"]:
			neige.position.x = int(newsprite.position.x + window_width/2)
			neige.emitting = true
		else:
			neige.emitting = false

func _on_timer_oiseau_timeout() -> void:
	# Toutes les X secondes, on ajoute un oiseau  aléatoirement
	if randf() < 0.9 :
		var tscn : Resource = load("res://decor/oiseau.tscn")
		var oiseau = tscn.instantiate()
		oiseau.cam = get_viewport().get_camera_2d()
		self.add_child(oiseau)
		
	for oiseau in get_children() :
		if oiseau is Oiseau :
			if oiseau.global_position.x > cam.get_screen_center_position().x + 1000 or \
			   oiseau.global_position.x < cam.get_screen_center_position().x - 1000 :
				oiseau.queue_free()

func _on_timer_milan_timeout() -> void:
	# Toutes les X secondes, on ajoute un oiseau  aléatoirement
	if randf() < 0.5 :
		var tscn : Resource = load("res://objets/milan.tscn")
		var milan = tscn.instantiate()
		milan.cam = get_viewport().get_camera_2d()
		self.add_child(milan)
		
	for milan in get_children() :
		if milan is Milan :
			if milan.global_position.x > cam.get_screen_center_position().x + 1000 or \
			   milan.global_position.x < cam.get_screen_center_position().x - 1000 :
				milan.queue_free()


func _on_porte_end_of_level() -> void:
	end_of_level.emit(true) # Success
