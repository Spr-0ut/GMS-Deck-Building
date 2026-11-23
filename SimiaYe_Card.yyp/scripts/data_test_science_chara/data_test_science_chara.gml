function data_test_science_class(_chara_id = create_chara_id()) : data_chara(_chara_id) constructor {
	chara_id = _chara_id
	object_index = obj_test_science_chara
	chara_name = "Test Science Class"
	chara_sprites = new data_test_science_chara_images()
	class = chara_class.science
	player_max_health = 50
	player_current_health = player_max_health
	chara_attack = 5
	chara_description = "This is a temp character for the science class"
	num_potion_slots = 2
}