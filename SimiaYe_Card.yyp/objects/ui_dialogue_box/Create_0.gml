#macro DIALOGUE_BOX_BORDER					12
#macro DIALOGUE_SPEAKER_BOX_BORDER			12
#macro DIALOGUE_SPEAKER_TEXT_PADDING		20
#macro DIALOGUE_SPEAKER_BOX_X_PADDING		50
#macro DIALOGUE_PICTURE_WIDTH_FILL_PERCENT	1/2
#macro DIALOGUE_PICTURE_HEIGHT_FILL_PERCENT	2/3
#macro DIALOGUE_TEXT_PADDING				20
#macro DIALOGUE_TEXT_FONT					fnt_dialogue
#macro DIALOGUE_TEXT_LINE_SPERATION			35
#macro DIALOGUE_TYPEWRITER_EFFECT_SPEED		2
#macro DIALOGUE_CONTINUE_SYMBOL_BOB_SPEED	0.1
#macro DIALOGUE_PORTRAIT_PADDING			60

character_images = {}
left_portraits_to_display = []
right_portraits_to_display = []
current_content_to_display = []
content_x_pos = 0
content_y_pos = 0
current_speaker = noone
num_glyphs_displayed = 1
total_content_glyphs = 1
option_being_hovered = -1
dialogue_continue_symbol_bob = 0
get_portrait_data(default_left_entity, true)
get_portrait_data(default_right_entity, false)
refresh_current_content_to_display()

