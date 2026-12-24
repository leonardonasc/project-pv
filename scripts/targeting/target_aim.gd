extends RefCounted
class_name TargetAim
## O que o mouse aponta e se o jogador pode agir ali. Criado por PlayerTargeting;
## ferramentas e interações só acrescentam as próprias regras.

enum Access { OK, TOO_FAR, BLOCKED }

## Verdadeiro só quando a ação pode acontecer agora.
var valid := false
var access := Access.OK
## Por que não pode agir, para mostrar ao jogador. Vazio = nada a dizer.
var reason := ""
## Nome da ação disponível, para a dica na tela.
var prompt := ""
## Área destacada pelo indicador, do tamanho do desenho, em coordenadas globais.
var rect := Rect2()
## Base no chão: de onde se medem alcance, obstáculos e direção.
var base := Rect2()
var cell := Vector2i.ZERO
## Nó que recebeu a mira: Harvestable, InteractionPoint ou Movable.
var source: Node2D
var harvestable: Harvestable
var interaction: InteractionPoint


## Dentro do alcance e sem obstáculo no caminho.
func is_reachable() -> bool:
	return access == Access.OK
