extends Resource
class_name CurrencyData
## A moeda do jogo. Nome, símbolo e saldo inicial são provisórios: mude no recurso
## resources/economy/currency.tres.

@export var singular := "moeda"
@export var plural := "moedas"
@export var icon: Texture2D
@export_range(0, 9999999, 1) var initial_balance := 50
@export_range(1, 9999999, 1) var maximum_balance := 9999999


func describe(amount: int) -> String:
	return "%d %s" % [amount, singular if absi(amount) == 1 else plural]
