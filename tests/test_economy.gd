extends "res://tests/support.gd"
## Money, prices, shops and trades: every trade happens whole or not at all.

const SEED_SHOP := preload("res://resources/economy/seed_shop.tres")
const STORE := preload("res://resources/economy/general_store.tres")

var wallet: Wallet


func _play() -> void:
	wallet = session.wallet
	_check_wallet()
	_check_prices()
	await _open("res://scenes/levels/seed_shop_interior.tscn")
	_check_buying()
	_check_selling()
	_check_stock()
	_check_seasons()
	await _check_window()
	await _check_merchants()
	await _check_saving()


func _set_money(amount: int) -> void:
	wallet.load_state(amount)


func _empty_bag() -> void:
	inventory.bag.load_data([], session.item_catalog)


# Everything a trade may change, to compare before and after.
func _all() -> Array:
	return [wallet.balance, inventory.bag.to_data(), session.shops.save_state()]


func _check_wallet() -> void:
	var changes := []
	var listen := func(balance: int, difference: int) -> void: changes.append([balance, difference])
	_check(wallet.balance == wallet.currency.initial_balance, "a new game starts with the configured balance")
	wallet.changed.connect(listen)
	_set_money(10)
	changes.clear()
	_check(not wallet.debit(11) and not wallet.debit(0) and not wallet.debit(-5) and not wallet.credit(0) and not wallet.credit(-5) and wallet.balance == 10 and changes.is_empty(), "invalid amounts change nothing")
	_check(wallet.debit(10) and wallet.balance == 0 and not wallet.debit(1), "the balance never goes below zero")
	_check(wallet.credit(7) and changes == [[0, -10], [7, 7]], "each change is announced with its difference")
	_check(not wallet.credit(wallet.currency.maximum_balance) and wallet.balance == 7, "the balance never passes the maximum")
	wallet.changed.disconnect(listen)
	for saved: Variant in [null, "x", {}]:
		wallet.load_state(saved)
		_check(wallet.balance == wallet.currency.initial_balance, "a save without a balance gets the initial one")
	wallet.load_state(-40.0)
	_check(wallet.balance == 0, "a negative saved balance is not accepted")


func _check_prices() -> void:
	var sold := []
	for shop: ShopData in [SEED_SHOP, STORE]:
		for item in shop.sells:
			_check(item.buy_price > 0, "%s has a purchase price" % item.id)
			sold.append(item)
	for item: ItemData in session.item_catalog.items:
		_check(item.buy_price == 0 or item.sell_price < item.buy_price, "%s gives no profit when resold" % item.id)
	for crop: CropData in (load("res://resources/crops/crop_catalog.tres") as CropCatalog).crops:
		var seeds := sold.filter(func(item: ItemData) -> bool: return item is SeedData and item.crop == crop)
		_check(seeds.size() == 1, "%s seeds are for sale" % crop.id)
		var harvests := 1 if crop.regrow_days == 0 else 1 + floori(float(session.clock.settings.days_per_season - 1 - crop.days_to_mature) / crop.regrow_days)
		_check(STORE.buys_item(crop.product) and crop.product.sell_price * crop.product_quantity * harvests > seeds[0].buy_price, "%s pays for its seed within a season" % crop.id)


func _check_buying() -> void:
	_empty_bag()
	var trade := Trade.new(SEED_SHOP, inventory.bag, session)
	var potato := _item(&"potato_seeds")
	_set_money(potato.buy_price * 3)
	_check(trade.most_to_buy(potato) == 3, "the most one can buy follows the balance")
	var before := _all()
	_check(trade.buy(potato, 4) == Trade.NO_MONEY and _all() == before, "too expensive: nothing changes")
	_check(trade.buy(potato, 0) != "" and trade.buy(potato, -2) != "" and trade.buy(null, 1) != "" and trade.buy(_item(&"wood"), 1) == Trade.NOT_FOR_SALE and _all() == before, "invalid requests change nothing")
	_check(trade.buy(potato, 3) == "" and wallet.balance == 0 and inventory.bag.count_of(&"potato_seeds") == 3, "a purchase takes the money and delivers the seeds")
	_set_money(10000)
	for index in inventory.bag.capacity:
		if inventory.bag.stack_at(index) == null:
			inventory.bag._set_slot(index, _item(&"stone"), 99)
	before = _all()
	_check(trade.buy(_item(&"onion_seeds"), 1) == Trade.NO_ROOM and _all() == before, "no room: nothing changes")
	_check(trade.buy(potato, 97) == Trade.NO_ROOM and _all() == before, "a purchase that fits only in part is refused whole")
	_check(trade.buy(potato, 96) == "" and inventory.bag.count_of(&"potato_seeds") == 99, "what completes a stack fits")


