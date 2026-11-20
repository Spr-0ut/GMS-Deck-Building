/// @desc								The struct of Ivan's sprites used throughout the game
function data_gilk_images() : data_entity_images() constructor {
	portrait =					spr_gilk_portrait
	
	#region Movement
	
	move_north_west_sprite =	spr_gilk_walkleft
	move_north_sprite =			spr_gilk_stand
	move_north_east_sprite =	spr_gilk_walkright
	move_east_sprite =			spr_gilk_walkright
	move_south_east_sprite =	spr_gilk_walkright
	move_south_sprite =			spr_gilk_stand
	move_south_west_sprite =	spr_gilk_walkleft
	move_west_sprite =			spr_gilk_walkleft

	stand_still_sprite =		spr_gilk_stand
	
	#endregion
}