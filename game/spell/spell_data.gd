class_name SpellData
extends Resource
## 一个法术的全部数据。纯数据，不存运行时状态。
@export_group("表现")
# 这个法术用哪个场景来表现
# 可选：
# 弹幕类型 - spell_projectile - preload("uid://ce2tgmx28h015")
# 跟随类型 - 
@export var visual_scene: PackedScene = preload("uid://ppb3j75m8n8o")
@export var anim_name: String = "fire_ball"

@export_group("显示")
@export var id: StringName = &"fireball"
@export var display_name := "火球术"
@export var icon: Texture2D
@export var frame_offset := Vector2(-50, 0)        ## 对齐偏移

@export var description_lv1: String = "火球术lv1"
@export var description_lv2: String = "火球术lv2"
@export var description_lv3: String = "火球术lv3"
var description_by_level: Array:
	get:
		return [description_lv1, description_lv2, description_lv3]

@export_group("玩法")
@export var element := "fire"          # 对应 TerrainTable 的法术系
@export var cur_max_level: int = 3     # 当前解锁的最高法术等级

@export var cast_time := 0.15
@export var damage := 15

## 三级法力值消耗表
@export var mana_cost_lv1 := 10
@export var mana_cost_lv2 := 20
@export var mana_cost_lv3 := 30
var mana_cost_by_level: Array:
	get:
		return [mana_cost_lv1, mana_cost_lv2, mana_cost_lv3]

## 三级影响地块表
@export var aoe_area: Dictionary[Vector2i, Array] = {
	Vector2i(-1, -1): ["fire", 1], Vector2i(-1, 0): ["fire", 1], Vector2i(-1, 1): ["fire", 1],
	Vector2i( 0, -1): ["fire", 1], Vector2i( 0, 0): ["fire", 1], Vector2i( 0, 1): ["fire", 1],
	Vector2i( 1, -1): ["fire", 1], Vector2i( 1, 0): ["fire", 1], Vector2i( 1, 1): ["fire", 1],
}
@export var aoe_area_lv2: Dictionary[Vector2i, Array] = {
	Vector2i(-1, -1): ["fire", 1], Vector2i(-1, 0): ["fire", 1], Vector2i(-1, 1): ["fire", 1],
	Vector2i( 0, -1): ["fire", 1], Vector2i( 0, 0): ["fire", 1], Vector2i( 0, 1): ["fire", 1],
	Vector2i( 1, -1): ["fire", 1], Vector2i( 1, 0): ["fire", 1], Vector2i( 1, 1): ["fire", 1],
}
@export var aoe_area_lv3: Dictionary[Vector2i, Array] = {
	Vector2i(-1, -1): ["fire", 1], Vector2i(-1, 0): ["fire", 1], Vector2i(-1, 1): ["fire", 1],
	Vector2i( 0, -1): ["fire", 1], Vector2i( 0, 0): ["fire", 1], Vector2i( 0, 1): ["fire", 1],
	Vector2i( 1, -1): ["fire", 1], Vector2i( 1, 0): ["fire", 1], Vector2i( 1, 1): ["fire", 1],
}
var aoe_area_by_level: Array:
	get:
		return [aoe_area, aoe_area_lv2, aoe_area_lv3]

## 三级产生因子表
@export var create_factor_lv1: Dictionary[String, int] = {"fire_factor": 2} 
@export var create_factor_lv2: Dictionary[String, int] = {"fire_factor": 2} 
@export var create_factor_lv3: Dictionary[String, int] = {"fire_factor": 2} 
var create_factor_by_level: Array:
	get:
		return [create_factor_lv1, create_factor_lv2, create_factor_lv3]

@export_group("音效")
@export var cast_sfx: AudioStream
@export var hit_sfx: AudioStream
