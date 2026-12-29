extends CanvasModulate
## Classe permettant de mettre en place un visuel nuit en fonction de la position globale
class_name JourNuit

## Début de la zone d'assombrissement
@export var startnight : float = -1.0
## Fin de la zone d'assombrissement (-1 si infinie)
@export var stopnight : float = -1.0
## durée avant la nuit complète et avant le lever du jour
@export var before_and_after_night : float = 100.0

## écart par défaut pour position le maxnight par rapport à start ou stop
const DELTAMAX : float = 100.0
## Inverse de la couleur d'ambiance sombre
@export var nightcolor : Color = Color(0.0,0.06,0.114)
## Inverse de la couleur d'ambiance claire
@export var daycolor : Color = Color(1.0,1.0,0.8)

var _cam : Camera2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	assert(startnight != -1 or stopnight != -1, "startnight et stopnight ne peuvent être à -1 tous les deux")
	assert(startnight == -1 or stopnight == -1 or startnight < stopnight,"startnight doit être avant stopnight")
	assert(before_and_after_night >= 0, \
			"Le before_and_after_night doit être positif")
	
func init_positions(a_start, a_stop):
	startnight = a_start
	stopnight = a_stop

func changelight():
	## Représente le facteur d'assombrissement (0.0 : jour, 1.0 : nuit)
	var factor : float
	var campos = _cam.global_position
	if (startnight != -1 and campos.x <= startnight-before_and_after_night) or \
	   (stopnight != -1 and campos.x >= stopnight+before_and_after_night):
		# On est en dehors de la plage [start,stop], c'est le jour
		factor = 0.0
	elif (startnight != -1 and campos.x < startnight and campos.x >=startnight-before_and_after_night):
		# On est après le jour mais avant le plus sombre
		factor = clampf(1-(startnight - campos.x)/before_and_after_night,0,1)
	elif (stopnight != -1 and campos.x > stopnight  and campos.x  <= stopnight+before_and_after_night  ):
		# On est après le plus sombre mais avant le jour (TODO : c'est la même chose que startdark == -1)
		factor = clampf(1-(campos.x - stopnight)/before_and_after_night,0,1)
	elif (startnight == -1 and campos.x <= stopnight):
		# on est encore dans la nuit, depuis le début
		factor = 1.0
	elif (stopnight == -1 and campos.x >= startnight+before_and_after_night):
		# on dans la nuit, depuis le début
		factor = 1.0
	else :
		#Nécessairement on est la nuit
		factor = 1.0
		
	#factor = clampf(factor,0.3,0.7)
	color = factor * nightcolor + (1-factor) * daycolor
	color.a = 1.0

var prevcamposx : float = -1
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if _cam == null :
		_cam = get_viewport().get_camera_2d()
	if prevcamposx != _cam.global_position.x :
		prevcamposx = _cam.global_position.x 
		changelight()
