if(npc_interaction_allowed) {
	if(check_for_dist_to_player) {
		image_speed = 1	
	}
	else if(image_index < 1) {
		image_speed = 0
	}
}

var _zwrite = gpu_get_zwriteenable()
var _ztest = gpu_get_ztestenable()
var _alphatest = gpu_get_alphatestenable()
var _depth = gpu_get_depth()
gpu_set_zwriteenable(true)
gpu_set_ztestenable(true)
gpu_set_alphatestenable(true)

gpu_set_depth(depth - (y + sprite_height - sprite_yoffset))
draw_self()

gpu_set_depth(_depth)
gpu_set_zwriteenable(_zwrite)
gpu_set_ztestenable(_ztest)
gpu_set_alphatestenable(_alphatest)

if(show_interact_icon) {
	draw_npc_interact_icon()
}