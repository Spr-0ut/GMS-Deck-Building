#macro NPC_INTERACT_ICON_RADIUS		100

if(!variable_global_exists("object_being_clicked")) {
	global.object_being_clicked = false
}

npc_has_interaction = false
npc_pressed = false
check_for_dist_to_player = false
show_interact_icon = false
npc_sprite_speed = image_speed
npc_interaction_allowed = true

/// @desc							Handels what happens when the player interacts with this NPC
trigger_npc_interaction = function() {
	// NOTE: This should be implemented in the child objects
	show_debug_message("This NPC was interacted with, but no action was implemented")	
}

/// @desc							Starts this NPC checking the player's position if they interact
function activate_player_tracking() {
	check_for_dist_to_player = npc_has_interaction
	show_interact_icon = false
}

/// @desc							Call back function to be used in trigger_npc_interaction, alerting
///										this npc that the player interation is finished
function npc_interaction_finished() {
	npc_pressed = false	
}

/// @desc							Call back function to be used in trigger_npc_interaction, alerting
///										this npc that the current dialogue tree is finished
function npc_dialogue_tree_completed() {
	npc_has_interaction = false
	check_for_dist_to_player = false
	npc_pressed = false
	show_interact_icon = false
	image_index = 0
	image_speed = 0
}

/// @desc							Freezes this npc's animations and disallows interactions
function pause_npc_movement() {
	npc_interaction_allowed = false
	npc_sprite_speed = image_speed
	image_speed = 0
}

/// @desc							Resumes this npc's animations after being frozen
function resume_npc_movement() {
	npc_interaction_allowed = true
	image_speed = npc_sprite_speed
}

/// @desc							Checks if the player can and is interacting with the npc every step
/// @param {Real} player_dist_sqr	The squared distance from the player center to the npc center
function check_for_interact_icon(player_dist_sqr) {
	if(show_interact_icon) {
		if(player_dist_sqr > sqr(NPC_INTERACT_ICON_RADIUS * image_xscale)) {
			show_interact_icon = false
		}
		else if (!global.object_being_clicked && !npc_pressed && InputCheck(INPUT_VERB.INTERACT)) {
			npc_pressed = true
			trigger_npc_interaction()
		}			
	}
}

/// @desc							Draws the icon for the player's interact button as well as a
///										triangle and circle for it's background
function draw_npc_interact_icon() {
	draw_set_colour(c_white)
	draw_set_font(fnt_interactable)
	
	var icon_scale = image_xscale
	var interact_icon = InputIconGet(INPUT_VERB.INTERACT)
	var circle_center_x = x + sprite_width + (string_width(interact_icon) / 2)
	var circle_center_y = y - (2 * TRIGGER_INTERACT_ICON_RADIUS * icon_scale) +
							(string_height(interact_icon) / 2)
	draw_circle(circle_center_x, circle_center_y, TRIGGER_INTERACT_ICON_RADIUS * icon_scale, false)
	draw_triangle(	circle_center_x - TRIGGER_INTERACT_ICON_RADIUS * icon_scale,
					circle_center_y, 
					circle_center_x,
					circle_center_y + TRIGGER_INTERACT_ICON_RADIUS * icon_scale,
					circle_center_x - TRIGGER_INTERACT_ICON_RADIUS * icon_scale,
					circle_center_y + TRIGGER_INTERACT_ICON_RADIUS * icon_scale,
					false)
					
	draw_set_colour(c_black)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_text_transformed(circle_center_x,  circle_center_y, interact_icon, icon_scale, icon_scale, 0)
	draw_set_colour(c_white)
}