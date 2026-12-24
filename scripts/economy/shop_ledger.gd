extends Node
class_name ShopLedger
## Quanto cada loja já vendeu hoje. O estoque volta no dia seguinte, visite-se ou não a
## loja.

@export var clock: GameClock

# loja -> {"day": dia, "sold": {item: quantidade}}
var _sales: Dictionary = {}


## Unidades restantes hoje, ou -1 se o item não acaba.
func stock_left(shop: ShopData, item: ItemData) -> int:
	if not shop.daily_stock.has(item):
		return -1
	return maxi(shop.daily_stock[item] - int(_today(shop).sold.get(String(item.id), 0)), 0)


func record_sale(shop: ShopData, item: ItemData, quantity: int) -> void:
	if shop.daily_stock.has(item):
		var sold: Dictionary = _today(shop).sold
		sold[String(item.id)] = int(sold.get(String(item.id), 0)) + quantity


func save_state() -> Dictionary:
	return _sales.duplicate(true)


func load_state(saved: Dictionary) -> void:
	_sales = {}
	for shop: String in saved:
		var entry: Variant = saved[shop]
		if entry is Dictionary and entry.get("sold") is Dictionary:
			_sales[shop] = {"day": int(entry.get("day", 0)), "sold": entry.sold.duplicate()}


func _today(shop: ShopData) -> Dictionary:
	var entry: Dictionary = _sales.get(String(shop.id), {})
	if entry.get("day") != clock.day:
		entry = {"day": clock.day, "sold": {}}
		_sales[String(shop.id)] = entry
	return entry
