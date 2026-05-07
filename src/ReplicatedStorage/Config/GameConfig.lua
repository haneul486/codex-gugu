local GameConfig = {}

GameConfig.PLAYER_DEFAULT_SPEED = 16
GameConfig.PLAYER_SPRINT_SPEED = 23
GameConfig.PLAYER_MAX_HEALTH = 100
GameConfig.SNEAKER_SPEED_BONUS = 3

GameConfig.STAMINA_MAX = 100
GameConfig.STAMINA_DRAIN_PER_SECOND = 18
GameConfig.STAMINA_RECOVER_PER_SECOND = 12
GameConfig.STAMINA_MIN_TO_SPRINT = 8
GameConfig.STAMINA_UPDATE_INTERVAL = 0.2

GameConfig.STARTING_MONEY = 0
GameConfig.POOP_HIT_DAMAGE = 25
GameConfig.POOP_DODGE_REWARD = 35
GameConfig.POOP_DODGE_RADIUS = 9
GameConfig.POOP_HIT_RADIUS = 4
GameConfig.POOP_FALL_HEIGHT = 38
GameConfig.POOP_FALL_SECONDS = 1.3
GameConfig.POOP_POOL_SIZE = 28
GameConfig.POOP_LIFETIME_AFTER_LAND = 1.2

GameConfig.PIGEON_POOL_SIZE = 18
GameConfig.PIGEON_ACTIVE_RADIUS = 160
GameConfig.PIGEON_UPDATE_INTERVAL = 0.35
GameConfig.PIGEON_POOP_CHANCE = 0.16
GameConfig.PIGEON_WALK_RADIUS = 16
GameConfig.PIGEON_SPAWN_POINTS = {
	Vector3.new(-52, 2, -30),
	Vector3.new(-28, 2, 24),
	Vector3.new(8, 2, -36),
	Vector3.new(32, 2, 18),
	Vector3.new(58, 2, -12),
	Vector3.new(74, 2, 34),
}

GameConfig.MAP_BLOCK_SIZE = Vector3.new(180, 1, 120)
GameConfig.QUEST_START_TEXT = "Dodge pigeon drops 3 times"
GameConfig.QUEST_DODGES_REQUIRED = 3
GameConfig.QUEST_REWARD = 180
GameConfig.QUEST_COMPLETE_TEXT = "Errand done. Sneaker money earned"

GameConfig.SHOP_ITEM_ID = "ComfySneakers"
GameConfig.SHOP_ITEM_NAME = "Comfy Sneakers"
GameConfig.SHOP_ITEM_PRICE = 260
GameConfig.SHOP_PROMPT_DISTANCE = 14

return GameConfig
