extends Node2D

var activaciones: int = 0
var baterias: int = 0
var terminado: bool = false
var abierto:bool = false
var perdido: bool = false

func _ready() -> void:
	Global.escondido = false
	# La escena sigue funcionando en pausa (para poder pulsar R)...
	process_mode = Node.PROCESS_MODE_ALWAYS
	# ...pero Dron y Jugador sí se paran
	$Dron.process_mode = Node.PROCESS_MODE_PAUSABLE
	$Jugador.process_mode = Node.PROCESS_MODE_PAUSABLE
	for bateria: Area2D in [$BateriaA, $BateriaB]:
		bateria.body_entered.connect(_recoger_bateria.bind(bateria))

func _process(_delta: float) -> void:
	if perdido or terminado or Global.escondido:
		return
	for cuerpo in $Dron/Vision.get_overlapping_bodies():
		if cuerpo.name == "Jugador":
			perdido = true
			$Estado.text = "El dron te ve. Pulsa R para reiniciar."
			get_tree().paused = true
			return

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reiniciar"):
		get_tree().paused = false
		get_tree().reload_current_scene()

func _on_sensor_body_entered(cuerpo: Node2D) -> void:
	if baterias >=2 && !abierto:
		activaciones += 1
		abierto = true
		$Puerta/Forma.set_deferred("disabled", true)
		$Puerta.hide()
		$Estado.text = "%s ha activado el sensor." % cuerpo.name
		_actualizar_marcador()

func _recoger_bateria(_cuerpo: Node2D, bateria: Area2D) -> void:
	bateria.queue_free()
	baterias += 1
	$Estado.text = "Batería recogida."
	_actualizar_marcador()

func _on_salida_body_entered(_cuerpo: Node2D) -> void:
	if terminado:
		return
	if baterias < 2:
		$Estado.text = "Te faltan baterías. Recógelas y vuelve a entrar."
		return
	terminado = true
	$Estado.text = "Entrega completada. Pulsa R para repetir."

func _actualizar_marcador() -> void:
	$Marcador.text = "Baterías %d/2     ·     Activaciones %d" % [baterias, activaciones]

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Jugador":
		Global.escondido=true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Jugador":
		Global.escondido=false
