extends Resource
class_name FootstepLibrary
## Lista de superfícies com som. Para criar uma nova, acrescente um item aqui e
## use o mesmo id no dado "surface" dos tiles ou em uma SurfaceZone.

@export var surfaces: Array[FootstepSurface]
## Usada quando a superfície é desconhecida ou não tem som.
@export var fallback: FootstepSurface


func surface_for(id: StringName) -> FootstepSurface:
	for surface in surfaces:
		if surface != null and surface.id == id and surface.walk != null:
			return surface
	return fallback
