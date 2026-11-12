// Inherit the parent event
event_inherited();

/// @desc						Creates an example dialogue box when the player interacts with this npc
function trigger_npc_interaction() {
	var dialogue_manager_layer = layer_create(depth - 100, "dialogue_manager_layer")
	instance_create_layer(0, 0, dialogue_manager_layer, obj_dialogue_manager, {
		on_dialogue_end : method(self, npc_interaction_finished)
	})
}