func _check_selling() -> void:
	_empty_bag()
	_set_money(0)
	inventory.bag.add(_item(&"potato"), 120)
	inventory.bag.add(_item(&"hoe"), 1)
	inventory.bag.add(_item(&"chair"), 1)
	var trade := Trade.new(STORE, inventory.bag, session)
	_check(trade.wanted_items().size() == 1 and trade.wanted_items()[0] == _item(&"potato"), "tools and furniture are not wanted, and an item shows once")
	var before := _all()
	_check(trade.sell(_item(&"potato"), 121) == Trade.NOT_ENOUGH and trade.sell(_item(&"hoe"), 1) == Trade.NOT_WANTED and trade.sell(_item(&"potato"), -1) != "" and _all() == before, "one cannot sell more than one has, nor what is not wanted")
	_check(trade.sell(_item(&"potato"), 110) == "" and inventory.bag.count_of(&"potato") == 10 and wallet.balance == 110 * _item(&"potato").sell_price, "a sale spans stacks and pays for each unit")
	_check(Trade.new(SEED_SHOP, inventory.bag, session).sell(_item(&"potato"), 1) == Trade.NOT_WANTED, "the seed shop buys nothing")
	_set_money(wallet.currency.maximum_balance)
	before = _all()
	_check(trade.sell(_item(&"potato"), 1) == Trade.WALLET_FULL and _all() == before, "a full wallet keeps the item")


func _check_stock() -> void:
	_empty_bag()
	_set_money(100000)
	var wood := _item(&"wood")
	var limit: int = STORE.daily_stock[wood]
	var trade := Trade.new(STORE, inventory.bag, session)
	_check(trade.stock_left(wood) == limit and Trade.new(SEED_SHOP, inventory.bag, session).stock_left(_item(&"potato_seeds")) == -1, "stock is limited only where the shop says so")
	_check(trade.buy(wood, limit - 1) == "" and trade.stock_left(wood) == 1 and trade.most_to_buy(wood) == 1, "buying lowers today's stock")
	_check(trade.buy(wood, 2) != "" and trade.buy(wood, 1) == "" and trade.buy(wood, 1) == Trade.SOLD_OUT, "the stock runs out")
	_check(Trade.new(STORE, inventory.bag, session).stock_left(wood) == 0, "coming back the same day does not refill it")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(session.shops.save_state()))
	session.shops.load_state({})
	session.shops.load_state(saved)
	_check(trade.stock_left(wood) == 0, "today's sales survive a save")
	clock.day += 1
	_check(trade.stock_left(wood) == limit, "the stock is back the next day")
	clock.day -= 1
	session.shops.load_state({"seed_shop": "damaged", "general_store": {"day": 1}})
	_check(trade.stock_left(wood) == limit, "a damaged record is ignored")


func _check_seasons() -> void:
	_empty_bag()
	_set_money(1000)
	var crop := (_item(&"onion_seeds") as SeedData).crop.duplicate() as CropData
	crop.seasons = [&"summer"]
	var seeds := _item(&"onion_seeds").duplicate() as SeedData
	seeds.crop = crop
	var shop := SEED_SHOP.duplicate() as ShopData
	shop.sells = [seeds]
	_check(clock.season().id == &"spring" and Trade.new(shop, inventory.bag, session).buy(seeds, 1) == Trade.OUT_OF_SEASON and wallet.balance == 1000, "seeds are not sold outside their season")
	clock.day += clock.settings.days_per_season
	_check(Trade.new(shop, inventory.bag, session).buy(seeds, 1) == "", "they are when it comes")
	clock.day -= clock.settings.days_per_season


