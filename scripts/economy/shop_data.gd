extends Resource
class_name ShopData
## Catálogo de um estabelecimento. Os preços ficam em cada item, iguais em todas as
## lojas, para que comprar em uma e vender em outra nunca dê lucro.

## Único e definitivo: é o que os saves guardam.
@export var id: StringName
@export var display_name: String
## O que a loja vende ao jogador.
@export var sells: Array[ItemData]
## O que ela compra dele: qualquer item destas categorias que tenha preço de venda.
@export var buys: Array[ItemData.Category]
## Quantos há por dia. Item ausente daqui não acaba.
@export var daily_stock: Dictionary[ItemData, int]


func buys_item(item: ItemData) -> bool:
	return item != null and item.sell_price > 0 and item.category in buys
