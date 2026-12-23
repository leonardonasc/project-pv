extends Resource
class_name CalendarSettings
## Duração do dia e das estações. Valores provisórios: mude no recurso
## resources/world/calendar.tres.

@export_range(0, 23, 1, "suffix:h") var day_start_hour := 6
## 24 é a meia-noite.
@export_range(1, 30, 1, "suffix:h") var day_end_hour := 24
@export_range(0.1, 120.0, 0.1, "suffix:min") var real_minutes_per_day := 15.0
@export_range(1, 90, 1) var days_per_season := 14
## Na ordem em que acontecem. O jogo começa na primeira.
@export var seasons: Array[SeasonData]


func day_start() -> float:
	return day_start_hour * 60.0


func day_end() -> float:
	return maxf(day_end_hour * 60.0, day_start() + 1.0)


## Minutos do jogo que passam a cada segundo real.
func minutes_per_second() -> float:
	return (day_end() - day_start()) / (real_minutes_per_day * 60.0)
