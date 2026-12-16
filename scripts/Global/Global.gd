extends Node


##---Control Variables---#

const text_CSV_name: String = "Text_translated.csv"
const AI_CSV_name: String = "Night_database.csv"
const DELIMITER: String = ";"

const user_root: String = "user://"
const configuration_rout: String = "config.json"
const partida_rout: String = "partida.json"
const partida_prov_rout: String = "partida_prov.json"
const progreso_rout: String = "progreso.json"
const debug_partida_rout: String = "deb-partida.json"
const chica_dm_temporal_file: String = "XcAw2dfEoDcw1dfseo38FSo3ewS2.json"

var dead_scene_type := 0
var killed_by := "none" # bonnie, chica, freddy, foxy. none es cuando no te ha matado nadie


##---Control Functions---#


##text

func get_csv_value_int(csv:String, row_index: int, col_index: int): # Devuelve el valor de la casilla indicada del csv por las coordenadas
	var path := "res://Data/" + csv
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("No se pudo abrir el archivo CSV: " + path)
		return null

	var table: Array = []
	while not file.eof_reached():
		var line = file.get_line().strip_edges()
		if line != "":
			table.append(line.split(DELIMITER)) # Cada línea → Array de strings
	file.close()

	# Ajustamos porque el csv usa índices desde 1, pero en arrays es desde 0
	var r = row_index - 1
	var c = col_index - 1

	if r < 0 or r >= table.size():
		return null
	if c < 0 or c >= table[r].size():
		return null

	var cell = table[r][c].strip_edges()

	if cell != "": return int(cell)
	else: return null

func get_csv_value_id(csv:String, row_id: String, col_id: String) -> String: # Devuelve el valor de la casilla indicada del csv por las ids
	var path := "res://Data/" + csv
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("No se pudo abrir el archivo CSV: " + path)
		return "Something went wrong... (CSV not found)"
	
	# Leer la cabecera para encontrar el índice del idioma
	if file.eof_reached():
		file.close()
		return "Something went wrong... (empty CSV)"
	
	var header = file.get_csv_line(DELIMITER)
	var col_index = header.find(col_id)
	if col_index == -1:
		file.close()
		return "Something went wrong... (Language not found: " + col_id + ")"
	
	# Buscar la fila correspondiente al row_id
	while not file.eof_reached():
		var columns = file.get_csv_line(DELIMITER)
		if columns.size() == 0:
			continue
		
		if columns[0] == row_id:
			if col_index < 0 or col_index >= columns.size():
				return "Something went wrong... (col out of range)"
			var cell = columns[col_index].strip_edges()
			file.close()
			return cell if cell != "" else "Something went wrong... (empty cell)"
	
	file.close()
	return "Something went wrong... (id non existant)"

##File Management

func guardar_configuration():
	
	var configuration := {
		"language": language,
		"audio_language": audio_language,
		"minigame_text_speed_mult": minigame_text_speed_mult,
		"mouse_custom_op": mouse_custom_op,
		"mouse_custom_punt": mouse_custom_punt,
		"mouse_cam_see": mouse_cam_see,
		#"linterna_skin": linterna_skin,
		#"energia_skin": energia_skin,
		"fade": fade,
		"misc": misc,
		"screen": screen,
		"audio": {
			"master": clamp(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")), -80, 24),
			"musica": clamp(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musica")), -80, 24),
			"sfx": clamp(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")), -80, 24),
		}
	}
	if configuration["mouse_custom_op"] < 0.5:
		configuration["mouse_custom_op"] = 0.5
	
	var path := user_root + configuration_rout
	var file := FileAccess.open(path, FileAccess.WRITE)
	
	if file:
		file.store_string(JSON.stringify(configuration)) # "\t" = formato legible
		file.close()
		print("Configuración guardada")
	else:
		push_warning("Configuración fallida")

func leer_configuration():
	
	var path := user_root + configuration_rout
	if not FileAccess.file_exists(path):
		print("No existe el archivo de configuración.")
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var configuration = JSON.parse_string(text)
	if configuration == null:
		push_warning("Error al leer JSON.")
		return
	
	# Cargar variables
	language = configuration.get("language", language)
	audio_language = configuration.get("audio_language", audio_language)
	minigame_text_speed_mult = configuration.get("minigame_text_speed_mult", minigame_text_speed_mult)
	mouse_custom_op = configuration.get("mouse_custom_op", mouse_custom_op)
	mouse_custom_punt = configuration.get("mouse_custom_punt", mouse_custom_punt)
	mouse_cam_see = configuration.get("mouse_cam_see", mouse_cam_see)
	#if configuration.has("linterna_skin"):
		#_asign_recursive_diccionary(configuration.get("linterna_skin"), linterna_skin)
	#if configuration.has("energia_skin"):
		#_asign_recursive_diccionary(configuration.get("energia_skin"), energia_skin)
	if configuration.has("fade"):
		_asign_recursive_diccionary(configuration.get("fade"), fade)
	if configuration.has("misc"):
		_asign_recursive_diccionary(configuration.get("misc"), misc)
	if configuration.has("screen"):
		_asign_recursive_diccionary(configuration.get("screen"), screen)
	# Esto podria hacerlo metiendo toda la configuración en un diccionario y _asign(config, configuration), pero ya no voy a cambiar todo el codigo para ahorarme unas lineas
	
	if configuration.has("audio"):
		var audio = configuration["audio"]
		if audio.has("master"):
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), audio["master"])
		if audio.has("musica"):
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musica"), audio["musica"])
		if audio.has("sfx"):
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), audio["sfx"])
	
	aply_screen_configuration()
	
	print("Configuración cargada")

