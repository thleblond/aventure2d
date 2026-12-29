@tool
extends DirectionalLight2D
class_name ClairSombre

## Début de la zone d'assombrissement
@export var startdark : float
## Fin de la zone d'assombrissement (-1 si infinie)
@export var stopdark : float = -1.0
## Position à partir de laquelle le sombre est au maximum
@export var maxdark : float= -1.0
## écart par défaut pour position le maxdark par rapport à start ou stop
const DELTAMAX : float = 100.0
## Inverse de la couleur d'ambiance sombre
@export var darksubcolor : Color = Color(1.0,1.0,1.0,1.0)
## Inverse de la couleur d'ambiance claire
@export var daysubcolor : Color =  Color(0.81,0.70,0.55,1.0)

## Objet modèle qui va bloquer le passage dans le noir
@export var blocage : StaticBody2D
## Objet réel qui bloque le passage
var darkblocage : StaticBody2D
	
var _cam : Camera2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(startdark != -1 or stopdark != -1, "startdark et stopdark ne peuvent être à -1 tous les deux")
	assert(startdark == -1 or stopdark == -1 or startdark < stopdark,"startdark doit être avant stopdark")
	if maxdark == -1 :
		# Il faut l'initialiser
		if stopdark == -1 :
			maxdark = startdark + DELTAMAX
		elif startdark == -1 :
			maxdark = stopdark - DELTAMAX
		else :
			maxdark = (stopdark+startdark)/2
	assert(stopdark == -1 or maxdark < stopdark)
	assert(startdark == -1 or maxdark > startdark)
	if Engine.is_editor_hint() :
		color = daysubcolor
	if not Utils.has_option("UNBLOCK"):
		buildblocage()

func buildblocage():
	var tscn = load("res://objets/blocage.tscn")
	darkblocage = tscn.instantiate()
	darkblocage.position.x = maxdark + 1142.0 #TODO valeur window, à trouver autrement
	darkblocage.position.y = blocage.position.y
	darkblocage.scale = blocage.scale
	get_parent().add_child.call_deferred(darkblocage)
	
	
func init_positions(a_start, a_stop, a_maxdark):
	startdark = a_start
	stopdark = a_stop
	maxdark = a_maxdark

func changelight():
	if _cam == null :
		_cam = get_viewport().get_camera_2d()
	var campos = _cam.global_position
	if (startdark != -1 and campos.x <= startdark) or \
	   (stopdark != -1 and campos.x >= stopdark):
		# On est en dehors de la plage [start,stop], c'est le clair
		color = daysubcolor
	elif (startdark == -1 or campos.x > startdark) and (stopdark == -1 or campos.x < stopdark) :
		var factor
		if stopdark == -1 :
			factor = min(max(0,(campos.x - startdark)/(maxdark - startdark)),1)
		elif startdark == -1 :
			factor = min(max(0,(stopdark - campos.x)/(stopdark - maxdark)),1)
		elif campos.x < maxdark :
			# On est avant le plus sombre (TODO : c'est la même chose que stopdark == -1)
			factor = min(max(0,(campos.x - startdark)/(maxdark - startdark)),1)
		elif campos.x > maxdark :
			# On est après le plus sombre (TODO : c'est la même chose que startdark == -1)
			factor = min(max(0,(stopdark - campos.x)/(stopdark - maxdark)),1)
		
		#factor = clampf(factor,0.3,0.7)
		color = factor * darksubcolor + (1-factor) * daysubcolor
	else :
		assert(false,"FIXME doit-on vraiment tomber là ?")
# Called every frame. 'delta' is the elapsed time since the previous frame.

func disable():
	darkblocage.hide()
	pass #TODO
	
func _process(_delta: float) -> void:
	if not Engine.is_editor_hint() :
		changelight()
