class_name TerrainTable
extends RefCounted

## 地块转换表
##
## 结构：地形 → 法术系 → 结果数组
##     "water"   [水1, 水2, 水3]
##     "fire"    [火1, 火2, 火3]
##     "restore" [土1, 土2, 土3]
##     "till"    [耕种土1, 耕种土2]
##
## 基础规则：
##   1. 数组索引 = 法术等级 - 1
##   2. 结果等于自身 = 无变化
##   3. 某个法术系整块不写 = 该系对此地形全部无变化

const TABLE := {

	# ============ 基础地表 ============

	"wasteland": {
		"water":   ["wasteland_w1", "mud_w2", "mud_w3"],
		"fire":    ["lava_1", "lava_2", "lava_3"],
		"restore": ["wasteland", "wasteland", "wasteland"],
		"till":    ["topsoil_1", "topsoil_2"],
	},

	"grassland": {
		# 水1 对草地无效（草地吸水，不显积水）
		"water":   ["grassland", "grassland_w2", "mud_w3"],
		# 火1 只烧掉草皮，不升温
		"fire":    ["wasteland", "lava_1", "lava_2"],
		"restore": ["grassland", "grassland", "grassland"],
		"till":    ["topsoil_1", "topsoil_2"],
	},

	"topsoil_1": {
		"water":   ["topsoil_w1", "mud_w2", "mud_w3"],
		"fire":    ["wasteland", "lava_1", "lava_2"],
		"restore": ["topsoil_1", "topsoil_1", "topsoil_1"],
		"till":    ["topsoil_1", "topsoil_2"],
	},

	"topsoil_2": {
		# 免疫 1~2 级，3 级击穿
		"water":   ["topsoil_2", "topsoil_2", "mud_w3"],
		"fire":    ["topsoil_2", "topsoil_2", "lava_3"],
		"restore": ["topsoil_2", "topsoil_2", "wasteland"],
		"till":    ["topsoil_2", "topsoil_2"],
	},

	# ============ 积水 1 级 ============

	"wasteland_w1": {
		"water":   ["wasteland_w1", "mud_w2", "mud_w3"],
		"fire":    ["wasteland", "lava_1", "lava_2"],
		"restore": ["wasteland", "wasteland", "wasteland"],
		"till":    ["mud_w1", "topsoil_2"],
	},

	"grassland_w1": {
		"water":   ["grassland_w1", "grassland_w2", "mud_w3"],
		# 湿草不燃：火1 只排水
		"fire":    ["grassland", "lava_1", "lava_2"],
		"restore": ["grassland", "grassland", "grassland"],
		"till":    ["topsoil_1", "topsoil_2"],
	},

	"topsoil_w1": {
		# 原表缺这一行，以下按 topsoil_1 + 水1 的规律推得，待你确认
		"water":   ["topsoil_w1", "mud_w2", "mud_w3"],
		"fire":    ["topsoil_1", "lava_1", "lava_2"],
		"restore": ["topsoil_1", "topsoil_1", "topsoil_1"],
		"till":    ["topsoil_1", "topsoil_2"],
	},

	"grassland_w2": {
		"water":   ["grassland_w2", "grassland_w2", "mud_w3"],
		# 火2 排干 2 级水后回到草地；火3 剩余 1 级热量 → 板结②
		"fire":    ["grassland_w1", "grassland", "hardrock"],
		"restore": ["grassland_w1", "grassland", "grassland"],
		"till":    ["grassland_w2", "grassland_w2"],
	},

	# ============ 淤泥（积水 1~3 级） ============

	"mud_w1": {
		"water":   ["mud_w1", "mud_w2", "mud_w3"],
		"fire":    ["wasteland", "lava_1", "lava_2"],
		"restore": ["wasteland", "wasteland", "wasteland"],
		"till":    ["mud_w1", "topsoil_2"],
	},

	"mud_w2": {
		"water":   ["mud_w2", "mud_w2", "mud_w3"],
		# 排干 2 级 → 板结①（淤泥完全排干）
		"fire":    ["mud_w1", "hardrock", "hardrock"],
		"restore": ["mud_w1", "wasteland", "wasteland"],
		"till":    ["mud_w2", "mud_w2"],
	},

	"mud_w3": {
		"water":   ["mud_w3", "mud_w3", "mud_w3"],
		"fire":    ["mud_w2", "mud_w1", "hardrock"],
		"restore": ["mud_w2", "mud_w1", "wasteland"],
		"till":    ["mud_w3", "mud_w3"],
	},

	# ============ 熔岩（火 1~3 级） ============

	"lava_1": {
		# 1 级熔岩不到淬火门槛（需 ≥2 级），浇水只是降温
		"water":   ["wasteland", "wasteland_w1", "mud_w2"],
		"fire":    ["lava_1", "lava_2", "lava_3"],
		"restore": ["wasteland", "wasteland", "wasteland"],
		# 一级极端地形可被高级耕种直接救回
		"till":    ["lava_1", "topsoil_2"],
	},

	"lava_2": {
		# 水2 淬火 → 硬岩
		"water":   ["lava_1", "hardrock", "hardrock"],
		"fire":    ["lava_2", "lava_2", "lava_3"],
		"restore": ["lava_1", "wasteland", "wasteland"],
		"till":    ["lava_2", "lava_2"],
	},

	"lava_3": {
		"water":   ["lava_2", "lava_1", "hardrock"],
		"fire":    ["lava_3", "lava_3", "lava_3"],
		"restore": ["lava_2", "lava_1", "wasteland"],
		"till":    ["lava_3", "lava_3"],
	},

	# ============ 硬岩 ============

	"hardrock": {
		# 不吸水、不燃烧；只能被土2 以上清除
		"water":   ["hardrock", "hardrock", "hardrock"],
		"fire":    ["hardrock", "hardrock", "hardrock"],
		"restore": ["hardrock", "wasteland", "wasteland"],
		"till":    ["hardrock", "hardrock"],
	},

}

