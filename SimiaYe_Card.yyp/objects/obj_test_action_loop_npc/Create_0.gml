// Inherit the parent event
event_inherited();

npc_has_interaction = true

/// @desc						Creates an example dialogue box when the player interacts with this npc
trigger_npc_interaction = function() {
	if(instance_exists(obj_dialogue_manager)) {
		obj_dialogue_manager.create_dialogue_box("Test_npc_actions_loop.yarn", "npc", method(self, npc_interaction_finished))	
	}
}