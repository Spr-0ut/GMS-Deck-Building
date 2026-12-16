function data_gilk(_chara_id = create_chara_id()) : data_chara(_chara_id) constructor {
	chara_id = _chara_id
	object_index = obj_gilk
	chara_name = "Gilk"
	chara_sprites = new data_gilk_images()
	class = chara_class.damage
	player_max_health = 10
	player_current_health = player_max_health
	chara_attack = 5
	chara_description = "His name is Gilk and he is a chihuahua!"
	num_potion_slots = 1
}