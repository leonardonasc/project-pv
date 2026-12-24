extends PanelContainer
class_name StatusPanel
## Céu, tempo, hora, dia e dinheiro no canto da tela.

const GAIN := Color("2a5218")
const LOSS := Color("8c1f2b")
const CHANGE_TIME := 1.6

@onready var _date: Label = %Date
@onready var _time: Label = %Time
@onready var _sky: SkyClock = %Sky
@onready var _coin: CoinIcon = %Coin
@onready var _money: Label = %Money
@onready var _money_change: Label = %MoneyChange
@onready var _coin_sound: AudioStreamPlayer = %CoinSound
@onready var _wallet: Wallet = get_node("/root/GameSession").wallet
@onready var _clock: GameClock = get_node("/root/GameSession").clock
@onready var _weather: Weather = get_node("/root/GameSession").weather

var _money_tween: Tween


func _ready() -> void:
	_clock.time_changed.connect(_show_time)
	_clock.day_changed.connect(_show_date.unbind(1))
	_weather.changed.connect(_show_weather.unbind(1))
	_show_weather()
	_show_time(int(_clock.minutes))
	_coin.show_currency(_wallet.currency)
	_money_change.modulate.a = 0.0
	_wallet.changed.connect(_show_money)
	_show_money(_wallet.balance, 0)


func _show_money(balance: int, difference: int) -> void:
	_money.text = str(balance)
	if difference == 0:
		return
	_coin_sound.play()
	_coin.spin()
	_money_change.text = "%+d" % difference
	_money_change.add_theme_color_override("font_color", GAIN if difference > 0 else LOSS)
	_money_change.modulate.a = 1.0
	if _money_tween != null:
		_money_tween.kill()
	_money_tween = create_tween()
	_money_tween.tween_interval(CHANGE_TIME)
	_money_tween.tween_property(_money_change, "modulate:a", 0.0, 0.3)


func _show_weather() -> void:
	_sky.overcast = _weather.kind != Weather.Kind.CLEAR


func _show_date() -> void:
	_date.text = "%s, dia %d" % [_clock.season().display_name, _clock.day_of_season()]


# De dez em dez minutos, para o número não distrair.
func _show_time(minutes: int) -> void:
	_show_date()
	_sky.show_time(minutes, _clock.settings)
	@warning_ignore("integer_division")
	_time.text = "%02d:%02d" % [minutes / 60 % 24, minutes % 60 / 10 * 10]
