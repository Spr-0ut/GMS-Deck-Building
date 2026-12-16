/// @desc								The parent struct for all entity images structs. This outlines the
///											images that an entity can have, but does not enforce any
function data_entity_images() constructor {
	#region Portraits
	
	portrait =					undefined
	portrait_mad =				undefined
	portrait_happy =			undefined
	
	#endregion
	
	#region Movement
	
	move_north_west_sprite =	undefined
	move_north_sprite =			undefined
	move_north_east_sprite =	undefined
	move_east_sprite =			undefined
	move_south_east_sprite =	undefined
	move_south_sprite =			undefined
	move_south_west_sprite =	undefined
	move_west_sprite =			undefined

	stand_still_sprite =		undefined
	
	#endregion
}