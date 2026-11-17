/// @desc							Struct containg all the data needed to display dialogue text
/// @param {Real} _x_pos			The x position of the dialogue
/// @param {Real} _y_pos			The y position of the dialogue
/// @param {Real} _text_to_display	The dialogue being displayed
/// @param {Real} _dialogue_height	The height of the text after wrapping
function dialogue_text_struct(_x_pos, _y_pos, _text_to_display, _dialogue_height) constructor {
	x_pos = _x_pos
	y_pos = _y_pos
	text_to_display = _text_to_display
	dialogue_height = _dialogue_height
}