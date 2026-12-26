extends DirectionalLight2D
class_name ClairSombre

## Début de la zone d'assombrissement
@export var startdark : float
## Fin de la zone d'assombrissement (-1 si infinie)
@export var stopdark : float = -1.0
## Position à partir de laquelle le sombre est au maximum
@export var maxdark : float
## ???
#@export var halfdark : float
## Inverse de la couleur d'ambiance sombre
@export var darksubcolor : Color = Color(1.0,1.0,1.0,1.0)
## Inverse de la couleur d'ambiance claire
@export var daysubcolor : Color =  Color(0.81,0.70,0.55,1.0)

var _cam : Camera2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if maxdark == 0 : # FIXME si stop ou start == -1
		if startdark != 0  :
			maxdark = (stopdark+startdark)/2
	#if halfdark == 0 :
	#	halfdark = (stopdark-startdark)/2

func init_positions(a_start, a_stop, a_maxdark, a_halfdark):
	startdark = a_start
	stopdark = a_stop
	maxdark = a_maxdark
	#halfdark = a_halfdark

func changelight():
	if _cam == null :
		_cam = get_viewport().get_camera_2d()
	var campos = _cam.global_position
	if (startdark == -1 or campos.x > startdark) and (stopdark == -1 or campos.x < stopdark) :
		var factor
		if stopdark == -1 :
			factor = min(max(0,(campos.x - startdark)/(maxdark - startdark)),1)
		color = factor * darksubcolor + (1-factor) * daysubcolor
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	changelight()
