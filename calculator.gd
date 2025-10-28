extends Control

@onready var a_input: LineEdit   = $MarginContainer/VBoxContainer/HBoxContainer/AInput
@onready var b_input: LineEdit   = $MarginContainer/VBoxContainer/HBoxContainer/BInput
@onready var add_btn: Button     = $MarginContainer/VBoxContainer/HBoxContainer2/AddBtn
@onready var sub_btn: Button     = $MarginContainer/VBoxContainer/HBoxContainer2/SubBtn
@onready var mul_btn: Button     = $MarginContainer/VBoxContainer/HBoxContainer2/MulBtn
@onready var div_btn: Button     = $MarginContainer/VBoxContainer/HBoxContainer2/DivBtn
@onready var clear_btn: Button   = $MarginContainer/VBoxContainer/HBoxContainer2/ClearBtn
@onready var result_label: Label = $MarginContainer/VBoxContainer/ResultLabel

func _ready() -> void:
	add_btn.pressed.connect(_on_add_pressed)
	sub_btn.pressed.connect(_on_sub_pressed)
	mul_btn.pressed.connect(_on_mul_pressed)
	div_btn.pressed.connect(_on_div_pressed)
	clear_btn.pressed.connect(_on_clear_pressed)
	result_label.text = "결과: "

func _on_clear_pressed() -> void:
	a_input.text = ""
	b_input.text = ""
	result_label.text = "결과: "

func _on_add_pressed() -> void: _calc("+")
func _on_sub_pressed() -> void: _calc("-")
func _on_mul_pressed() -> void: _calc("*")
func _on_div_pressed() -> void: _calc("/")

func _calc(op: String) -> void:
	var ta := a_input.text.strip_edges()
	var tb := b_input.text.strip_edges()
	if not ta.is_valid_float() or not tb.is_valid_float():
		result_label.text = "결과: 숫자를 입력하세요"
		return

	var a := ta.to_float()
	var b := tb.to_float()
	var r := 0.0
	match op:
		"+": r = a + b
		"-": r = a - b
		"*": r = a * b
		"/":
			if b == 0.0:
				result_label.text = "결과: 0으로 나눌 수 없음"
				return
			r = a / b

	result_label.text = "결과: " + (str(int(r)) if is_equal_approx(r, round(r)) else str(r))
