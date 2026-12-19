extends Node

var value: float = 100.0
var max_attention_span := 100.0
var min_attention_span := 0.0

func add(v: float):
	value = min(max_attention_span, max(min_attention_span, value + v))

func substract(v: float):
	value = min(max_attention_span, max(min_attention_span, value - v))
	if value <= min_attention_span:
		Events.attention_span_depleted.emit()

func set_to(v: float):
	value = min(max_attention_span, max(min_attention_span, v))

func set_max():
	set_to(max_attention_span)
