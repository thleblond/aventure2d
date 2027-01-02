@abstract
class_name Level
extends Node2D

## Si le niveau se détruit quand on passe au suivant
@export var destroy_on_leave : bool = true

@onready var cam : Camera2D = $Camera2D
var ui : Control
var sac : UiSac

var joueur : CharacterBody2D
var refspritesol : Sprite2D :
	get():
		return refspritesol
	set(val) :
		refspritesol = val
		addground(-1)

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
		var tscn = load("res://ui/ui.tscn")
		ui = tscn.instantiate()
		ui.size = Vector2(1142,648)  # TODO récupérer cette valeur
	else : 
		ui = initui
	sac = ui.sac
	
	
	var canvasui : CanvasLayer = get_node("Camera2D/CanvasUI")
	canvasui.add_child(ui)
	ui.show()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if (joueur == null or ui == null) :
		build(joueur,ui)
	
	initjournuit()
	initneige()
	
	joueur.inventaire_keypad.connect(sac.select_sac.bind())
	joueur.taken.connect(objettaken.bind())
	sac.interact.connect(disableperso.bind()) #FIXME ?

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

func inbag_returned(_inbag : InBag):
	# pour l'instant on n'explmoite par le inbag ...
	disableperso(false)
	
## Désactivation du perso tant que l'on est dans l'UI (ex : sac)
##  si start == true, inhibition 
##  si start == false, déblocage, suite du jeu
func disableperso(start: bool):
	joueur.hold = start 

func showinfoplayer(val = null) :
	if val != null :
		joueur.get_node("Label1").text = "%f" % [val]
	else :
		joueur.get_node("Label1").text = "%f" % [joueur.global_position.x ]
		joueur.get_node("Label2").text = "%f" % [cam.position.x]
		joueur.get_node("Label3").text = "%f" % [cam.get_screen_center_position().x ]

func objettaken(objet : Objet):
	add_objet_to_inventory(objet)

## Ajoute directement un objet dans l'inventaire
func add_objet_to_inventory(objet : Objet):
	ui.sac.addtoinventory(objet)

## Un inbag a été créé, il faut l'intégrer dans la level, donc dans l'inventaire (mais invisible)
func inbagcreated(inbag : InBag):
	ui.sac.addtoinventory(inbag.inbagicon,false)

## Ajoute le InBag dans la layer CanvasInBag pour interagir avec le niveau (yc le workspace)
func addinbag(inbag : InBag, gpos : Vector2):
	var canvasinbag : CanvasLayer = get_node_or_null("CanvasInBag")
	if canvasinbag == null :
		canvasinbag = CanvasLayer.new()
		canvasinbag.name = "CanvasInBag"
		canvasinbag.follow_viewport_enabled = true
		self.add_child(canvasinbag)
		canvasinbag.layer = 2
	canvasinbag.add_child(inbag)
	
	# Note : le inbag_returned peut déjà être connecté lors du drag'n drop depuis l'inventory
	if not inbag.on_returned.is_connected(inbag_returned) :
		inbag.on_returned.connect(inbag_returned.bind())
	inbag.global_position = gpos + cam.position

## Démarre un déplacement de la position courante vers l'InventoryList
func backtoinventory(inbag : InBag, gpos : Vector2):
	#print(gpos, " in back")
	#print ("to pos : ",inbag.position)
	inbag.moveback(gpos,ui.get_node_inventory_list())

func inbagtoinventory(inbagicon : InBagIcon) -> InBagIcon:
	return sac.inbagtoinventory(inbagicon)

func objectuse():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	process_saison()
	movecamera()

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
			addground(nbgrounds) # Ici on n'utilise pas le parallax
			nbgrounds += 1
		
	elif reachcenter and persopos.x < center.x - winsize.x/6 :
		cam.position.x = persopos.x - winsize.x/3
	
	var label = cam.get_node_or_null("LabelPosition")
	if label != null :
		label.text = "%d" % cam.position.x

func addground(posn : int):
	var newsprite : Sprite2D = refspritesol.duplicate()
	newsprite.position = refspritesol.position + posn*Vector2(window_width,0)

	if posn == -1 :
		$Sol0.add_child(newsprite)
	else:
		if has_saison() :
			var png : String = saison_next["res"]
			newsprite.texture = load(png)
		else:
			# On garde la texture copiée
			pass

		$Sol0.add_child(newsprite)
		for child in $Sol0.get_children() :
			if child is CollisionShape2D :
				child.shape.size.x = window_width * (posn+1)
				child.position.x = float(window_width) * (posn+1) / 2
	
		if neige != null :
			if saison_next["neige"]:
				neige.position.x = newsprite.position.x + float(window_width)/2
				neige.emitting = true
			else:
				neige.emitting = false


func _on_passage_end_of_level() -> void:
	end_of_level.emit(true) # Success
