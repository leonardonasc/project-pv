extends Resource
class_name FootstepSurface
## Sons de uma superfície. Use AudioStreamRandomizer para variar amostra, pitch
## e volume.

@export var id: StringName
@export var walk: AudioStream
## Opcional; sem ele a corrida usa o som de caminhada.
@export var run: AudioStream
## Iguala o volume entre superfícies gravadas em níveis diferentes.
@export_range(-24.0, 24.0, 0.5, "suffix:dB") var volume_db := 0.0


func stream_for(running: bool) -> AudioStream:
	return run if running and run != null else walk
