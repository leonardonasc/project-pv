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

## Itens que não entram aqui, como um baú dentro de outro.
var refused_items: Array[StringName] = []

var _slots: Array[ItemStack] = []


func _init(slot_count: int) -> void:
	_slots.resize(maxi(slot_count, 0))


## Pilha do slot, ou null se vazio. Trate como somente leitura.
func stack_at(index: int) -> ItemStack:
	return _slots[index] if _is_slot(index) else null


func accepts(item: ItemData) -> bool:
	return item != null and item.id not in refused_items


func count_of(id: StringName) -> int:
	var total := 0
	for stack in _slots:
		if stack != null and stack.item.id == id:
			total += stack.quantity
	return total


## Verdadeiro se há algum item de uma classe, como MapItem.
func has_kind(kind: Script) -> bool:
	return _slots.any(func(stack: ItemStack) -> bool: return stack != null and is_instance_of(stack.item, kind))


func first_empty() -> int:
	return _slots.find(null)


func can_add(item: ItemData, quantity: int) -> bool:
	return quantity > 0 and room_for(item) >= quantity


## Quantas unidades de um item ainda cabem.
func room_for(item: ItemData) -> int:
	if not accepts(item):
		return 0
	var space := 0
	for stack in _slots:
		if stack == null:
			space += item.max_stack
		elif stack.item.id == item.id:
			space += item.max_stack - stack.quantity
	return space


## Completa pilhas existentes e depois ocupa slots vazios. Devolve o que não coube.
## Itens com identidade ganham uma nova para cada unidade que vier sem.
func add(item: ItemData, quantity: int, data := {}, ids := []) -> int:
	if item == null or quantity <= 0:
		return maxi(quantity, 0)
	if not accepts(item):
		return quantity
	var pending := _identified(item, quantity, ids)
	var left := quantity
	for index in _slots.size():
		var stack := _slots[index]
		if left > 0 and stack != null and stack.item.id == item.id and stack.quantity < item.max_stack:
			var moved := mini(left, item.max_stack - stack.quantity)
			left -= moved
			_set_slot(index, item, stack.quantity + moved, stack.data, stack.ids + _cut(pending, moved))
	for index in _slots.size():
		if left > 0 and _slots[index] == null:
			var moved := mini(left, item.max_stack)
			left -= moved
			_set_slot(index, item, moved, data, _cut(pending, moved))
	if left < quantity:
		items_added.emit(item, quantity - left)
	return left


## Verdadeiro se tudo cabe ao mesmo tempo, contando as pilhas que ainda têm lugar.
func can_add_all(stacks: Array[ItemStack]) -> bool:
	var trial := Inventory.new(0)
	trial._slots = _slots.duplicate()
	trial.refused_items = refused_items
	return stacks.all(func(stack: ItemStack) -> bool: return trial.add(stack.item, stack.quantity, stack.data, stack.ids) == 0)


## Guarda todas as pilhas ou nenhuma.
func add_all(stacks: Array[ItemStack]) -> bool:
	if not can_add_all(stacks):
		return false
	for stack in stacks:
		add(stack.item, stack.quantity, stack.data, stack.ids)
	return true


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
			_set_slot(index, stack.item, stack.quantity - taken, stack.data, stack.ids.slice(0, stack.quantity - taken))
	return true


## Tira de um slot a quantidade pedida ou nada, se não houver o bastante.
func take(index: int, quantity: int) -> bool:
	var stack := stack_at(index)
	if stack == null or quantity <= 0 or stack.quantity < quantity:
		return false
	_set_slot(index, stack.item, stack.quantity - quantity, stack.data, stack.ids.slice(0, stack.quantity - quantity))
	return true


## Slot em que está um objeto, ou -1.
func slot_of(id: String) -> int:
	for index in _slots.size():
		if _slots[index] != null and id in _slots[index].ids:
			return index
	return -1


## Tira um objeto pela identidade. Falso se ele não está aqui.
func take_object(id: String) -> bool:
	var index := slot_of(id)
	if index == -1:
		return false
	var stack := _slots[index]
	_set_slot(index, stack.item, stack.quantity - 1, stack.data, stack.ids.filter(func(other: String) -> bool: return other != id))
	return true


## Move itens para outro slot, deste ou de outro inventário. Slot vazio recebe,
## item igual empilha e item diferente troca de lugar (só com a pilha inteira).
## quantity negativa significa a pilha inteira. Devolve se algo mudou.
func move(from: int, to: int, quantity := -1, destination: Inventory = self) -> bool:
	var source := stack_at(from)
	if source == null or not destination._is_slot(to) or (destination == self and from == to):
		return false
	var amount := source.quantity if quantity < 0 else quantity
	if amount == 0 or amount > source.quantity or not destination.accepts(source.item):
		return false
	var item := source.item
	var data := source.data
	var target := destination.stack_at(to)
	if target != null and target.item.id != item.id:
		if amount < source.quantity or not accepts(target.item):
			return false
		_set_slot(from, target.item, target.quantity, target.data, target.ids)
		destination._set_slot(to, item, amount, data, source.ids)
		return true
	var already_there := target.quantity if target != null else 0
	var moved := mini(amount, item.max_stack - already_there)
	if moved <= 0:
		return false
	var kept := source.ids.slice(0, source.quantity - moved)
	var carried := source.ids.slice(source.quantity - moved)
	_set_slot(from, item, source.quantity - moved, data, kept)
	destination._set_slot(to, item, already_there + moved, data, (target.ids if target != null else []) + carried)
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
		if stack == null:
			return null
		var entry := {"id": String(stack.item.id), "quantity": stack.quantity}
		if not stack.data.is_empty():
			entry["data"] = stack.data
		if not stack.ids.is_empty():
			entry["ids"] = stack.ids.duplicate()
		return entry)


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
				var quantity := clampi(int(entry.get("quantity", 1)), 1, item.max_stack)
				_slots[index] = ItemStack.new(item, quantity, entry.data if entry.get("data") is Dictionary else {}, _identified(item, quantity, entry.ids if entry.get("ids") is Array else []))
		slot_changed.emit(index)


func _is_slot(index: int) -> bool:
	return index >= 0 and index < _slots.size()


static func _identified(item: ItemData, quantity: int, ids: Array) -> Array:
	var found := ids.slice(0, quantity) if item.has_identity() else []
	while item.has_identity() and found.size() < quantity:
		found.append(ObjectIds.create())
	return found


static func _cut(ids: Array, count: int) -> Array:
	var part := ids.slice(0, count)
	ids.assign(ids.slice(count))
	return part


func _set_slot(index: int, item: ItemData, quantity: int, data := {}, ids := []) -> void:
	_slots[index] = ItemStack.new(item, quantity, data, ids) if quantity > 0 else null
	slot_changed.emit(index)
