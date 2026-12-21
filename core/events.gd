extends Node
## globalne sygnaly, tylko gdy nadawca i odbiorca sa w roznych galeziach drzewa
## sprawy dziecko -> rodzic robimy zwyklym sygnalem na wezle

enum FAIL_REASON {
	PENALTIES,
	TIMEOUT,
	DESTROYED
}

@warning_ignore("unused_signal")
signal level_failed(reason: FAIL_REASON)

@warning_ignore("unused_signal")
signal time_left_incremented

@warning_ignore("unused_signal")
signal disable_phone

@warning_ignore("unused_signal")
signal enable_phone

@warning_ignore("unused_signal")
signal tablet_finished

@warning_ignore("unused_signal")
signal level_completed

@warning_ignore("unused_signal")
signal attention_span_depleted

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
