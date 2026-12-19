extends Node

const DELIVERY_AREA_SCENE: PackedScene = preload("res://objects/staticPrefabs/delivery_area.tscn")
const POLICE_CAMERA_SCENE: PackedScene = preload("res://objects/policeCamera/police_camera.tscn")

const DELIVERY_CANDIDATE_GROUP := "deliveryAreaCandidate"
const DELIVERY_PARENT_GROUP := "deliveryAreasGroup"
const CAMERA_CANDIDATE_GROUP := "cameraCandidate"
const CAMERA_PARENT_GROUP := "camerasGroup"

const MAP_PERIOD_SECONDS: int = 20 * 60  # 20 minut

@export_group("Delivery areas")
@export var delivery_count: int = 6
@export var delivery_min_distance: float = 500.0

@export_group("Police cameras")
@export var camera_count: int = 16
@export var camera_min_distance: float = 300.0

@export_group("")
## Ilu kandydatów losujemy na każdy obiekt. Więcej = bardziej równomiernie
@export var samples_per_object: int = 10

## Numer aktualnego przedziału czasu (ziarno mapy)
var map_index: int = -1

var _rng := RandomNumberGenerator.new()
var _spawned: Array[Node] = []


func _process(_delta: float) -> void:
	# Gdy zacznie się nowy przedział, wygeneruj nową mapę
	if _get_current_map_index() != map_index:
		generate()


func get_seed(name):
	return hash(name + "_%d" % map_index)


func generate() -> void:
	map_index = _get_current_map_index()
	_clear_spawned()

	# Osobne ziarno dla stref i kamer, żeby zmiana jednych nie zmieniała drugich
	_rng.seed = hash("areas_%d" % map_index)
	_spawned.append_array(_spawn_scattered(
		DELIVERY_AREA_SCENE, DELIVERY_CANDIDATE_GROUP, DELIVERY_PARENT_GROUP,
		delivery_count, delivery_min_distance,
		func(area): area.active = true))

	_rng.seed = hash("cameras_%d" % map_index)
	_spawned.append_array(_spawn_scattered(
		POLICE_CAMERA_SCENE, CAMERA_CANDIDATE_GROUP, CAMERA_PARENT_GROUP,
		camera_count, camera_min_distance))


## Numer przedziału: czas Unix / 20 min, zaokrąglony w dół
func _get_current_map_index() -> int:
	return int(floor(Time.get_unix_time_from_system() / MAP_PERIOD_SECONDS))


## Ile sekund zostało do końca aktualnego przedziału
func get_time_left() -> float:
	return MAP_PERIOD_SECONDS - fmod(Time.get_unix_time_from_system(), MAP_PERIOD_SECONDS)


## To samo w formacie "MM:SS", np. do UI
func get_time_left_text() -> String:
	var total: int = int(ceil(get_time_left()))
	return "%02d:%02d" % [total / 60, total % 60]


func _clear_spawned() -> void:
	for node in _spawned:
		if is_instance_valid(node):
			node.queue_free()
	_spawned.clear()


## Rozmieszcza `count` instancji sceny na markerach z grupy kandydatów,
## zachowując minimalną odległość i równomierny rozkład.
## `setup` (opcjonalne) jest wywoływane na każdej instancji przed dodaniem do drzewa.
func _spawn_scattered(scene: PackedScene, candidate_group: String, parent_group: String,
		count: int, min_distance: float, setup: Callable = Callable()) -> Array[Node]:
	var result: Array[Node] = []
	var candidates: Array[Node] = get_tree().get_nodes_in_group(candidate_group)
	var par: Node = get_tree().get_first_node_in_group(parent_group)

	if par == null:
		push_error("Nie znaleziono węzła w grupie '%s'" % parent_group)
		return result

	# Stała kolejność kandydatów, żeby to samo ziarno dawało ten sam wynik
	candidates.sort_custom(func(a, b): return str(a.get_path()) < str(b.get_path()))

	var chosen: Array[Vector2] = []
	var min_dist_sq: float = min_distance * min_distance

	for i in range(count):
		# Kandydaci wystarczająco daleko od wszystkich już postawionych obiektów
		var valid := candidates.filter(func(c):
			return _min_dist_sq_to(c.global_position, chosen) >= min_dist_sq)

		if valid.is_empty():
			push_warning("'%s': rozmieszczono tylko %d z %d – zmniejsz min_distance"
				% [candidate_group, i, count])
			break

		# Wylosuj kilku dozwolonych kandydatów i wybierz najdalszego od reszty
		var best = null
		var best_score: float = -1.0
		for s in range(mini(samples_per_object, valid.size())):
			var c = valid[_rng.randi_range(0, valid.size() - 1)]
			var score: float = _min_dist_sq_to(c.global_position, chosen)
			if score > best_score:
				best_score = score
				best = c

		chosen.append(best.global_position)

		var instance = scene.instantiate()
		if setup.is_valid():
			setup.call(instance)
		par.add_child(instance)
		instance.global_position = best.global_position
		instance.global_rotation = best.global_rotation
		result.append(instance)

	return result


## Kwadrat odległości od pos do najbliższego punktu z listy (INF, gdy lista pusta)
func _min_dist_sq_to(pos: Vector2, points: Array[Vector2]) -> float:
	var result: float = INF
	for p in points:
		result = minf(result, pos.distance_squared_to(p))
	return result