# ====== 转换查询 ======
## from 地形 + element 系 + level 级 → 结果地形。

static func resolve(from: String, element: String, level: int) -> String:
	var row: Dictionary = TABLE.get(from, {})   # 目标地形表
	var col: Array = row.get(element, [])       # 目标地形
	## 该系对此地形无变化时返回 from 自身。
	if col.is_empty():
		return from
	var idx := clampi(level - 1, 0, col.size() - 1)
	var result: String = col[idx]
	return from if result == "" else result


## 从名字后缀读积水等级："grassland_w2" → 2，"wasteland" → 0。
## 给积水 shader 用，不用额外存字段。
static func water_level(terrain: String) -> int:
	var i := terrain.rfind("_w")
	return 0 if i < 0 else terrain.substr(i + 2).to_int()


# ============================================================
# 启动校验（仅 debug 构建）
# ============================================================

static func _static_init() -> void:
	if not OS.is_debug_build():
		return
	validate()


## 检查表的完整性：行名拼写、法术系名、数组长度、结果名拼写。
## 改完表想立刻验证时也可以手动调用。
static func validate() -> void:
	var known := {}
	for n in TerrainTypes.ALL:
		known[n] = true

	var errors := 0
	for from_name in TABLE:
		if not known.has(from_name):
			push_error("[TerrainTable] 未知行名：" + from_name)
			errors += 1

		var row: Dictionary = TABLE[from_name]
		for element in row:
			if element not in ["water", "fire", "restore", "till"]:
				push_error("[TerrainTable] 未知法术系 %s（行 %s）" % [element, from_name])
				errors += 1

			var col: Array = row[element]
			var expect := 2 if element == "till" else 3
			if col.size() != expect:
				push_error("[TerrainTable] %s.%s 长度应为 %d，实际 %d"
					% [from_name, element, expect, col.size()])
				errors += 1

			for to_name in col:
				if not known.has(to_name):
					push_error("[TerrainTable] 未知结果地形：%s（行 %s）"
						% [str(to_name), from_name])
					errors += 1

	if errors == 0:
		print("[TerrainTable] 校验通过，共 %d 行" % TABLE.size())
