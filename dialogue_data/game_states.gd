# GameStates
extends Node


signal game_states_changed


## Nombre de fois que le joueur a tenté d'esquiver la rixe.
var essaie_desquiver_rixe: int = 0:
	set(value):
		essaie_desquiver_rixe = value
		game_states_changed.emit()
