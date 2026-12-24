extends RefCounted
class_name FurnitureSpot
## Um lugar possível para o móvel que está sendo movido. Criado por FurnitureLayout.

var place := Vector2.ZERO
var support: Movable
var valid := false
## Por que não serve, para mostrar ao jogador.
var reason := ""
## Novas posições dos pontos de chegada que acompanham o móvel.
var entries: Dictionary[EntryPoint, Vector2] = {}
