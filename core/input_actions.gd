## nazwy akcji z input mapy, zeby w kodzie nie bylo stringow
## nowa akcja: dodaj w Project Settings > Input Map, potem stala tutaj
class_name InputActions

const MOVE_LEFT := &"move_left"
const MOVE_RIGHT := &"move_right"
const MOVE_UP := &"move_up"
const MOVE_DOWN := &"move_down"

const AIM_LEFT := &"aim_left"
const AIM_RIGHT := &"aim_right"
const AIM_UP := &"aim_up"
const AIM_DOWN := &"aim_down"

const JUMP := &"jump"
const SHOOT := &"shoot"
const INTERACT := &"interact"
const PAUSE := &"pause"

# wbudowane w godota, dopisalismy im A i B z pada
const UI_ACCEPT := &"ui_accept"
const UI_CANCEL := &"ui_cancel"
# wbudowane, juz maja d-pad, galke i strzalki
const UI_UP := &"ui_up"
const UI_DOWN := &"ui_down"
const UI_LEFT := &"ui_left"
const UI_RIGHT := &"ui_right"

const DEBUG_OVERLAY := &"debug_overlay"
const DEBUG_RESTART := &"debug_restart"
const DEBUG_NEXT_LEVEL := &"debug_next_level"
const DEBUG_GOD_MODE := &"debug_god_mode"
