# spell_list 法术资源列表
@tool
class_name SpellList
extends Resource

const FIRE_BALL = preload("uid://10ccaylbtkuo")
const ICE_LANE = preload("uid://smoreudrwc3k")
const WHIRL_POOL = preload("uid://68hhp0qcldbs")

# 全部法术，顺序就是轮盘里的顺序
const ALL: Array[SpellData] = [FIRE_BALL, ICE_LANE, WHIRL_POOL]
