draw_self()

draw_set_colour(c_white)
draw_set_font(fnt_dialogue)
draw_set_halign(fa_left)
draw_set_valign(fa_top)

draw_text_ext(x + DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING, y + DIALOGUE_BOX_BORDER + DIALOGUE_TEXT_PADDING,
				dialogue, 2 * string_height(dialogue), sprite_width - DIALOGUE_BOX_BORDER - DIALOGUE_TEXT_PADDING)