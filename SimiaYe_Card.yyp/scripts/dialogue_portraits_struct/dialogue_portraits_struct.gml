#macro PORTRAIT_ENTER_SPEED			0.2

/// @desc								The struct holding all the information needed to display all
///											the dialogue portraits
/// @param {Real} _min_x_pos			The farthest left position a portrait can be drawn
/// @param {Real} _max_x_pos			The farthest right position a portrait can be drawn
/// @param {Real} _max_y_pos			The lowest position a portrait can be drawn
function dialogue_portraits_struct(_min_x_pos, _max_x_pos, _max_y_pos) constructor {
	min_x_pos = _min_x_pos
	max_x_pos = _max_x_pos
	max_y_pos = _max_y_pos
	current_speaker = noone
	left_portraits_data = []
	right_portraits_data = []
	dialogue_portrait_data = {}
	
	/// @desc								Determines if the given entity's portrait exists and is on
	///											the correct side. If not, sets it to the correct array
	/// @param {string} entity_name			The name of the entity who's portrait position is being set
	/// @param {bool} is_left_image			Flag to determine which side of the dialogue box they are drawn
	/// @param {bool} animate_entrance		Flag determining if the portrait for the given entity should
	///											slide in or appear instantly
	function add_or_set_position(entity_name, is_left_image, animate_entrance) {
		entity_name = string_lower(entity_name)
		if(struct_exists(dialogue_portrait_data, entity_name)) {
			var num_left_portrait = 0
			for(var left_index = 0; left_index < array_length(left_portraits_data); left_index++) {
				if(left_portraits_data[left_index].entity_name == entity_name) {
					num_left_portrait++
				}
			}
			var num_right_portrait = 0
			for(var right_index = 0; right_index < array_length(right_portraits_data); right_index++) {
				if(right_portraits_data[right_index].entity_name == entity_name) {
					num_right_portrait++
				}
			}
			
			if(is_left_image) {
				if(num_right_portrait > 0 || num_left_portrait > 1) {
					remove_portrait_data(entity_name, false)
				}
				if(num_left_portrait < 1) {
					add_portrait_data(entity_name, is_left_image, animate_entrance)
				}
			}
			else {
				if(num_left_portrait > 0 || num_right_portrait > 1) {
					remove_portrait_data(entity_name, false)
				}
				if(num_right_portrait < 1) {
					add_portrait_data(entity_name, is_left_image, animate_entrance)
				}
			}
		}
		else {
			add_portrait_data(entity_name, is_left_image, animate_entrance)
		}
	}
	
	/// @desc								Finds and adds the portriat_data for the given entity into
	///											dialogue_portrait_data and the left or right array
	/// @param {string} entity_name			The name of the entity being added
	/// @param {bool} is_left_image			Flag to determine which side of the dialogue box they are drawn
	/// @param {bool} animate_entrance		Flag determining if the portrait for the given entity should
	///											slide in or appear instantly
	function add_portrait_data(entity_name, is_left_image, animate_entrance) {
		if(is_string(entity_name) && entity_name != "") {
			var speaker_images = entity_image_finder(entity_name)
			if(speaker_images != noone && sprite_exists(speaker_images.portrait)) {
				var portrait_scale = get_dialogue_portrait_scale(speaker_images.portrait)
				var portrait_y_pos = max_y_pos - (sprite_get_height(speaker_images.portrait) - 
										sprite_get_yoffset(speaker_images.portrait)) * portrait_scale
				dialogue_portrait_data[$ entity_name] = new portrait_data(entity_name, speaker_images,
																			speaker_images.portrait, 0, portrait_y_pos,
																			portrait_scale, portrait_scale, animate_entrance)
				if(is_left_image) {
					array_insert(left_portraits_data, array_length(left_portraits_data), dialogue_portrait_data[$ entity_name])
				}
				else {
					array_insert(right_portraits_data, array_length(right_portraits_data), dialogue_portrait_data[$ entity_name])
				}
				set_portrait_pos()
			}
		}
	}
	
	/// @desc								Removes all references to the given entity's portrait data,
	///											then optionally repositions the remaining portraits
	/// @param {string} entity_name			The name of the entity being removed
	/// @param {bool} adjust_portraits		Optional flag that causes the remaining portraits to fill
	///											in spaces emptied by the removal. Defaults to true
	function remove_portrait_data(entity_name, adjust_portraits = true) {
		for(var left_index = 0; left_index < array_length(left_portraits_data); left_index++) {
			if(left_portraits_data[left_index].entity_name == entity_name) {
				array_delete(left_portraits_data, left_index, 1)
				left_index--
			}
		}
		for(var right_index = 0; right_index < array_length(right_portraits_data); right_index++) {
			if(right_portraits_data[right_index].entity_name == entity_name) {
				array_delete(right_portraits_data, right_index, 1)	
				right_index--
			}
		}
		
		struct_remove(dialogue_portrait_data, entity_name)
		
		if(adjust_portraits) {
			set_portrait_pos()
		}
	}
	
	/// @desc								Determines and performs the given action on the
	///											given entity 
	/// @param {string} entity_name 		The entity that does the action
	/// @param {string} action 				The metadata string that will cause the entity to act
	function handle_metadata_action(entity_name, action) {
		action = string_lower(action)
		switch (action) {
			case "left" :
				add_or_set_position(entity_name, true, true)
				break
			case "right" :
				add_or_set_position(entity_name, false, true)
				break
			case "neutral" :
				set_portrait_emotion(entity_name, "portrait")
				break
			case "mad" :
			case "happy" :
				set_portrait_emotion(entity_name, $"portrait_{action}")
				break
		}
	}
	
	/// @desc								Sets all of the portraits x positons based on their position
	///											in left_portraits_data or right_portraits_data
	function set_portrait_pos() {
		for(var left_index = 0; left_index < array_length(left_portraits_data); left_index++) {
			var portrait_info = left_portraits_data[left_index]
			var portrait_index_pos = left_index * sprite_get_width(portrait_info.portrait) / 2
			portrait_info.target_x_pos = min_x_pos + (portrait_index_pos + sprite_get_xoffset(portrait_info.portrait)) *
											portrait_info.x_scale
											
			if(!portrait_info.animate_movement) {
				portrait_info.x_pos = portrait_info.target_x_pos	
			}
			else {
				var portrait_right_side = sprite_get_width(portrait_info.portrait) - sprite_get_xoffset(portrait_info.portrait)
				portrait_info.x_pos = portrait_info.target_x_pos - portrait_right_side * portrait_info.x_scale
			}
		}
		for(var right_index = 0; right_index < array_length(right_portraits_data); right_index++) {
			var portrait_info = right_portraits_data[right_index]
			var portrait_index_pos = right_index * sprite_get_width(portrait_info.portrait) / 2
			var portrait_right_side = sprite_get_width(portrait_info.portrait) - sprite_get_xoffset(portrait_info.portrait)
			portrait_info.target_x_pos = max_x_pos - (portrait_index_pos + portrait_right_side) * portrait_info.x_scale
			
			if(!portrait_info.animate_movement) {
				portrait_info.x_pos = portrait_info.target_x_pos
			}
			else {
				portrait_info.x_pos = max_x_pos + sprite_get_xoffset(portrait_info.portrait) * portrait_info.x_scale
			}
		}
	}
	
	/// @desc								Loops throught the portrait arrays, animating them moving
	///											to their target positions
	function animate_portrait_movements() {
		for(var left_index = 0; left_index < array_length(left_portraits_data); left_index++) {
			move_portrait(left_portraits_data[left_index])
		}
		for(var right_index = 0; right_index < array_length(right_portraits_data); right_index++) {
			move_portrait(right_portraits_data[right_index])
		}
	}
	
	/// @desc											Checks if the given portrait's entrance is animated
	///														and moves them towards their target position
	/// @param {Struct.portrait_data} portrait_info		The portrait_data of the portrait to be moved
	function move_portrait(portrait_info) {
		if(portrait_info.animate_movement) {
			portrait_info.x_pos = lerp(portrait_info.x_pos, portrait_info.target_x_pos, PORTRAIT_ENTER_SPEED)
			if(abs(portrait_info.x_pos - portrait_info.target_x_pos) < 1) {
				portrait_info.x_pos = portrait_info.target_x_pos
				portrait_info.animate_movement = false
			}
		}
	}
	
	/// @desc										Finds the given entity's images and sets the portrait
	///													to the given variable if it exists
	/// @param {string} entity_name 				The entity who's portrait is being changed
	/// @param {string} portrait_variable_name 		The variable name containing the new portrait
	function set_portrait_emotion(entity_name, portrait_variable_name) {
		if(struct_exists(dialogue_portrait_data, entity_name)) {
			var entity_images = dialogue_portrait_data[$ entity_name].images
			if(!is_instanceof(entity_images, data_entity_images)) {
				entity_images = entity_image_finder(entity_name)
				dialogue_portrait_data[$ entity_name].images = entity_images
			}
		
			if(entity_images != noone && struct_exists(entity_images, portrait_variable_name)) {
				set_portrait_sprite(entity_name, entity_images[$ portrait_variable_name])
			}
		}
	}
	
	/// @desc										Sets the portrait to be drawn for the given entity
	/// @param {string} entity_name 				The entity who's portrait is being changed
	/// @param {Asset.GMSprite} portrait_sprite 	The sprite to be drawn for the given entity
	function set_portrait_sprite(entity_name, portrait_sprite) {
		if(sprite_exists(portrait_sprite) && struct_exists(dialogue_portrait_data, entity_name)) {
			dialogue_portrait_data[$ entity_name].portrait = portrait_sprite
		}
	}
	
	/// @desc								Sets the given entity as the speaker being highlighted
	/// @param {string} entity_name			The name of the enetity speaking
	function set_current_speaker(entity_name) {
		current_speaker = entity_name
	}
	
	/// @desc								Determines the scale of the given portrait to fit on screen
	/// @param {Asset.GMSprite} portrait	The portrait to find the scaling for
	/// @returns {Real}						The x and y scale the given portrait should use
	function get_dialogue_portrait_scale(portrait) {
		if(sprite_exists(portrait)) {
			var target_portrait_width = (max_x_pos - min_x_pos) * DIALOGUE_PICTURE_WIDTH_FILL_PERCENT
			var target_portrait_height = max_y_pos * DIALOGUE_PICTURE_HEIGHT_FILL_PERCENT
			var x_scaling = target_portrait_width / sprite_get_width(portrait)
			var y_scaling = target_portrait_height / sprite_get_height(portrait)
			return min(x_scaling, y_scaling)
		}
		return 1
	}
	
	/// @desc								Draws all of the left and right portraits each frame
	function draw_all_character_portraits() {
		draw_character_portraits(left_portraits_data)
		draw_character_portraits(right_portraits_data)
	}

	/// @desc													Draws all of the givent portraits
	/// @param {Array<Struct.portrait_data>} portraits_to_draw	The data for the portraits being drawn
	function draw_character_portraits(portraits_to_draw) {
		var speaker_data = noone
		var portrait_blend = current_speaker != noone ? c_grey : c_white
		for(var portrait_index = array_length(portraits_to_draw) - 1; portrait_index >= 0; portrait_index--) {
			var entity_data = portraits_to_draw[portrait_index]
			if(string_lower(current_speaker) != string_lower(entity_data.entity_name)) {
				draw_sprite_ext(entity_data.portrait, 0, entity_data.x_pos, entity_data.y_pos, entity_data.x_scale, entity_data.y_scale, 0, portrait_blend, 1)
			}
			else {
				speaker_data = entity_data
			}
		}
		if(speaker_data != noone) {
			draw_sprite_ext(speaker_data.portrait, 0, speaker_data.x_pos, speaker_data.y_pos, speaker_data.x_scale, speaker_data.y_scale, 0, c_white, 1)
		}
	}
}

/// @desc								Struct used to hold all the data needed to display the portrait
/// @param {String} _entity_name		The name unique name used to identify the character
/// @param {Struct} _data_images		The data_entity_images with all of the given entity's sprites
/// @param {Asset.GMSprite} _portrait	The portrait of the character to be displayed
/// @param {Real} _x_pos				The horizontal position of the portrait
/// @param {Real} _y_pos				The vertical position of the portrait
/// @param {Real} _x_scale				The horizontal scaling of the portrait. Often will be the same
///											as y_scale, but is not guaranteed
/// @param {Real} _y_scale				The vertical scaling of the portrait. Often will be the same
///											as x_scale, but is not guaranteed
/// @param {bool} _animate_movement		The flag determining if the portrait is sliding into frame or not
function portrait_data(_entity_name, _data_images, _portrait, _x_pos, _y_pos, _x_scale, _y_scale, _animate_movement) constructor {
	entity_name = _entity_name
	images = _data_images
	portrait = _portrait
	x_pos = _x_pos
	y_pos = _y_pos
	target_x_pos = _x_pos
	target_y_pos = _y_pos
	x_scale = _x_scale
	y_scale = _y_scale
	animate_movement = _animate_movement
}