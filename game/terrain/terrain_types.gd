class_name TerrainTypes
extends RefCounted

## 地块名称常量。
## 用 String 而不是 int：存档、日志、xlsx 表头能直接对应，不用查对照表。

# ====== 基础地表 ======
const WASTELAND := "wasteland"        # 荒地（默认地形）
const GRASSLAND := "grassland"        # 草地
const TOPSOIL_1 := "topsoil_1"        # 沃土
const TOPSOIL_2 := "topsoil_2"        # 沃土2（魔力覆盖的肥田）

# ====== 积水地表 ======
const WASTELAND_W1 := "wasteland_w1"  # 积水1荒地
const GRASSLAND_W1 := "grassland_w1"  # 积水1草地
const GRASSLAND_W2 := "grassland_w2"  # 积水2草地
const TOPSOIL_W1 := "topsoil_w1"      # 积水1沃土（原表缺这行，待确认）
const MUD_W1 := "mud_w1"              # 淤泥 = 积水1淤泥，不渲染水面
const MUD_W2 := "mud_w2"              # 积水2淤泥
const MUD_W3 := "mud_w3"              # 积水3，表面层不可见

# ====== 火元素地表 ======
const LAVA_1 := "lava_1"              # 熔岩地1（美术画成龟裂焦土）
const LAVA_2 := "lava_2"              # 熔岩地2
const LAVA_3 := "lava_3"              # 熔岩地3

# === 特殊地表 ======
const HARDROCK := "hardrock"          # 硬岩（永久地形）
const EMPTY := "empty"                # 地图外 / 无地形

## 默认地形：字典里查不到时就是荒地
const DEFAULT := WASTELAND

## 全部合法名称表
const ALL := [
	WASTELAND, GRASSLAND, TOPSOIL_1, TOPSOIL_2,
	WASTELAND_W1, GRASSLAND_W1, GRASSLAND_W2, TOPSOIL_W1,
	MUD_W1, MUD_W2, MUD_W3,
	LAVA_1, LAVA_2, LAVA_3,
	HARDROCK, EMPTY,
]
