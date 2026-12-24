extends Resource
class_name CalendarSettings
## Duração do dia e das estações. Valores provisórios: mude no recurso
## resources/world/calendar.tres.

enum Period { DAWN, DAY, DUSK, NIGHT }


@export_range(0, 23, 1, "suffix:h") var day_start_hour := 6
## 24 é a meia-noite.
@export_range(1, 30, 1, "suffix:h") var day_end_hour := 24
@export_range(0.1, 120.0, 0.1, "suffix:min") var real_minutes_per_day := 15.0
@export_range(1, 90, 1) var days_per_season := 14
@export_group("Períodos do dia")
## Hora em que cada período começa. Acompanham as cores de resources/world/daylight.tres.
@export_range(0, 23, 1, "suffix:h") var dawn_hour := 5
@export_range(0, 23, 1, "suffix:h") var day_hour := 8
@export_range(0, 23, 1, "suffix:h") var dusk_hour := 16
@export_range(0, 23, 1, "suffix:h") var night_hour := 20
@export_group("")
## Na ordem em que acontecem. O jogo começa na primeira.
@export var seasons: Array[SeasonData]


func day_start() -> float:
	return day_start_hour * 60.0


func day_end() -> float:
	return maxf(day_end_hour * 60.0, day_start() + 1.0)


func period_at(minutes: int) -> Period:
	@warning_ignore("integer_division")
	var hour := minutes / 60 % 24
	if hour >= night_hour or hour < dawn_hour:
		return Period.NIGHT
	if hour >= dusk_hour:
		return Period.DUSK
	return Period.DAY if hour >= day_hour else Period.DAWN


## Minutos do jogo que passam a cada segundo real.
func minutes_per_second() -> float:
	return (day_end() - day_start()) / (real_minutes_per_day * 60.0)
