function data_test_potion_class(_chara_id = create_chara_id()) : data_chara(_chara_id) constructor {
	chara_id = _chara_id
	object_index = obj_test_potion_chara
	chara_name = "Test Potion Class"
	chara_sprites = new data_test_potion_chara_images()
	class = chara_class.potion
	player_max_health = 5
	player_current_health = player_max_health
	chara_attack = 100
	chara_description = "This is a temp character for the potion class"
	num_potion_slots = 3
}