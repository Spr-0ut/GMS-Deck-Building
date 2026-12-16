dialogue_continue_symbol_bob += DIALOGUE_CONTINUE_SYMBOL_BOB_SPEED
dialogue_portrait_data.animate_portrait_movements()

if(num_glyphs_displayed < total_content_glyphs) {
	num_glyphs_displayed += DIALOGUE_TYPEWRITER_EFFECT_SPEED
	if(mouse_check_button_released(mb_left)) {
		num_glyphs_displayed = total_content_glyphs	
	}
}
else {
	if(mouse_check_button_released(mb_left)) {
		if(ChatterboxIsWaiting(chatterbox)) {
			ChatterboxContinue(chatterbox)
			refresh_current_content_to_display()
		}
		else if(option_being_hovered >= 0 && option_being_hovered < ChatterboxGetOptionCount(chatterbox)) {
			ChatterboxSelect(chatterbox, option_being_hovered)
			option_being_hovered = -1
			refresh_current_content_to_display()
		}
	}
	else if(!mouse_check_button(mb_left)) {
		check_for_option_hover()
	}
}