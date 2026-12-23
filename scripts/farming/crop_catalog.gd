extends Resource
class_name CropCatalog
## Todas as culturas do jogo. Converte os ids de um save de volta em culturas.

@export var crops: Array[CropData]


func find(id: StringName) -> CropData:
	for crop in crops:
		if crop != null and crop.id == id:
			return crop
	return null
