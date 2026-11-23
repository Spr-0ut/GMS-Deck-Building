function data_test_tank_class(_chara_id = create_chara_id()) : data_chara(_chara_id) constructor {
	chara_id = _chara_id
	object_index = obj_test_tank_chara
	chara_name = "Test Tank Class"
	chara_sprites = new data_test_tank_chara_images()
	class = chara_class.tank
	player_max_health = 500
	player_current_health = player_max_health
	chara_attack = 1
	chara_description = "This is a temp character for the tank class"
	num_potion_slots = 1
}