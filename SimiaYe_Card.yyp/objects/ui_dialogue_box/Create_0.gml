#macro DIALOGUE_BOX_BORDER					12
#macro DIALOGUE_TEXT_PADDING				20
#macro DIALOGUE_TEXT_FONT					fnt_dialogue
#macro DIALOGUE_TEXT_LINE_SPERATION			35
#macro DIALOGUE_CONTINUE_SYMBOL_BOB_SPEED	0.1

current_content_to_display = []
content_x_pos = 0
content_y_pos = 0
option_being_hovered = -1
dialogue_continue_symbol_bob = 0
refresh_current_content_to_display()

/// @desc								Updates current_content_to_display with the latest content
function refresh_current_content_to_display() {
	if(ChatterboxIsStopped(chatterbox)) {
		obj_dialogue_manager.dialogue_ended()
	}
	else {
		content_x_pos = x + (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * image_xscale
		content_y_pos = y + (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * image_yscale
		draw_set_font(DIALOGUE_TEXT_FONT)
		draw_set_halign(fa_left)
		draw_set_valign(fa_top)
		current_content_to_display = get_chatterbox_content()
		var options = get_chatterbox_options()
		current_content_to_display = array_concat(current_content_to_display, options)
	}
}

/// @desc											Finds the next content and position for the current
///														chatterbox node
/// @returns {Array<Struct.dialogue_text_struct>}	An array of structs with the text_to_display, x_pos,
///														and y_pos for the current chatterbox content
function get_chatterbox_content() {
	var num_content = ChatterboxGetContentCount(chatterbox)
	var current_content_array = array_create(num_content)
	var dialogue_max_width = sprite_width - (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * image_xscale
	var line_seperation = DIALOGUE_TEXT_LINE_SPERATION * image_yscale
	for(var content_index = 0; content_index < num_content; content_index++) {
		var content_height = string_height_ext(chatterbox.content[content_index], line_seperation, dialogue_max_width)
		current_content_array[content_index] = new dialogue_text_struct(content_x_pos, content_y_pos, chatterbox.content[content_index], content_height)
		
		content_y_pos += content_height + line_seperation
	}
	
	return current_content_array
}

/// @desc											Finds the position and options for the current
///														chatterbox node if any exist
/// @returns {Array<Struct.dialogue_text_struct>}	An array of structs with the data needed to draw
///														the current chatterbox options text
function get_chatterbox_options() {
	var num_options = ChatterboxGetOptionCount(chatterbox)
	var current_options_array = array_create(num_options)
	var dialogue_max_width = sprite_width - (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * image_xscale
	var line_seperation = DIALOGUE_TEXT_LINE_SPERATION * image_yscale
	for(var option_index = 0; option_index < num_options; option_index++) {
		var dialogue = string(option_index + 1) + ") " + ChatterboxGetOption(chatterbox, option_index)
		var content_height = string_height_ext(dialogue, line_seperation, dialogue_max_width)
		current_options_array[option_index] = new dialogue_text_struct(content_x_pos, content_y_pos, dialogue, content_height)
			
		content_y_pos += content_height + line_seperation
	}
	return current_options_array
}

/// @desc								Checks if the mouse is hovering over a dialogue option
function check_for_option_hover() {
	option_being_hovered = -1
	for(var option_index = 1; option_index < array_length(current_content_to_display); option_index++) {
		var cur_option = current_content_to_display[option_index]
		if(mouse_x > cur_option.x_pos &&
			mouse_y > cur_option.y_pos &&
			mouse_x < x + sprite_width - (2 * DIALOGUE_BOX_BORDER * image_xscale) &&
			mouse_y < cur_option.y_pos + cur_option.dialogue_height) {
				option_being_hovered = option_index - 1
		}
	}	
}

/// @desc								Draws a black rectangle over the entire screen to dim the background
function draw_dialogue_background() {
	draw_set_colour(c_black)
	draw_set_alpha(BACKGROUND_ALPHA)
	var screen_width = display_get_gui_width()
	var screen_height = display_get_gui_height()
	draw_rectangle(0, 0, screen_width, screen_height, false)
	draw_set_alpha(1)
}

/// @desc								Draws all of the current_content_to_display within the dialogue box
function draw_dialogue_text() {
	draw_set_colour(c_white)
	draw_set_font(DIALOGUE_TEXT_FONT)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	
	var line_seperation = DIALOGUE_TEXT_LINE_SPERATION * image_yscale
	var max_dialogue_width = sprite_width - 2 * (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * image_xscale
	for(var text_index = 0; text_index < array_length(current_content_to_display); text_index++) {
		var cur_content = current_content_to_display[text_index]
		draw_text_ext(cur_content.x_pos, cur_content.y_pos, cur_content.text_to_display, line_seperation, max_dialogue_width)
	}
}

/// @desc								Draws a bobbing symbol to indicate dialogue can continue
function draw_continue_triangle() {
	if(ChatterboxIsWaiting(chatterbox)) {
		var symbol_width = sprite_get_width(spr_dialogue_continue_symbol) * image_xscale
		var symbol_height = sprite_get_height(spr_dialogue_continue_symbol) * image_yscale
		var symbol_padding = 2 * (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING)
		
		var continue_symbol_x = x + sprite_width - symbol_padding * image_xscale - symbol_width
		var continue_symbol_y = y + sprite_height - symbol_padding * image_yscale - 
									symbol_height * sin(dialogue_continue_symbol_bob) * 0.25 
		draw_sprite(spr_dialogue_continue_symbol, 0, continue_symbol_x, continue_symbol_y)
	}
	else {
		dialogue_continue_symbol_bob = 0	
	}
}

/// @desc								Draws a white outline around the option being hovered over
function draw_hover_outline() {
	if(option_being_hovered >= 0 && option_being_hovered + 1 < array_length(current_content_to_display)) {
		draw_set_colour(c_white)
		draw_set_alpha(0.7)
		var hovering_option = current_content_to_display[option_being_hovered + 1]
		draw_rectangle(hovering_option.x_pos - DIALOGUE_TEXT_PADDING * image_xscale,
						hovering_option.y_pos - DIALOGUE_TEXT_PADDING * image_yscale,
						hovering_option.x_pos + sprite_width - (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * 2 * image_xscale,
						hovering_option.y_pos + hovering_option.dialogue_height + DIALOGUE_TEXT_PADDING * image_yscale, 
						true)
		draw_set_alpha(1)
	}
}