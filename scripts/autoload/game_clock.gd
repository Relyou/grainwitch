# game_clock.gb (Autoload)
# 天数 + 日结算调度
# ======= 优先级约定： ======
# 优先级	层	例子
## 0	环境	潮汐、天气
## 10	世界模拟	作物、设施、NPC 日程
## 90	玩家状态	魔力、体力
## 100	表现	UI、音效
extends Node

# 日期计数
var day: int = 1

# 优先级表
var _handlers: Array = []  # [{priority, fn}]

# 日更新事项注册
func register_day_handler(fn: Callable, priority: int = 50):
	_handlers.append({"priority": priority, "fn": fn})
	_handlers.sort_custom(func(a, b): return a["priority"] < b["priority"])

func advance_day() -> void:
	day += 1
	for h in _handlers:
		h["fn"].call(day)
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("test_day_advance"):
		advance_day()

		
