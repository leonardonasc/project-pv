extends ModalWindow
class_name DialogueBox
## Conversa com um personagem, uma página por vez. Na última aparecem os serviços dele.

const FAREWELL := "Até logo"

var _data: NpcData
var _page := 0
var _on_closed := Callable()

@onready var _name: Label = %SpeakerName
@onready var _text: Label = %SpeakerText
@onready var _answers: HBoxContainer = %Answers
@onready var _frame: Control = %SpeakerFrame
@onready var _picture: TextureRect = %SpeakerPicture


func talk(data: NpcData, on_closed := Callable()) -> void:
	_data = data
	_page = 0
	_on_closed = on_closed
	_name.text = data.display_name
	_picture.texture = _portrait(data)
	_frame.visible = _picture.texture != null
	_set_open(true)
	_show_page()


# O personagem de frente, do primeiro quadro da folha dele.
func _portrait(data: NpcData) -> Texture2D:
	if data.idle_sheet == null:
		return null
	var part := AtlasTexture.new()
	part.atlas = data.idle_sheet
	part.region = Rect2(Vector2.ZERO, data.frame_size)
	return part


func close() -> void:
	if not visible:
		return
	super.close()
	if _on_closed.is_valid():
		_on_closed.call()


func _show_page() -> void:
	_text.text = _data.lines[_page] if _page < _data.lines.size() else ""
	for old in _answers.get_children():
		_answers.remove_child(old)
		old.queue_free()
	if _page < _data.lines.size() - 1:
		_add_answer("Continuar", _advance)
	else:
		for service in _data.services:
			_add_answer(service.label, _use.bind(service))
		_add_answer(FAREWELL, close)
	(_answers.get_child(0) as Button).grab_focus()


func _advance() -> void:
	_page += 1
	_show_page()


func _use(service: NpcService) -> void:
	close()
	service.open(_player)


func _add_answer(text: String, chosen: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.x = 150
	button.pressed.connect(chosen)
	_answers.add_child(button)
