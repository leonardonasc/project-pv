extends Resource
class_name DailySpawn
## Objetos que aparecem sozinhos em um mapa a cada novo dia. Um mapa pode ter várias
## destas regras; os lugares são escolhidos por DailySpawner.

## O que aparece.
@export var item: DecorationData
## Quantos por dia, entre um e outro.
@export_range(0, 50, 1) var daily_minimum := 2
@export_range(0, 50, 1) var daily_maximum := 4
## Máximo ao mesmo tempo no mapa, contando os que já estavam lá.
@export_range(1, 200, 1) var max_active := 8
## Superfícies em que pode aparecer.
@export var surfaces: Array[StringName] = [&"grass"]
## Distância mínima entre dois, em pixels.
@export_range(16, 320, 1) var spacing := 48
## Distância mínima de passagens e pontos de chegada, em pixels.
@export_range(0, 160, 1) var clearance := 32
