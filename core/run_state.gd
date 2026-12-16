extends Node
## liczby, ktore przezywaja zmiane sceny: hp, monety, punkty, cokolwiek gra potrzebuje
## klucz to stala StringName, np. ActionKeys.COINS, nigdy tekst wpisany z reki
## nowa gra czysci wszystko, retry wraca do stanu z wejscia w poziom

## kazda zmiana wartosci, takze po reset() i restore_level_start()
signal value_changed(key: StringName, value: int)

var _values: Dictionary[StringName, int] = {}
var _level_start: Dictionary[StringName, int] = {}


## nowa gra od zera, wola Game.start_game()
func reset() -> void:
	var old_keys := _values.keys()
	_values.clear()
	_level_start.clear()
	_emit_all(old_keys)


## wola Game przy wejsciu w poziom
func remember_level_start() -> void:
	_level_start = _values.duplicate()


## wola Game przy restarcie poziomu
func restore_level_start() -> void:
	var old_keys := _values.keys()
	_values = _level_start.duplicate()
	_emit_all(old_keys + _values.keys())


## wartosc, ktorej jeszcze nikt nie ustawil, to default_value
func get_value(key: StringName, default_value: int = 0) -> int:
	return _values.get(key, default_value)


func has_value(key: StringName) -> bool:
	return _values.has(key)


func set_value(key: StringName, value: int) -> void:
	_values[key] = value
	value_changed.emit(key, value)


func add_value(key: StringName, amount: int) -> void:
	set_value(key, get_value(key) + amount)


func _emit_all(keys: Array) -> void:
	for key: StringName in keys:
		value_changed.emit(key, get_value(key))
