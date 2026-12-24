extends RefCounted
class_name Trade
## Uma visita a uma loja: o que dá para comprar e vender, e a troca em si. Cada troca
## confere tudo antes e só então muda dinheiro, mochila e estoque, de uma vez.

const NO_MONEY := "Dinheiro insuficiente"
const NO_ROOM := "Sem espaço no inventário"
const SOLD_OUT := "Esgotado por hoje"
const NOT_FOR_SALE := "Não está à venda aqui"
const NOT_WANTED := "Esta loja não compra este item"
const NOT_ENOUGH := "Você não tem essa quantidade"
const OUT_OF_SEASON := "Fora da estação de plantio"
const WALLET_FULL := "A carteira está cheia"

var shop: ShopData

var _bag: Inventory
var _wallet: Wallet
var _ledger: ShopLedger
var _season: StringName


func _init(at: ShopData, bag: Inventory, session: Node) -> void:
	shop = at
	_bag = bag
	_wallet = session.wallet
	_ledger = session.shops
	_season = (session.clock as GameClock).season().id


func stock_left(item: ItemData) -> int:
	return _ledger.stock_left(shop, item)


## Motivo para não comprar, ou vazio se a compra pode ser feita.
func purchase_problem(item: ItemData, quantity: int) -> String:
	if item == null or quantity <= 0 or item not in shop.sells or item.buy_price <= 0:
		return NOT_FOR_SALE
	if item is SeedData and not (item as SeedData).crop.grows_in(_season):
		return OUT_OF_SEASON
	var stock := stock_left(item)
	if stock != -1 and quantity > stock:
		return SOLD_OUT if stock == 0 else "Restam só %d hoje" % stock
	if not _wallet.can_debit(item.buy_price * quantity):
		return NO_MONEY
	return "" if _bag.can_add(item, quantity) else NO_ROOM


## Motivo para não vender, ou vazio se a venda pode ser feita.
func sale_problem(item: ItemData, quantity: int) -> String:
	if quantity <= 0 or not shop.buys_item(item):
		return NOT_WANTED
	if _bag.count_of(item.id) < quantity:
		return NOT_ENOUGH
	return "" if _wallet.can_credit(item.sell_price * quantity) else WALLET_FULL


## Compra tudo ou nada. Devolve o motivo da recusa, ou vazio.
func buy(item: ItemData, quantity: int) -> String:
	var problem := purchase_problem(item, quantity)
	if problem.is_empty():
		_wallet.debit(item.buy_price * quantity)
		_bag.add(item, quantity)
		_ledger.record_sale(shop, item, quantity)
	return problem


## Vende tudo ou nada. Devolve o motivo da recusa, ou vazio.
func sell(item: ItemData, quantity: int) -> String:
	var problem := sale_problem(item, quantity)
	if problem.is_empty():
		_bag.remove(item.id, quantity)
		_wallet.credit(item.sell_price * quantity)
	return problem


## Quantos dá para comprar agora, no máximo uma pilha.
func most_to_buy(item: ItemData) -> int:
	var most := mini(item.max_stack, _bag.room_for(item))
	@warning_ignore("integer_division")
	most = mini(most, _wallet.balance / maxi(item.buy_price, 1))
	var stock := stock_left(item)
	return most if stock == -1 else mini(most, stock)


## Itens da mochila que a loja compra, sem repetir.
func wanted_items() -> Array[ItemData]:
	var found: Array[ItemData] = []
	for index in _bag.capacity:
		var stack := _bag.stack_at(index)
		if stack != null and shop.buys_item(stack.item) and stack.item not in found:
			found.append(stack.item)
	return found
