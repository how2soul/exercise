extends Control

var a_input: LineEdit
var b_input: LineEdit
var result_label: Label

func _find(name_in_scene: String, absolute_path: String) -> Node:
	var n := get_node_or_null("%" + name_in_scene)
	if n == null:
		n = get_node_or_null(absolute_path)
	return n

func _ready():
	a_input      = _find("AInput",      "Panel/MarginContainer/VBoxContainer/HBoxContainer/AInput")
	b_input      = _find("BInput",      "Panel/MarginContainer/VBoxContainer/HBoxContainer/BInput")
	result_label = _find("ResultLabel", "Panel/MarginContainer/VBoxContainer/ResultLabel")

	assert(a_input      != null, "AInput 노드를 찾을 수 없습니다.")
	assert(b_input      != null, "BInput 노드를 찾을 수 없습니다.")
	assert(result_label != null, "ResultLabel 노드를 찾을 수 없습니다.")

	_connect_button("AddBtn",  _on_add_pressed)
	_connect_button("SubBtn",  _on_sub_pressed)
	_connect_button("MulBtn",  _on_mul_pressed)
	_connect_button("DivBtn",  _on_div_pressed)
	_connect_button("ClearBtn", _on_clear_pressed)

	result_label.text = ""

func _connect_button(btn_name: String, handler: Callable) -> void:
	var btn: Button = _find(btn_name, "Panel/MarginContainer/VBoxContainer/HBoxContainer2/" + btn_name)
	assert(btn != null, btn_name + " 버튼을 찾을 수 없습니다.")
	btn.pressed.connect(handler)

# ---------- 숫자 파싱/포맷 ----------
func _parse_number(s: String) -> Dictionary:
	s = s.strip_edges().replace(",", "")
	var ok: bool = s != "" and s.is_valid_float()
	var value: float = (s.to_float() if ok else 0.0)
	return {"ok": ok, "value": value, "msg": ("" if ok else "숫자 아님")}

func format_number(value: float) -> String:
	var sign := "-" if value < 0.0 else ""
	value = absf(value)
	var parts := str("%0.2f" % value).split(".")
	var int_part := parts[0]
	var dec_part := parts[1]
	var out := ""
	var count := 0
	for i in range(int_part.length() - 1, -1, -1):
		out = int_part[i] + out
		count += 1
		if count % 3 == 0 and i != 0:
			out = "," + out
	return sign + out + "." + dec_part

func _show_error(msg: String) -> void:
	result_label.text = "[오류] " + msg

# ---------- 계산 ----------
func _calc(op: String) -> void:
	var pa := _parse_number(a_input.text)
	var pb := _parse_number(b_input.text)

	# Dictionary 접근은 대괄호로! + Bool 캐스팅
	if not (pa["ok"] as bool):
		_show_error("A 입력이 잘못되었습니다.")
		return
	if not (pb["ok"] as bool):
		_show_error("B 입력이 잘못되었습니다.")
		return

	# 타입 주석으로 명시
	var a: float = pa["value"] as float
	var b: float = pb["value"] as float
	var r: float = 0.0

	match op:
		"+": r = a + b
		"-": r = a - b
		"*": r = a * b
		"/":
			if b == 0.0:
				_show_error("0으로 나눌 수 없습니다.")
				return
			r = a / b
		_:  _show_error("알 수 없는 연산: " + op); return

	result_label.text = format_number(r)

# ---------- 버튼 핸들러 ----------
func _on_add_pressed() -> void: _calc("+")
func _on_sub_pressed() -> void: _calc("-")
func _on_mul_pressed() -> void: _calc("*")
func _on_div_pressed() -> void: _calc("/")
func _on_clear_pressed() -> void:
	a_input.text = ""
	b_input.text = ""
	result_label.text = ""