func guardar_configuration_default():
	config_default = {
		"language": language,
		"audio_language": audio_language,
		"minigame_text_speed_mult": minigame_text_speed_mult,
		"mouse_custom_op": mouse_custom_op,
		"mouse_custom_punt": mouse_custom_punt,
		"mouse_cam_see": mouse_cam_see,
		#"linterna_skin": linterna_skin.duplicate(true),
		#"energia_skin": energia_skin.duplicate(true),
		"fade": fade.duplicate(true),
		"misc": misc.duplicate(true),
		"screen": screen.duplicate(true),
		"audio": {
			"master": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")),
			"musica": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musica")),
			"sfx": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")),
			}
	}

func reset_configuration():
	if config_default == null:
		print("There is no defualt configuration")
		return
	language = config_default.get("language", language)
	audio_language = config_default.get("audio_language", audio_language)
	minigame_text_speed_mult = config_default.get("minigame_text_speed_mult", minigame_text_speed_mult)
	mouse_custom_op = config_default.get("mouse_custom_op", mouse_custom_op)
	mouse_custom_punt = config_default.get("mouse_custom_punt", mouse_custom_punt)
	mouse_cam_see = config_default.get("mouse_cam_see", mouse_cam_see)
	#_asign_recursive_diccionary(config_default.get("linterna_skin"), linterna_skin)
	#_asign_recursive_diccionary(config_default.get("energia_skin"), energia_skin)
	_asign_recursive_diccionary(config_default.get("fade"), fade)
	_asign_recursive_diccionary(config_default.get("misc"), misc)
	_asign_recursive_diccionary(config_default.get("screen"), screen)
	if config_default.has("audio"):
		var audio = config_default["audio"]
		if audio.has("master"):
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), audio["master"])
		if audio.has("musica"):
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musica"), audio["musica"])
		if audio.has("sfx"):
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), audio["sfx"])