func _check_window() -> void:
	_empty_bag()
	_set_money(25)
	session.shops.load_state({})
	hud.open_shop(SEED_SHOP)
	await _wait(2)
	var shop := hud.shop
	var confirm := shop.get_node("%ShopConfirm") as Button
	_check((shop.get_node("Panel") as Control).scale == Vector2.ONE, "the shop opens at full size")
	_check(shop.visible and player.controls_locked and clock.is_paused() and not (shop.get_node("%SellTab") as Button).visible, "an open shop holds the player and the clock")
	_check(shop.get_node("%ShopItems").get_child_count() == 3 and "5 dias" in shop.get_node("%ShopItemFacts").text and "todas as estações" in shop.get_node("%ShopItemFacts").text, "seeds show growth and season")
	(shop.get_node("%ShopItems/StrawberrySeeds") as Button).pressed.emit()
	_check("a cada 3 dias" in shop.get_node("%ShopItemFacts").text and confirm.disabled and shop.get_node("%ShopMessage").text == Trade.NO_MONEY, "recurring harvests are shown, and why it cannot be bought")
	(shop.get_node("%ShopItems/PotatoSeeds") as Button).pressed.emit()
	(shop.get_node("%ShopMost") as Button).pressed.emit()
	_check(shop.get_node("%ShopAmount").text == "2" and not confirm.disabled, "the most button follows the balance")
	(shop.get_node("%ShopMore") as Button).pressed.emit()
	_check(shop.get_node("%ShopAmount").text == "2", "the quantity never passes what is possible")
	confirm.pressed.emit()
	_check(wallet.balance == 5 and inventory.bag.count_of(&"potato_seeds") == 2 and shop.get_node("%ShopBalance").text == "5" and hud.status.get_node("%Money").text == "5" and "Comprado" in shop.get_node("%ShopMessage").text, "the trade updates money, bag and both balances")
	confirm.pressed.emit()
	_check(wallet.balance == 5, "a second confirmation without money does nothing")
	await _press(KEY_E)
	_check(shop.visible and not hud.is_open(), "the inventory does not open over the shop")
	await _press(KEY_ESCAPE)
	_check(not shop.visible and not player.controls_locked and not clock.is_paused(), "Esc closes the shop and frees the player")
	hud.open_shop(STORE)
	(shop.get_node("%SellTab") as Button).pressed.emit()
	_check(shop.get_node("%ShopEmpty").visible and not shop.get_node("%ShopDetails").visible, "with nothing to sell the window says so")
	inventory.bag.add(_item(&"wood"), 5)
	(shop.get_node("%SellTab") as Button).pressed.emit()
	(shop.get_node("%ShopMost") as Button).pressed.emit()
	confirm.pressed.emit()
	_check(wallet.balance == 5 + 5 * _item(&"wood").sell_price and inventory.bag.count_of(&"wood") == 0 and shop.get_node("%ShopEmpty").visible, "selling the last item empties the list")
	for scale: float in [0.5, 1.0, 1.5]:
		settings.interface.set_percent(InterfaceSettings.Part.MENU, roundi(scale * 100))
		await _wait(3)
		_check(Rect2(Vector2.ZERO, root.size).encloses((shop.get_node("Panel") as Control).get_global_rect()), "the shop fits the screen at %d%%" % (scale * 100))
	settings.interface.restore_defaults()
	shop.close()


func _check_merchants() -> void:
	for place: Array in [["seed_shop_interior", "SeedMerchant"], ["general_store_interior", "GeneralMerchant"]]:
		await _open("res://scenes/levels/%s.tscn" % place[0])
		var npc := current_scene.get_node("Furniture/" + place[1]) as Npc
		await _stand(Vector2(192, 170), UP)
		await _interact_at(npc.position + Vector2(0, -14))
		_check(not hud.dialogue.visible, "the merchant does not answer from the door")
		await _stand(Vector2(192, 128), UP)
		await _interact_at(npc.position + Vector2(0, -14))
		_check(hud.dialogue.visible and hud.dialogue.get_node("%SpeakerName").text == npc.data.display_name and player.controls_locked, "%s answers over the counter" % place[1])
		await _press(KEY_ESCAPE)
		_check(not hud.dialogue.visible and not player.controls_locked, "Esc ends the conversation")
		await _interact_at(npc.position + Vector2(0, -14))
		for _i in npc.data.lines.size():
			await _press(KEY_ENTER)
		_check(hud.shop.visible and not hud.dialogue.visible and player.controls_locked and hud.shop.get_node("%ShopTitle").text == npc.data.services[0].shop.display_name, "the last page opens the shop")
		hud.shop.close()
		_check(not player.controls_locked, "and closing it frees the player")


func _check_saving() -> void:
	await _launch()
	_set_money(123)
	Trade.new(STORE, inventory.bag, session).buy(_item(&"stone"), 4)
	var left: int = 123 - 4 * _item(&"stone").buy_price
	session.end_day(player)
	while session.is_ending_day() or worlds.is_changing_map():
		await process_frame
	wallet.load_state(0)
	await _launch()
	_check(wallet.balance == left and inventory.bag.count_of(&"stone") == 4, "the balance and the goods come back together")
	var file := SaveFile.new(session.save_path)
	var data: Dictionary = file.read().data
	data.erase("money")
	data.erase("shops")
	file.write(data)
	await _launch()
	_check(wallet.balance == wallet.currency.initial_balance and inventory.bag.count_of(&"stone") == 4, "a save from before the economy opens with the initial balance")
