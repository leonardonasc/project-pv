extends ModalWindow
class_name ShopWindow
## Janela de comércio, a mesma para todas as lojas. Mostra o que Trade permite e pede a
## ele cada troca; não mexe em dinheiro nem na mochila.

signal traded(text: String)

## Quanto um botão desce ao ser apertado, em pixels da interface.
const PRESS_DEPTH := 6.0

var _trade: Trade
var _selling := false
var _item: ItemData
var _quantity := 1

@onready var _title: Label = %ShopTitle
@onready var _balance: Label = %ShopBalance
@onready var _coin: CoinIcon = %ShopCoin
@onready var _buy_tab: Button = %BuyTab
@onready var _sell_tab: Button = %SellTab
@onready var _list: VBoxContainer = %ShopItems
@onready var _details: Control = %ShopDetails
@onready var _empty: Label = %ShopEmpty
@onready var _name: Label = %ShopItemName
@onready var _text: Label = %ShopItemText
@onready var _facts: Label = %ShopItemFacts
@onready var _amount: Label = %ShopAmount
@onready var _confirm: Button = %ShopConfirm
@onready var _message: Label = %ShopMessage


func _ready() -> void:
	super._ready()
	_buy_tab.pressed.connect(_show_side.bind(false))
	_sell_tab.pressed.connect(_show_side.bind(true))
	(%ShopLess as Button).pressed.connect(func() -> void: _set_quantity(_quantity - 1))
	(%ShopMore as Button).pressed.connect(func() -> void: _set_quantity(_quantity + 1))
	(%ShopMost as Button).pressed.connect(func() -> void: _set_quantity(_most()))
	(%ShopClose as Button).pressed.connect(close)
	_confirm.pressed.connect(_trade_now)
	_coin.show_currency(_wallet().currency)


func open(shop: ShopData) -> void:
	_trade = Trade.new(shop, (_player.get_node("Inventory") as PlayerInventory).bag, _session)
	_title.text = shop.display_name
	_buy_tab.visible = not shop.sells.is_empty()
	_sell_tab.visible = not shop.buys.is_empty()
	_set_open(true)
	_show_side(shop.sells.is_empty())


func _wallet() -> Wallet:
	return _session.wallet


func _show_side(selling: bool) -> void:
	_selling = selling
	_buy_tab.button_pressed = not selling
	_sell_tab.button_pressed = selling
	_message.text = ""
	_item = null
	_refresh()


# Refaz a lista e mantém o item escolhido enquanto ele existir nela.
func _refresh() -> void:
	_balance.text = str(_wallet().balance)
	var items := _trade.wanted_items() if _selling else _trade.shop.sells
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	var group := ButtonGroup.new()
	for item in items:
		_list.add_child(_row(item, group))
	_empty.visible = items.is_empty()
	_details.visible = not items.is_empty()
	if items.is_empty():
		_item = null
		(%ShopClose as Button).grab_focus()
		return
	var index := maxi(items.find(_item), 0)
	(_list.get_child(index) as Button).button_pressed = true
	(_list.get_child(index) as Button).grab_focus()
	_choose(items[index])


func _row(item: ItemData, group: ButtonGroup) -> Button:
	var row := Button.new()
	row.name = String(item.id).to_pascal_case()
	row.theme_type_variation = &"RowButton"
	row.toggle_mode = true
	row.button_group = group
	row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.icon = item.icon
	row.expand_icon = true
	row.add_theme_constant_override("icon_max_width", 48)
	row.custom_minimum_size.y = 60
	row.text = item.display_name
	row.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var price := Label.new()
	price.text = str(_price(item))
	price.add_theme_color_override("font_color", _confirm.get_theme_color("font_color"))
	price.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	price.offset_right = -18
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(price)
	# O texto da linha desce com o botão apertado; o preço acompanha.
	var follow := func(pressed: bool) -> void:
		price.offset_top = PRESS_DEPTH if pressed else 0.0
		price.offset_bottom = 0.0 if pressed else -PRESS_DEPTH
	row.toggled.connect(follow)
	follow.call(false)
	row.pressed.connect(_pick.bind(item))
	return row


func _pick(item: ItemData) -> void:
	_message.text = ""
	_choose(item)


func _choose(item: ItemData) -> void:
	if item != _item:
		_quantity = 1
	_item = item
	_name.text = item.display_name
	_text.text = item.description
	_facts.text = "\n".join(_facts_about(item))
	_set_quantity(_quantity)


func _facts_about(item: ItemData) -> PackedStringArray:
	var facts := PackedStringArray()
	if item is SeedData:
		var crop := (item as SeedData).crop
		facts.append("Cresce em %d dias" % crop.days_to_mature)
		facts.append("Colhe de novo a cada %d dias" % crop.regrow_days if crop.regrow_days > 0 else "Colheita única")
		facts.append("Plantio: " + _seasons_of(crop))
	var stock := _trade.stock_left(item)
	if not _selling and stock != -1:
		facts.append("Restam hoje: %d" % stock)
	facts.append("Na mochila: %d" % _owned(item))
	return facts


func _seasons_of(crop: CropData) -> String:
	if crop.seasons.is_empty():
		return "todas as estações"
	var names := PackedStringArray()
	for season in (_session.clock as GameClock).settings.seasons:
		if season.id in crop.seasons:
			names.append(season.display_name)
	return ", ".join(names)


func _set_quantity(value: int) -> void:
	_quantity = clampi(value, 1, maxi(_most(), 1))
	_amount.text = str(_quantity)
	var problem := _problem()
	_confirm.text = "%s por %d" % ["Vender" if _selling else "Comprar", _price(_item) * _quantity]
	_confirm.disabled = not problem.is_empty()
	if not problem.is_empty():
		_message.text = problem


func _trade_now() -> void:
	var item := _item
	var quantity := _quantity
	var problem := _trade.sell(item, quantity) if _selling else _trade.buy(item, quantity)
	if problem.is_empty():
		var text := "%s: %d %s" % ["Vendido" if _selling else "Comprado", quantity, item.display_name]
		_message.text = text
		_quantity = 1
		_refresh()
		if _item == item:
			_message.text = text if _problem().is_empty() else "%s. %s" % [text, _problem()]
			_confirm.grab_focus()
		else:
			_message.text = text
		traded.emit(text)
	else:
		_message.text = problem


func _problem() -> String:
	return _trade.sale_problem(_item, _quantity) if _selling else _trade.purchase_problem(_item, _quantity)


func _most() -> int:
	return _owned(_item) if _selling else _trade.most_to_buy(_item)


func _price(item: ItemData) -> int:
	return item.sell_price if _selling else item.buy_price


func _owned(item: ItemData) -> int:
	return (_player.get_node("Inventory") as PlayerInventory).bag.count_of(item.id)