/// @desc								Updates current_content_to_display with the latest content
function refresh_current_content_to_display() {
	if(ChatterboxIsStopped(chatterbox)) {
		obj_dialogue_manager.dialogue_ended()
	}
	else {
		content_x_pos = x + (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * image_xscale
		content_y_pos = y + (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * image_yscale
		num_glyphs_displayed = 1
		total_content_glyphs = 1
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
		var speaker = ChatterboxGetContentSpeaker(chatterbox, content_index)
		if(speaker != "") {
			current_speaker = speaker
			if(!struct_exists(character_images, speaker)) {
				get_portrait_data(speaker, speaker == PLAYER_CHARA_IMAGES_KEY)
			}
		}
		else {
			current_speaker = noone	
		}

		var content_height = string_height_ext(chatterbox.content[content_index], line_seperation, dialogue_max_width)
		var dialogue_to_display = ChatterboxGetContentSpeech(chatterbox, content_index)
		current_content_array[content_index] = new dialogue_text_struct(content_x_pos, content_y_pos, dialogue_to_display, content_height)
		
		total_content_glyphs += string_length(dialogue_to_display)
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
		
		total_content_glyphs += string_length(dialogue)
		content_y_pos += content_height + line_seperation
	}
	return current_options_array
}

/// @desc								Determines the data needed to display the given speaker's portrait
///											and adds it to portraits_to_display
/// @param {string} speaker				The name of the entity to find data for, as used in entity_image_finder
/// @param {bool} is_left_image			Flag to determine which side of the dialogue box they are on
function get_portrait_data(speaker, is_left_image) {
	var speaker_images = entity_image_finder(speaker)
	if(speaker_images != noone && sprite_exists(speaker_images.portrait)) {
		character_images[$ speaker] = speaker_images
		var portrait = speaker_images.portrait
		var portrait_scale = get_dialogue_portrait_scale(portrait)
		var x_pos = 0
		var y_pos = y + (sprite_get_yoffset(portrait) - sprite_get_height(portrait)) * portrait_scale
		
		if(is_left_image) {
			x_pos = x + sprite_get_xoffset(portrait) * portrait_scale + DIALOGUE_PORTRAIT_PADDING * image_xscale +
						array_length(left_portraits_to_display) * sprite_get_xoffset(portrait) * portrait_scale / 2
			array_insert(left_portraits_to_display, 0,
			{ 
				entity_name : speaker,
				portrait,
				x_pos,
				y_pos,
				x_scale : portrait_scale,
				y_scale : portrait_scale 
			})
		}
		else {
			x_pos = x + sprite_width - DIALOGUE_PORTRAIT_PADDING * image_xscale +
						(sprite_get_xoffset(portrait) - sprite_get_width(portrait)) * portrait_scale -
						array_length(right_portraits_to_display) * sprite_get_xoffset(portrait) * portrait_scale / 2
			array_insert(right_portraits_to_display, 0, 
			{ 
				entity_name : speaker,
				portrait,
				x_pos, 
				y_pos,
				x_scale : portrait_scale, 
				y_scale : portrait_scale 
			})
		}
	}
}

/// @desc								Determines the scale of the given portrait to fit nicely on screen
/// @param {Asset.GMSprite} portrait	The portrait to find the scaling for
function get_dialogue_portrait_scale(portrait) {
	if(sprite_exists(portrait)) {
		var target_portrait_width = (display_get_gui_width() - DIALOGUE_PORTRAIT_PADDING * image_xscale) * DIALOGUE_PICTURE_WIDTH_FILL_PERCENT
		var target_portrait_height = (display_get_gui_height() - sprite_height) * DIALOGUE_PICTURE_HEIGHT_FILL_PERCENT
		var x_scaling = target_portrait_width / sprite_get_width(portrait)
		var y_scaling = target_portrait_height / sprite_get_height(portrait)
		return min(x_scaling, y_scaling)
	}
	return 1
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

/// @desc								Draws both the left and right portraits each frame
function draw_all_character_portraits() {
	draw_character_portraits(left_portraits_to_display)
	draw_character_portraits(right_portraits_to_display)
}

/// @desc										Draws all of the portraits_to_draw in their given positions
/// @param {Array<Struct>} portraits_to_draw	All of the portraits that will be drawn, along with their
///													x_pos, y_pos, x_scale, and y_scale
function draw_character_portraits(portraits_to_draw) {
	var speaker_data = noone
	var portrait_blend = current_speaker != noone ? c_grey : c_white
	for(var portrait_index = 0; portrait_index < array_length(portraits_to_draw); portrait_index++) {
		var portrait_data = portraits_to_draw[portrait_index]
		if(current_speaker != portrait_data.entity_name) {
			draw_sprite_ext(portrait_data.portrait, 0, portrait_data.x_pos, portrait_data.y_pos, portrait_data.x_scale, portrait_data.y_scale, 0, portrait_blend, 1)
		}
		else {
			speaker_data = portrait_data
		}
	}
	if(speaker_data != noone) {
		draw_sprite_ext(speaker_data.portrait, 0, speaker_data.x_pos, speaker_data.y_pos, speaker_data.x_scale, speaker_data.y_scale, 0, c_white, 1)
	}
}

/// @desc								Draws a label for the current_speaker at the top left of the
///											dialogue box
function draw_speaker_text() {
	if(is_string(current_speaker)) {
		var speaker_name = current_speaker
		if(current_speaker == PLAYER_CHARA_IMAGES_KEY && variable_global_exists("player_chara")) {
			speaker_name = global.player_chara.chara_data.chara_name
		}
		draw_set_colour(c_white)
		draw_set_font(DIALOGUE_TEXT_FONT)
		draw_set_halign(fa_middle)
		draw_set_valign(fa_center)
	
		var label_x_scale = (string_width(speaker_name) + 2 * (DIALOGUE_SPEAKER_TEXT_PADDING + DIALOGUE_SPEAKER_BOX_BORDER)) /
							sprite_get_width(spr_speaker_label)
		var label_y_scale = (string_height(speaker_name) + 2 * DIALOGUE_SPEAKER_TEXT_PADDING + DIALOGUE_SPEAKER_BOX_BORDER) /
							sprite_get_height(spr_speaker_label)
		var label_x_pos = x + DIALOGUE_SPEAKER_BOX_X_PADDING * image_xscale
		var label_y_pos = y - sprite_get_height(spr_speaker_label) * label_y_scale + DIALOGUE_BOX_BORDER * image_yscale
		var label_width = sprite_get_width(spr_speaker_label) * label_x_scale
		var label_height = sprite_get_height(spr_speaker_label) * label_y_scale
		
		draw_sprite_ext(spr_speaker_label, 0, label_x_pos, label_y_pos, label_x_scale, label_y_scale, 0, c_white, 1)
		draw_text(label_x_pos + label_width / 2, label_y_pos + label_height / 2, speaker_name)
	}
}

/// @desc								Draws all of the current_content_to_display within the dialogue box
function draw_dialogue_text() {
	draw_set_colour(c_white)
	draw_set_font(DIALOGUE_TEXT_FONT)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	
	var line_seperation = DIALOGUE_TEXT_LINE_SPERATION * image_yscale
	var max_dialogue_width = sprite_width - 2 * (DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING) * image_xscale
	var content_chara_displayed = 0
	for(var text_index = 0; text_index < array_length(current_content_to_display) && 
		content_chara_displayed < num_glyphs_displayed; text_index++) {
			var cur_content = current_content_to_display[text_index]
			var dialogue_text = string_copy(cur_content.text_to_display, 1, num_glyphs_displayed - content_chara_displayed)
			draw_text_ext(cur_content.x_pos, cur_content.y_pos, dialogue_text, line_seperation, max_dialogue_width)
			content_chara_displayed += string_length(dialogue_text)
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