extends Node2D

@onready var cam : Camera2D = $Camera2D
@onready var ui : Control = $Camera2D/UI

var reachcenter : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$CanvasJourNuit.color = Color.WHITE
	$CanvasJourNuit.show()
	$Perso.taken.connect(objecttaken.bind())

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
		addherbes() # Ici on n'utilise pas le parallax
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

var nbherbesprites = 1

func addherbes():
	var refsprite = $Sol0/Herbes
	var spritelength = refsprite.texture.get_size().x
	if (cam.position.x - 1) / spritelength < nbherbesprites - 1 :
		return
	var newsprite : Sprite2D = refsprite.duplicate()
	newsprite.position = refsprite.position + nbherbesprites*Vector2(spritelength,0)
	nbherbesprites += 1
	$Sol0.add_child(newsprite)
	$Sol0/CollisionShape.shape.size.x = spritelength * nbherbesprites
	$Sol0/CollisionShape.position.x = spritelength * nbherbesprites / 2
	
