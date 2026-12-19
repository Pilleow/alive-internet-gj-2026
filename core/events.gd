extends Node
## globalne sygnaly, tylko gdy nadawca i odbiorca sa w roznych galeziach drzewa
## sprawy dziecko -> rodzic robimy zwyklym sygnalem na wezle

# warning_ignore bo godot nie widzi, ze emituja inne skrypty

## przegrana w poziomie (np. smierc gracza), slucha Game: ekran przegranej
@warning_ignore("unused_signal")
signal level_failed

## poziom ukonczony (np. LevelExit), slucha Game: nastepny poziom
@warning_ignore("unused_signal")
signal level_completed

## trzesienie ekranu, slucha kamera, jesli gra jakas ma
## strength to max przesuniecie w pikselach
@warning_ignore("unused_signal")
signal shake_requested(strength: float)

@warning_ignore("unused_signal")
signal police_penalizes_player

@warning_ignore("unused_signal")
signal camera_sees_player

@warning_ignore("unused_signal")
signal delivery_completed

@warning_ignore("unused_signal")
signal phone_show

@warning_ignore("unused_signal")
signal phone_hide

@warning_ignore("unused_signal")
signal car_damaged(amount: float)

@warning_ignore("unused_signal")
signal car_hp_changed(current: float, max_val: float)

@warning_ignore("unused_signal")
signal score_updated

@warning_ignore("unused_signal")
signal map_updated
