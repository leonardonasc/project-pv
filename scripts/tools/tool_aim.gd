extends RefCounted
class_name ToolAim
## Para onde a ferramenta aponta e se ela pode agir ali.

var valid := false
## Por que não pode agir, para mostrar ao jogador. Vazio = nada a dizer.
var reason := ""
## Área destacada pelo indicador, em coordenadas globais.
var rect := Rect2()
var cell := Vector2i.ZERO
var target: Harvestable