func delete_config_file():
	var path := user_root + configuration_rout
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func aply_screen_configuration():
	if screen["vsync"]:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		Engine.max_fps = 0
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = screen["fps"]
	if screen["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	
	#push_warning("no global enviroment...")
	GlobalWorldEnvironment.environment.adjustment_brightness = screen["brightness"]

# La mayor parte de esto se maneja en scene manager

func guardar_partida():
	
	if debug["debug_mode"]: # si estas en debug mode, usas el archivo de debug, tanto si tienes override como si no
		guardar_partida_debug()
	
	if debug["prevent_save"]: # adenmas, si quitas el prevent save, tu partida normal tambien se actualizara
		return
	
	var partida := {
		"noche": noche,
		"safe_code": safe_code,
		"inventario": inventario,
		"mapa": mapa,
		"dm": dm,
		"dm_unlocks": dm_unlocks,
		"map_items": map_items,
		"id_dialogs": id_dialogs
	}
	
	var path := user_root + partida_rout
	var file := FileAccess.open(path, FileAccess.WRITE)
	
	if file:
		file.store_string(JSON.stringify(partida)) # "\t" = formato legible
		print("Partida guardada")
	else:
		push_warning("Partida fallida")
	file.close()

func guardar_partida_provisional(): # partida provisional no necesita su contraparte debug
	
	var partida := { #como todo lo relacionado con los dm se maneja a parte de que mueras o no, no lo meto...
		"noche": noche,
		"safe_code": safe_code,
		"inventario": inventario,
		"mapa": mapa,
		"map_items": map_items,
		"id_dialogs": id_dialogs,
		"items": Items.objects
	}
	
	var path := user_root + partida_prov_rout
	var file := FileAccess.open(path, FileAccess.WRITE)
	
	if file:
		file.store_string(JSON.stringify(partida)) # "\t" = formato legible
		print("Partida provisional guardada")
	else:
		push_warning("Partida fallida")
	file.close()

func guardar_death_minigames():
	
	if debug["debug_mode"]: # si estas en debug mode, usas el archivo de debug, tanto si tienes override como si no
		
		var devpath := user_root + debug_partida_rout
		
		if not FileAccess.file_exists(devpath):
			print("No existe el archivo de partida.")
			return
		
		var devfile = FileAccess.open(devpath, FileAccess.READ)
		var devtext = devfile.get_as_text()
		devfile.close()
		
		var devpartida = JSON.parse_string(devtext) # Cargamos los archivos de partida
		if devpartida == null:
			push_warning("Error al leer JSON.")
			return
		
		sync_debug_to_current()
		devpartida["dm"] = dm
		devpartida["dm_unlocks"] = dm_unlocks
		
		devfile = FileAccess.open(devpath, FileAccess.WRITE)
		
		if devfile:
			devfile.store_string(JSON.stringify(devpartida)) # "\t" = formato legible
			print("Partida guardada")
			devfile.close()
		else:
			push_warning("Partida fallida")
	
	if debug["prevent_save"]:
		return
	
	var path := user_root + partida_rout
	
	if not FileAccess.file_exists(path):
		print("No existe el archivo de partida.")
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var partida = JSON.parse_string(text) # Cargamos los archivos de partida
	if partida == null:
		print("Error al leer JSON.")
		return
	
	partida["dm"] = dm
	partida["dm_unlocks"] = dm_unlocks
	
	file = FileAccess.open(path, FileAccess.WRITE)
	
	if file:
		file.store_string(JSON.stringify(partida)) # "\t" = formato legible
		print("Partida guardada")
	else:
		print("Partida fallida")
	file.close()

func guardar_partida_debug():
	var devpartida: Dictionary

	sync_debug_to_current()
	devpartida = {
		"noche": noche,
		"safe_code": safe_code,
		"inventario": inventario,
		"mapa": mapa,
		"dm": dm,
		"dm_unlocks": dm_unlocks,
		"map_items": map_items,
		"id_dialogs": id_dialogs
	}

	var devpath := user_root + debug_partida_rout
	var devfile := FileAccess.open(devpath, FileAccess.WRITE)

	if devfile:
		devfile.store_string(JSON.stringify(devpartida)) # "\t" = formato legible
		print("Debug partida guardada")
		devfile.close()
	else:
		push_warning("Debug partida fallida")

func leer_partida():
	
	if debug["debug_mode"]:
		
		#-Carga debug-
		
		var devpath := user_root + debug_partida_rout
		
		if FileAccess.file_exists(devpath):
			
			var devfile = FileAccess.open(devpath, FileAccess.READ)
			var devtext = devfile.get_as_text()
			devfile.close()
			
			var devpartida = JSON.parse_string(devtext)
			if devpartida == null:
				push_warning("Error al leer JSON.")
				return
			
			# Cargar variables
			
			noche = devpartida.get("noche", noche)
			safe_code = _asign_array_int(devpartida.get("safe_code", safe_code), SAFE_CODE_SIZE)
			if devpartida.has("inventario"):
				_asign_recursive_diccionary(devpartida.get("inventario"), inventario)
			if devpartida.has("mapa"):
				_asign_recursive_diccionary(devpartida.get("mapa"), mapa)
			if devpartida.has("dm"):
				_asign_recursive_diccionary(devpartida.get("dm"), dm)
			if devpartida.has("dm_unlocks"):
				_asign_recursive_diccionary(devpartida.get("dm_unlocks"), dm_unlocks)
			if devpartida.has("map_items"):
				_asign_recursive_diccionary(devpartida.get("map_items"), map_items)
			if devpartida.has("id_dialogs"):
				id_dialogs = devpartida.get("id_dialogs").duplicate()
			
			sync_debug_to_current()
			
			print("Debug partida cargada")
			return
		
		print("No existe el archivo de partida debug. Leyendo partida normal")
	
	#--Carga normal--
	
	var path := user_root + partida_rout
	
	if not FileAccess.file_exists(path):
		print("No existe el archivo de partida.")
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var partida = JSON.parse_string(text)
	if partida == null:
		print("Error al leer JSON.")
		return
	
	# Cargar variables
	
	noche = partida.get("noche", noche)
	safe_code = _asign_array_int(partida.get("safe_code", safe_code), SAFE_CODE_SIZE)
	if partida.has("inventario"):
		_asign_recursive_diccionary(partida.get("inventario"), inventario)
	if partida.has("mapa"):
		_asign_recursive_diccionary(partida.get("mapa"), mapa)
	if partida.has("dm"):
		_asign_recursive_diccionary(partida.get("dm"), dm)
	if partida.has("dm_unlocks"):
		_asign_recursive_diccionary(partida.get("dm_unlocks"), dm_unlocks)
	if partida.has("map_items"):
		_asign_recursive_diccionary(partida.get("map_items"), map_items)
	if partida.has("id_dialogs"):
		id_dialogs = partida.get("id_dialogs").duplicate()
	
	print("Partida cargada")

func leer_partida_provisional():
	
	var path := user_root + partida_prov_rout
	
	if not FileAccess.file_exists(path):
		print("No existe el archivo de partida.")
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var partida = JSON.parse_string(text)
	if partida == null:
		print("Error al leer JSON.")
		return
	
	# Cargar variables
	
	noche = partida.get("noche", noche)
	safe_code = _asign_array_int(partida.get("safe_code", safe_code), SAFE_CODE_SIZE)
	if partida.has("inventario"):
		_asign_recursive_diccionary(partida.get("inventario"), inventario)
	if partida.has("mapa"):
		_asign_recursive_diccionary(partida.get("mapa"), mapa)
	if partida.has("map_items"):
		_asign_recursive_diccionary(partida.get("map_items"), map_items)
	if partida.has("id_dialogs"):
		id_dialogs = partida.get("id_dialogs").duplicate()
	if partida.has("items"):
		_asign_recursive_diccionary(partida.get("items"), Items.objects)
	
	print("Partida provisional cargada")

func eliminar_partida():
	var path := user_root + partida_rout
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func eliminar_partida_provisional():
	var path := user_root + partida_prov_rout
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func eliminar_debug_partida():
	var path := user_root + debug_partida_rout
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func eliminar_dialogos():
	
	var path := user_root + partida_rout
	
	if not FileAccess.file_exists(path):
		print("No existe el archivo de partida.")
		return
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var partida = JSON.parse_string(text) # Cargamos los archivos de partida
	if partida == null:
		print("Error al leer JSON.")
		return
	
	partida["id_dialogs"] = []
	
	file = FileAccess.open(path, FileAccess.WRITE)
	
	if file:
		file.store_string(JSON.stringify(partida)) # "\t" = formato legible
		print("Partida guardada")
	else:
		print("Partida fallida")
	file.close()

func sync_debug_to_current():
	debug["game_state"]["night"] = noche
	debug["game_state"]["combination"] = safe_code
	_asign_recursive_diccionary(inventario, debug["game_state"]["inventario"])
	_asign_recursive_diccionary(mapa, debug["game_state"]["mapa"])
	_asign_recursive_diccionary(dm, debug["game_state"]["dm"])
	_asign_recursive_diccionary(map_items, debug["game_state"]["map_items"])

func sync_current_to_debug():
	noche = debug["game_state"]["night"]
	safe_code = _asign_array_int(debug["game_state"]["combination"], SAFE_CODE_SIZE)
	_asign_recursive_diccionary(debug["game_state"]["inventario"], inventario)
	_asign_recursive_diccionary(debug["game_state"]["mapa"], mapa)
	_asign_recursive_diccionary(debug["game_state"]["dm"], dm)
	_asign_recursive_diccionary(debug["game_state"]["map_items"], map_items)



func guardar_progreso():
	if debug["prevent_save"]:
		return
	
	var progreso := {
		"custom_night": custom_night,
		"finales": finales,
	}
	
	var path := user_root + progreso_rout
	var file := FileAccess.open(path, FileAccess.WRITE)
	
	if file:
		file.store_string(JSON.stringify(progreso)) # "\t" = formato legible
		file.close()
		print("Progreso guardado")
	else:
		push_warning("Progreso fallido")

func leer_progreso():
	var path := user_root + progreso_rout
	if not FileAccess.file_exists(path):
		print("No existe el archivo de progreso... asignando manualmente")
		custom_night = false
		var no_finales := {
			"mediocre": false,
			"party": false,
			"bad": false,
			"true": false,
			"good": false,
			"420": false,
		}
		_asign_recursive_diccionary(no_finales, finales) # lo hago asi para asegurarme de que si lees el progreso sin haber archivo, significa que no tienes nada desbloqueado...
		return # Por ejemlo, cuando haces exit debug mode, se tiene que resetear aunque no exista el archivo.
	
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	
	var progreso = JSON.parse_string(text)
	if progreso == null:
		push_warning("Error al leer JSON.")
		return
	
	custom_night = progreso.get("custom_night", custom_night)
	_asign_recursive_diccionary(progreso.get("finales"), finales)
	
	print("Progreso cargado")

func eliminar_progreso():
	var path := user_root + progreso_rout
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func existe_algo() -> bool:
	var path_conf := user_root + configuration_rout
	var path_game := user_root + partida_rout
	var path_progress := user_root + progreso_rout
	print(user_root)
	return FileAccess.file_exists(path_conf) or FileAccess.file_exists(path_game) or FileAccess.file_exists(path_progress)


func create_chica_temporal_file():
	var path := user_root + chica_dm_temporal_file
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.close()

func find_and_delete(route: String) -> bool:
	var path := user_root + route
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
		return true
	else: return false


##misc

func _asign_recursive_diccionary(dick_origin: Dictionary, dick_destiny: Dictionary): # Los diccionarios ya funcionan como referencia en GDscrip
	
	for key in dick_origin:
		
		if not dick_destiny.has(key):
			continue # Si hay una configuración en el archivo que no está en el codigo, se ignora
		
		var origin_value = dick_origin[key]
		var destiny_value = dick_destiny[key]

		if typeof(origin_value) == TYPE_DICTIONARY and typeof(destiny_value) == TYPE_DICTIONARY:
			_asign_recursive_diccionary(origin_value, destiny_value)
		else:
			match typeof(destiny_value):
				TYPE_INT:
					dick_destiny[key] = int(origin_value)
				TYPE_FLOAT:
					dick_destiny[key] = float(origin_value)
				TYPE_BOOL:
					dick_destiny[key] = bool(origin_value)
				TYPE_STRING:
					dick_destiny[key] = str(origin_value)
				_:
					dick_destiny[key] = origin_value

func _asign_array_int(_array: Array, _max_size: int) -> Array[int]:
	var _new_array: Array[int] = []
	
	for i in _max_size:
		_new_array.append(int(_array[i]))
	
	return _new_array

##---Configuration---#


var config_default: Dictionary

var language := "En" 
var audio_language := "En"

var minigame_text_speed_mult := 1.0

var mouse_custom_op := 1.0
var mouse_custom_punt := "3"
var mouse_cam_see := true

var fade := {
	"Energia": {
		"Active": true,
		"Time": 1.5,
		"Speed": 2.0
	},
	"Linterna": {
		"Active": true,
		"Time": 1.5,
		"Speed": 2.0
	}
}

var misc := {
	"Switch_Doors_Back": true,
	"Auto_cam_lights": true,
	"Flick_cams": false,
	"When_dead_go_to": "night",
	"When_win_go_to": "shift",
}

var screen := {
	"vsync": true,
	"fps": 0,
	"show_fps": false,
	"fullscreen": true,
	"brightness": 1.0,
}

var experimental := {
	"ai_normalizer": 1,
	"fuses": false,
	"task": false,
}

##---Variables Progreso---#


var custom_night := false

var finales := {
	"mediocre": false,
	"party": false,
	"bad": false,
	"true": false,
	"good": false,
	"420": false,
}

##---Variables Partida---#

var noche := 0 # 1-6, 0 es custom night.

const SAFE_CODE_SIZE := 5
var safe_code: Array[int] = [2, 7, 3, 5, 3] # el codigo en orden de la caja
var location_key := 0


var inventario: Dictionary[String, bool] = {
	"key": false,
	"recorder": false,
	"screwdriver": false,
	"pen": false,
	"files": false,
	"safe_usb_key": false,
	"dm_usb_key": true,
	"exe": false,
}


var mapa: Dictionary[String, bool] = {
	"door_office_open": false,
	"death_minigames": false,
	"safe_open": false,
	"safe_opened_by_animatronic": false,
	"computer_on": false,
	"computer_working": false,
	"computer_failed": false,
	"signed_in": false,
	"backstage_opend": false,
}


enum Estado { STANDBY, COMPLETADO, SALVADO }

var dm: Dictionary[String, Estado] = {
	"bonnie": Estado.STANDBY,
	"chica": Estado.STANDBY,
	"freddy": Estado.STANDBY,
	"foxy": Estado.STANDBY,
}

var dm_unlocks: Dictionary[String, bool] = {
	"fuse": false,
	"music_box": false,
}

var map_items = { # es importante la notación "lugar_item"
	"kitchen_water_bottle": false,
	"main_water_bottle": false,
	"closet_batteries": false,
	"pas_batteries": false,
	"arcade_batteries": false,
	"almacen_batteries": false,
	"box_toy": false,
	"almacen_toy": false,
	"pas_fuse": false,
	"almacen_fuse": false,
	"closet_fuse": false,
	"arcade_fuse": false,
}

var id_dialogs: Array = []

##---Funciones Partida---#


func randomize_safe_code():
	if debug["game_state"]["override"] and debug["game_state"]["force_combination"]:
		return # simplemente no cambia la combinacion
	else:
		for i in range(0, 5):
			Global.safe_code[i] = min(randi_range(1, 9),randi_range(1, 9)) # Hago el minimo para fomentar numeros pequeños, lo que facilita conseguir el código en la noche 5
		print("Safe code set: ", Global.safe_code)

func create_new_game():
	eliminar_partida()
	for key in mapa: # reinicia todos los elementos
		mapa[key] = false
	for key in inventario: # no necesito hacer recursividad ni nada raro pues todos los elementos son bool
		inventario[key] = false
	for key in dm: # no necesito hacer recursividad ni nada raro pues todos los elementos son int
		dm[key] = Estado.STANDBY
	for key in map_items: # no necesito hacer recursividad ni nada raro pues todos los elementos son bool
		map_items[key] = false
	noche = 1
	safe_code = [0,0,0,0,0]
	guardar_partida() # opcional. Igual lo quito, pero nose

func randomice_map_items():

	for item in map_items.keys():
		map_items[item] = false

	var number_of_items: int = randi_range(2, 3)
	if noche >= 4: number_of_items += 1

	var consumable_items: Array[String]
	for key in map_items.keys():
		if key.ends_with("batteries") or key.ends_with("water_bottle"):
			consumable_items.append(key)
	
	for i in number_of_items:
		map_items[consumable_items.pick_random()] = true # tambien está implicito que pueden colisionar varios


	if dm_unlocks["fuse"] or experimental["fuses"]:
		var fuse_items: Array[String]
		for key in map_items.keys():
			if key.ends_with("fuse"):
				fuse_items.append(key)
		var number_of_fuses: int = 4 - number_of_items
		if noche >= 4: number_of_fuses += 1

		for i in number_of_fuses:
			var fuse: String = fuse_items.pick_random()
			map_items[fuse] = true
			map_items[fuse.substr(0,fuse.length()-4) + "batteries"] = false # reemplaza la batería de ese lugar (de haber)


	var toy_items: Array[String]
	for key in map_items.keys():
		if key.ends_with("toy"):
			toy_items.append(key)

	if noche >= 4: map_items[toy_items.pick_random()] = true

	#var screws_items: Array[String]
	#for key in map_items.keys():
		#if key.ends_with("screw"):
			#screws_items.append(key)


	print("Set items on map:")
	for key in map_items.keys():
		print(key, ": ", map_items[key])

	_asign_recursive_diccionary(map_items, debug["game_state"]["map_items"])


##---Variables Noche---#

var input_ready := false

var custom_night_ai := [0, 0, 0, 0] # bonnie, chica, freddy, foxy

var timeless: bool
var night_speed := 5

var tick_count: int

var time_hour: int
var time_minute: int

var insanity: int # con 1000 te desmayas

var linterna_bateria := 100:
	get: return linterna_bateria
	set(valor): linterna_bateria = clamp(valor, 0.0, 100.0)

var linterna_bateria_show_anyways_because_i_dont_find_another_good_solution := false


var energia_consumption :={
	"Max": 3,
	"Total": 0,
	"Ventilacion": false,
	"Luces": false,
	"Lights_Consume": false,
	"Cam_lights": false,
	"Puerta_I": false,
	"Puerta_D": false,
	"Linterna_Rec": false,
	"Camaras": false,
	"Heater": 0,
	"Especial": 0
}


var energia := { # swithces
	"General": true,
	"Luces": true,
	"Ventilacion": true,
	"Puertas": true,
	"Linterna": true,
	"Camaras": true,
	"Heater": false
}


##---Funciones Noche---#


func reset_night():
	killed_by = "none"
	insanity = 0
	time_hour = 0
	time_minute = 0
	tick_count = 0
	linterna_bateria = 100
	input_ready = false
	for key in energia:
		set_energia(key, true)
	act_animatronic_ai(time_hour)

func night_starts():
	
	print("Night ", noche, " starts")
	
	if noche == 0:
		return
	
	if noche >= 4 and not inventario["key"]:
		location_key = randi_range(1,4)
	else: location_key = 0
	
	mapa["computer_failed"] = false
	if mapa["computer_working"]:
		print("Watch out! Computer working")
		set_energia_consumption("Especial", 1)

func get_night_info(animatronic: String, night: int, time: int):
	var row: int
	var column := 2 + (night - 1) * 6 + time
	const CSV_name: String = AI_CSV_name
	
	if animatronic == "bonnie":
		row = 2
	elif animatronic == "chica":
		row = 3
	elif animatronic == "freddy":
		row = 4
	elif animatronic == "foxy":
		row = 5
	
	print("animatronic ", animatronic, " to AI level of ", get_csv_value_int(CSV_name, row, column))
	return get_csv_value_int(CSV_name, row, column)

func act_animatronic_ai(hour: int):
	print("Act animatronic AI")
	if noche == 0:
		if hour != 0:
			return
		Bonnie.AI_level = custom_night_ai[0]
		Chica.AI_level = custom_night_ai[1]
		Freddy.AI_level = custom_night_ai[2]
		Foxy.AI_level = custom_night_ai[3]
		return
	
	var bonnie_new_ai = get_night_info("bonnie", noche, hour)
	if bonnie_new_ai != null:
		if hour != 0 and Bonnie.AI_level == 0 and bonnie_new_ai > 0:
			Bonnie.AI_level = bonnie_new_ai
			Bonnie.move()
		else:
			Bonnie.AI_level = bonnie_new_ai
	
	var chica_new_ai = get_night_info("chica", noche, hour)
	if chica_new_ai != null:
		if hour != 0 and Chica.AI_level == 0 and chica_new_ai > 0:
			Chica.AI_level = chica_new_ai
			Chica.move()
		else:
			Chica.AI_level = chica_new_ai
	
	var freddy_new_ai = get_night_info("freddy", noche, hour)
	if freddy_new_ai != null:
		if hour != 0 and Freddy.AI_level == 0 and freddy_new_ai > 0:
			Freddy.AI_level = freddy_new_ai
			Freddy.move()
		else:
			Freddy.AI_level = freddy_new_ai
	
	var foxy_new_ai = get_night_info("foxy", noche, hour)
	if foxy_new_ai != null:
		if hour != 0 and Foxy.AI_level == 0 and foxy_new_ai > 0:
			Foxy.AI_level = foxy_new_ai
			Foxy.move()
		else:
			Foxy.AI_level = foxy_new_ai
	
	act_ai_state.emit()
	print("animatronic AI Acted successfully")


func tick():
	
	if debug["debug_mode"] and debug["cheats"]["instawin"]:
		time_hour = 6
	
	if not energia["Ventilacion"]:
		if not energia["General"]:
			insanity += 1
		else:
			insanity += 2
	
	tick_count += 1
	if tick_count == night_speed:
		tick_count = 0
		time_minute += 1
		if insanity > -100 and energia["Ventilacion"]:
			if insanity > 999:
				insanity = 999
			else:
				insanity -= 2 # de momento voy a hacer que la insanidad baje en 1 cada 5 ticks...
		if time_minute == 60:
			time_minute = 0
			time_hour += 1
			if time_hour < 6:
				act_animatronic_ai(time_hour)
	
	if timeless:
		time_minute = 0
		time_hour = 0


##---Energía---#
#Claude AI refactored this code. It was a whole mess with a ton of bugs. I checked and modify it tho.

# Consumidores que suman 1 cuando están activos. "Luces", "Heater" y "Especial" se tratan aparte.
const CONSUMIDORES_SIMPLES := ["Ventilacion", "Puerta_I", "Puerta_D", "Cam_lights", "Linterna_Rec", "Camaras"]

func _log_energia(mensaje: String):
	print(time_hour, ":", str(time_minute).pad_zeros(2), " - ", mensaje)

# --- API pública (la que usan los demás scripts) ---

func set_energia(nombre: String, valor: bool): # Cambia un switch
	if not energia.has(nombre):
		return
	if energia[nombre] == valor:
		_log_energia("switch %s ya estaba en %s" % [nombre, valor])
		return

	_log_energia("switch: %s - %s" % [nombre, valor])

	if nombre == "General" and not valor: # Si se apaga General, se apagan todos
		for tipo in energia:
			energia[tipo] = false
	else:
		energia[nombre] = valor

	_recalcular_energia()
	energia_actualizada.emit()

func set_energia_consumption(nombre: String, valor: int): # Cambia lo que consume un elemento
	if not energia_consumption.has(nombre) or nombre == "Max" or nombre == "Total":
		return

	if nombre == "Heater" or nombre == "Especial":
		energia_consumption[nombre] = valor
	else:
		energia_consumption[nombre] = (valor != 0)

	_recalcular_energia()

func consumtion(): # Solo calcula el total, no toca nada más
	var total := 0
	for clave in CONSUMIDORES_SIMPLES:
		if energia_consumption[clave]:
			total += 1
	if energia_consumption["Luces"] and energia_consumption["Lights_Consume"]:
		total += 1
	total += energia_consumption["Heater"]
	total += energia_consumption["Especial"]
	energia_consumption["Total"] = total

# --- Lógica interna (única fuente de verdad) ---

func _sincronizar_consumo_con_switches():
	# La ventilación y las luces consumen solo si su switch está activo y hay General
	energia_consumption["Ventilacion"] = energia["Ventilacion"] and energia["General"]
	energia_consumption["Luces"] = energia["Luces"] and energia["General"]
	consumtion()

func _sobrecargado() -> bool:
	return energia_consumption["Total"] > energia_consumption["Max"]

func _recalcular_energia():
	var fusible_saltado := false
	var apagon := false

	_sincronizar_consumo_con_switches()

	# Si General ya está apagado no hay nada que proteger
	if energia["General"] and _sobrecargado():

		# 1. Intentar salvar la situación con un fusible (solo si de verdad basta con apagar la ventilación)
		if _fusible_puede_salvar():
			Items.objects["installed_fuse"] -= 1
			energia["Ventilacion"] = false
			fusible_saltado = true
			_sincronizar_consumo_con_switches()
			_log_energia("fuse breakdown!")

		# 2. Si sigue sobrecargado, apagón general
		if _sobrecargado():
			apagon = true
			if mapa["computer_working"]:
				mapa["computer_failed"] = true
				energia_consumption["Especial"] = 0
			for tipo in energia:
				energia[tipo] = false
			_sincronizar_consumo_con_switches()
			_log_energia("general breakdown!")

	_log_energia("consumption acted: %s" % energia_consumption["Total"])

	# Las señales se mandan al final, cuando el estado ya es coherente
	if fusible_saltado and not apagon:
		Fuse_Breakdown.emit("Ventilacion")
	if apagon:
		Energy_Breakdown.emit()
	if fusible_saltado or apagon:
		energia_actualizada.emit()
	consumption_act.emit()

func _fusible_puede_salvar() -> bool:
	return Items.objects["installed_fuse"] > 0 \
		and energia["Ventilacion"] \
		and energia_consumption["Ventilacion"] \
		and energia_consumption["Total"] - 1 <= energia_consumption["Max"]

##---Señales Noche---#

signal Energy_Breakdown # Se manda cuando salta la luz (apagón general)
signal Fuse_Breakdown(nombre: String) # Se manda cuando un fusible salta y apaga un solo switch
signal act_ai_state # Se manda cuando se actualiza la IA de los animatronicos. Normalmente cada hora
signal energia_actualizada # Se manda cuando cambias un switch
signal consumption_act # se manda cuando cambia consumption

##---Variables Minigame---#

var m_entering := true

var just_death_min := "none" #none, kbonnie, kchica, kfreddy, kfoxy. sbonnie...

#---Funciones Minigame---#

func minigame_starts():
	
	if debug["game_state"]["override"]: # esto es lo unico de debug que tengo que manejar aqui
		if debug["game_state"]["force_enter"]:
			m_entering = true
		elif debug["game_state"]["force_exit"]:
			m_entering = false
	
	if m_entering:
		if just_death_min == "none":
			mapa["safe_opened_by_animatronic"] = false
			mapa["door_office_open"] = false
			mapa["computer_on"] = false
			mapa["computer_working"] = false
			if noche == 5:
				randomize_safe_code()
		mapa["computer_failed"] = false # A partir de aqui se ejecuta siempre al entrar
	
	else:
		if mapa["door_office_open"] and not mapa["safe_open"]:
			mapa["safe_opened_by_animatronic"] = true


##---Debug---#

##Variables

var debug :={
	"debug_mode": false,
	"prevent_save": false,
	"cheats": {
		"auto_items": false,
		"invencibility": false,
		"instawin": false,
		"timeless": false,
		"ultra_agresive": false,
		"infinite_light": false,
		"lights_consume": false,
		"animatronic_map": false,
		"see_light_batery": false,
		"see_insanity": false,
		"see_time_always": false,
		"tick_count": false,
		"max_consumption": 3,
		"tick_rate": 5,
		"night_duration": 5,
	},
	"game_state": {
		"override": false,
		"night": 1,
		"force_enter": false,
		"force_exit": false,
		"force_combination": false,
		"combination": [0,0,0,0,0],
		"mapa": mapa.duplicate(true),
		"inventario": inventario.duplicate(true),
		"dm": dm.duplicate(true),
		"map_items": map_items.duplicate(true),
	},
}

@onready var idle_debug := debug.duplicate(true)

##Funciones

func reset_debug():
	debug = idle_debug.duplicate(true)
	leer_progreso()
	leer_partida()
	eliminar_debug_partida()

#func _input(event: InputEvent) -> void:
	#push_warning("i -> inventario")
	#if event.is_action_pressed("Inventario"):
		#print(Global.inventario)
		#print(Global.mapa)
		#print(Global.dm)

##Warnings

func _ready():
	push_warning("Beware of current state: \n", 
	"Password known active by defaul \n",
	"Chica dm hard coded \n",
	"Chica dm speed and/or instant cutscene \n",
	"I to go to death minigame \n",
	#"Custom position on minigame might be active \n",
	)
