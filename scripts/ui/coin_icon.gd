extends TextureRect
class_name CoinIcon
## A moeda do jogo girando: uma volta, uma pausa. Os quadros ficam lado a lado na folha do
## símbolo definido em CurrencyData.

const FRAME_STEP := 16.0
const FRAMES_PER_SECOND := 14.0
const REST := 2.5

var _picture: AtlasTexture
var _first := 0.0
var _frames := 1
var _time := 0.0


func show_currency(currency: CurrencyData) -> void:
	texture = currency.icon
	var icon := currency.icon as AtlasTexture
	if icon == null:
		return
	_picture = icon.duplicate() as AtlasTexture
	_first = _picture.region.position.x
	_frames = maxi(int(_picture.atlas.get_width() / FRAME_STEP), 1)
	texture = _picture


## Começa uma volta agora.
func spin() -> void:
	_time = 0.0


func frame() -> int:
	var step := int(_time * FRAMES_PER_SECOND)
	return step if step < _frames else 0


func _process(delta: float) -> void:
	if _picture == null:
		return
	_time = fmod(_time + delta, _frames / FRAMES_PER_SECOND + REST)
	_picture.region.position.x = _first + frame() * FRAME_STEP
