extends Node
class_name Wallet
## Saldo do jogador. Todo dinheiro entra por credit() e sai por debit(), que fazem tudo
## ou nada: o saldo nunca fica negativo nem passa do máximo.

signal changed(balance: int, difference: int)
## Moedas achadas no mundo, fora de uma compra ou venda.
signal collected(amount: int)

@export var currency: CurrencyData

var balance := 0


func _ready() -> void:
	balance = currency.initial_balance


func can_credit(amount: int) -> bool:
	return amount > 0 and amount <= currency.maximum_balance - balance


func can_debit(amount: int) -> bool:
	return amount > 0 and amount <= balance


func credit(amount: int) -> bool:
	if not can_credit(amount):
		return false
	_set_balance(balance + amount)
	return true


## credit() para moedas achadas, que a interface anuncia como um item.
func collect(amount: int) -> bool:
	if not credit(amount):
		return false
	collected.emit(amount)
	return true


func debit(amount: int) -> bool:
	if not can_debit(amount):
		return false
	_set_balance(balance - amount)
	return true


func save_state() -> int:
	return balance


## Um save de antes da economia não tem saldo e recebe o inicial.
func load_state(saved: Variant) -> void:
	var known := saved is int or saved is float
	balance = clampi(int(saved), 0, currency.maximum_balance) if known else currency.initial_balance
	changed.emit(balance, 0)


func _set_balance(value: int) -> void:
	var difference := value - balance
	balance = value
	changed.emit(balance, difference)
