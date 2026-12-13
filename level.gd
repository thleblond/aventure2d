extends Node2D

@onready var cam : Camera2D = $Camera2D
@onready var ui : Control = $Camera2D/UI

var reachcenter : bool = false

var saisons : Dictionary
var saisonskeys : Array
var saison_now : Dictionary
var saison_next : Dictionary
var window_width : int = 1142
## Nombre de tableaux déjà remplis (par l'herbe)
var nbgrounds = 1

signal end_of_level(success : bool)

func _init():
	get_property_list()
	#TODO get window_width from property display/window/size/viewport_height
	saisons[0] = {"res" : "res://resources/sprites/decor0000.png", "neige" : false }
	saisons[1] = {"res" : "res://resources/sprites/decor0005.png", "neige" : true }
	saisons[5] = {"res" : "res://resources/sprites/decor0000.png", "neige" : false }
	# tableau des clés de saison, pour éviter le calcul à chaque _process
	saisonskeys =saisons.keys()
	saisonskeys.sort()
	saisonskeys.reverse()
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$CanvasJourNuit.color = Color.WHITE
	$CanvasJourNuit.show()
	$Neige.emitting = false
	$Perso.taken.connect(objecttaken.bind())
	$Perso.inventaire_keypad.connect(ui.goto_inventaire.bind())
	ui.in_inventaire.connect(disableperso.bind())
	$Place.ui = ui

func disableperso(x: bool):
	$Perso.hold = true

func showinfoplayer(val = null) :
	if val != null :
		$Perso/Label1.text = "%f" % [val]
	else :
		$Perso/Label1.text = "%f" % [$Perso.global_position.x ]
		$Perso/Label2.text = "%f" % [cam.position.x]
		$Perso/Label3.text = "%f" % [cam.get_screen_center_position().x ]

func objecttaken(element : Area2D):
	ui.addtoinventory(element)
	
func objectuse():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var posperso = int($Perso.position.x/window_width)
	saison_now = saisons[0]
	saison_next = saisons[0]
	
	for pos in saisonskeys:
		if posperso >= pos :
			saison_now = saisons[pos]
			break
	for pos in saisonskeys:
		if (posperso+1) >= pos :
			saison_next = saisons[pos]
			break

	movecamera()
	changelight()

func movecamera():
	var center = cam.get_screen_center_position()
	var persopos = $Perso.global_position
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

const NIGHTCOLOR = Color(0.0,0.06,0.114)
const DAYCOLOR = Color(1.0,1.0,0.8)

func changelight():
	var persopos = $Perso.global_position
	if persopos.x > STARTNIGHT and persopos.x < STOPNIGHT :
		var factor : float = (HALFNIGHT-abs(persopos.x-MIDNIGHT))/HALFNIGHT
		var fr : float =  1.0 - factor*(1.0-NIGHTCOLOR.r)
		var fg : float =  1.0 - factor*(1.0-NIGHTCOLOR.g)
		var fb : float =  1.0 - factor*(1.0-NIGHTCOLOR.b)
		$CanvasJourNuit.color = Color(fr,fg,0.8*fb,1.0)
		showinfoplayer(fr)
	pass

func addground():
	var refsprite = $Sol0/Herbes
	var newsprite : Sprite2D = refsprite.duplicate()
	newsprite.position = refsprite.position + nbgrounds*Vector2(window_width,0)

	var png : String = saison_next["res"]
	var neige = saison_next["neige"]
	newsprite.texture = load(png)
	nbgrounds += 1
	$Sol0.add_child(newsprite)
	$Sol0/CollisionShape.shape.size.x = window_width * nbgrounds
	$Sol0/CollisionShape.position.x = window_width * nbgrounds / 2
	
	if neige :
		$Neige.position.x = int(newsprite.position.x + window_width/2)
		$Neige.emitting = true
	else:
		$Neige.emitting = false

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
