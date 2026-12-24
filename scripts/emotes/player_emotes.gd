extends EmoteBubble
class_name PlayerEmotes
## Reações do jogador ao que acontece com as próprias ações. Alvos fora de alcance já
## têm o indicador vermelho e não geram emote.

const TIRED := &"drop"
const REFUSED := &"exclamation"
const HAPPY := &"heart"


func _ready() -> void:
	super()
	var tools := $"../ToolUser" as ToolUser
	var interactor := $"../Interactor" as Interactor
	tools.use_refused.connect(_on_refused)
	interactor.refused.connect(_on_refused)
	interactor.harvested.connect(play.bind(HAPPY))


func _on_refused(reason: String) -> void:
	if reason == ToolUser.NO_ENERGY:
		play(TIRED)
	elif not reason in [PlayerTargeting.TOO_FAR, PlayerTargeting.BLOCKED]:
		play(REFUSED)
