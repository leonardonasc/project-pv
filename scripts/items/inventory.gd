extends RefCounted
class_name Inventory
## Slots de itens e as operações sobre eles. Não conhece interface nem jogador,
## então serve igualmente para mochila, baú ou loja.

signal slot_changed(index: int)
## Itens novos entraram por add(), e não por arrastar ou carregar.
signal items_added(item: ItemData, quantity: int)

var capacity: int:
	get:
		return _slots.size()

var _slots: Array[ItemStack] = []


func _init(slot_count: int) -> void:
	_slots.resize(maxi(slot_count, 0))


## Pilha do slot, ou null se vazio. Trate como somente leitura.
func stack_at(index: int) -> ItemStack:
	return _slots[index] if _is_slot(index) else null


func count_of(id: StringName) -> int:
	var total := 0
	for stack in _slots:
		if stack != null and stack.item.id == id:
			total += stack.quantity
	return total


func first_empty() -> int:
	return _slots.find(null)


func can_add(item: ItemData, quantity: int) -> bool:
	if item == null or quantity <= 0:
		return false
	var space := 0
	for stack in _slots:
		if stack == null:
			space += item.max_stack
		elif stack.item.id == item.id:
			space += item.max_stack - stack.quantity
	return space >= quantity


## Completa pilhas existentes e depois ocupa slots vazios. Devolve o que não coube.
func add(item: ItemData, quantity: int) -> int:
	if item == null or quantity <= 0:
		return maxi(quantity, 0)
	var left := quantity
	for index in _slots.size():
		var stack := _slots[index]
		if left > 0 and stack != null and stack.item.id == item.id and stack.quantity < item.max_stack:
			var moved := mini(left, item.max_stack - stack.quantity)
			left -= moved
			_set_slot(index, item, stack.quantity + moved)
	for index in _slots.size():
		if left > 0 and _slots[index] == null:
			var moved := mini(left, item.max_stack)
			left -= moved
			_set_slot(index, item, moved)
	if left < quantity:
		items_added.emit(item, quantity - left)
	return left


## Remove a quantidade pedida ou nada, se não houver o bastante.
func remove(id: StringName, quantity: int) -> bool:
	if quantity <= 0 or count_of(id) < quantity:
		return false
	var left := quantity
	for index in range(_slots.size() - 1, -1, -1):
		var stack := _slots[index]
		if left > 0 and stack != null and stack.item.id == id:
			var taken := mini(left, stack.quantity)
			left -= taken
			_set_slot(index, stack.item, stack.quantity - taken)
	return true


## Move itens para outro slot, deste ou de outro inventário. Slot vazio recebe,
## item igual empilha e item diferente troca de lugar (só com a pilha inteira).
## quantity negativa significa a pilha inteira. Devolve se algo mudou.
func move(from: int, to: int, quantity := -1, destination: Inventory = self) -> bool:
	var source := stack_at(from)
	if source == null or not destination._is_slot(to) or (destination == self and from == to):
		return false
	var amount := source.quantity if quantity < 0 else quantity
	if amount == 0 or amount > source.quantity:
		return false
	var item := source.item
	var target := destination.stack_at(to)
	if target != null and target.item.id != item.id:
		if amount < source.quantity:
			return false
		_set_slot(from, target.item, target.quantity)
		destination._set_slot(to, item, amount)
		return true
	var already_there := target.quantity if target != null else 0
	var moved := mini(amount, item.max_stack - already_there)
	if moved <= 0:
		return false
	_set_slot(from, item, source.quantity - moved)
	destination._set_slot(to, item, already_there + moved)
	return true


## Separa metade da pilha no primeiro slot vazio.
func split(index: int) -> bool:
	var stack := stack_at(index)
	var empty := first_empty()
	if stack == null or stack.quantity < 2 or empty == -1:
		return false
	@warning_ignore("integer_division")
	return move(index, empty, stack.quantity / 2)


## Muda a capacidade. Recusa reduzir se algum slot removido tiver itens.
func resize(slot_count: int) -> bool:
	if slot_count < 0:
		return false
	for index in range(slot_count, _slots.size()):
		if _slots[index] != null:
			return false
	_slots.resize(slot_count)
	return true


## Conteúdo em tipos simples, compatível com JSON.
func to_data() -> Array:
	return _slots.map(func(stack: ItemStack) -> Variant:
		return null if stack == null else {"id": String(stack.item.id), "quantity": stack.quantity})


## Substitui o conteúdo pelo de to_data(). Itens desconhecidos são ignorados com
## aviso, para que um save antigo não impeça o jogo de abrir.
func load_data(data: Array, catalog: ItemCatalog) -> void:
	for index in _slots.size():
		_slots[index] = null
		var entry: Variant = data[index] if index < data.size() else null
		if entry is Dictionary:
			var item := catalog.find(StringName(entry.get("id", "")))
			if item == null:
				push_warning("Item desconhecido ignorado: %s" % entry.get("id", ""))
			else:
				_slots[index] = ItemStack.new(item, clampi(int(entry.get("quantity", 1)), 1, item.max_stack))
		slot_changed.emit(index)


func _is_slot(index: int) -> bool:
	return index >= 0 and index < _slots.size()


func _set_slot(index: int, item: ItemData, quantity: int) -> void:
	_slots[index] = ItemStack.new(item, quantity) if quantity > 0 else null
	slot_changed.emit(index)
