# inventory.gd
class_name Inventory
extends Resource

# 库存数据更新信号
signal inventory_update

# 定义一个Slot类型的数组slots，默认空数组，也就是背包容器
@export var slots: Array[Slot]

# ====== 仓储存取 ======
# 取物
func take_slot(_index: int, _count: int = -1) -> Slot:
	if _index < 0 or _index >= slots.size():
		push_warning("inventory: 取物的范围出错")
		return null

	var _slot := slots[_index]
	if _slot == null or _slot.item == null:
		return null

	var _num := _slot.count if _count < 0 else mini(_count, _slot.count)
	var _out := Slot.new()
	_out.item = _slot.item
	_out.count = _num
	_slot.count -= _num
	if _slot.count <= 0:
		slots[_index] = null
	inventory_update.emit()
	return _out

# 存物,返回值为该格子的多出物品
## 交换时，返回格子上原物品
## 添加时，返回null或超出堆叠上限的物品
func put_slot(_index: int, _stack: Slot, _count:int = -1) -> Slot:
	if _index < 0 or _index >= slots.size():
		push_warning("inventory: 取物的范围出错")
		return null

	var _old := slots[_index]

	# 1：原物品与放入物品相同，堆叠
	if _old and _old.item.id == _stack.item.id:
		
		var _add_num = min(_old.item.max_stack - _old.count, _stack.count)
		_add_num = min(_add_num, _count) if _count > 0 else _add_num
		slots[_index].count += _add_num
		_stack.count -= _add_num
		if _stack.count == 0:
			_stack = null
		inventory_update.emit()
		return _stack
	# 2：原物品为空或与放入物品不同，交换
	else:
		slots[_index] = _stack
		inventory_update.emit()
		return _old
	
	push_error("inventory: 不应该执行到这里")
	return _old
# =====================


"""
# 往库存中添加物品，支持指定格子，或是默认从小到大,返回值为未存进去的slot
func add_slot(_slot: Slot, _slot_index: int = -1) -> Slot:
	# 存入物品存在
	if _slot == null or _slot.item == null or _slot.count <= 0:
		return null
		
	# _slot_index >= 0 ：指定格子
	if _slot_index >= 0:
		# 格子范围超出，直接退回
		if _slot_index >= slots.size():
			push_warning("目标格子超出范围")
			return _slot
		# 仓储格子为空
		var t := slots[_slot_index]
		if t == null or t.item == null:
			slots[_slot_index] = _slot
			inventory_update.emit()
			return null
		# 目标仓储格子物品与传入物品相同
		if t.item.id == _slot.item.id:
			var put := mini(t.item.max_stack - t.count, _slot.count)
			t.count += put
			_slot.count -= put
			inventory_update.emit()
			return null if _slot.count == 0 else _slot
		return _slot

	# _slot_index < 0 ：默认从小到大
	for i in slots.size():
		var s := slots[i]
		# 仓储格子为空,直接插入
		if s == null or s.item == null:
			slots[i] = _slot
			inventory_update.emit()
			return null
		# 仓储格子物品和传入物品相同
		if s.item.id == _slot.item.id and s.count < s.item.max_stack:
			var put := mini(s.item.max_stack - s.count, _slot.count)
			s.count += put
			_slot.count -= put
			if _slot.count == 0:
				inventory_update.emit()
				return null
	inventory_update.emit()
	return _slot

# 移除物品，返回值为未成功移除的slot
func remove_slot(_slot: Slot, _slot_index: int = -1) -> Slot:
		# 存入物品存在
	if _slot == null or _slot.item == null or _slot.count <= 0:
		return null

	# _slot_index >= 0 ：指定格子
	if _slot_index >= 0:
		# 格子范围超出，直接退回
		if _slot_index >= slots.size():
			push_warning("目标格子超出范围")
			return _slot
		# 仓储格子为空,去除失败
		var t := slots[_slot_index]
		if t == null or t.item == null:
			return _slot
			# 没删，不更新
			## inventory_update.emit()
		# 目标仓储格子物品与传入物品相同
		if t.item.id == _slot.item.id:
			var put := mini(t.count, _slot.count)
			t.count -= put
			if t.count == 0:
				slots[_slot_index] = Slot.new()
			_slot.count -= put
			inventory_update.emit()
			return null if _slot.count == 0 else _slot
		inventory_update.emit()
		return _slot

	# _slot_index < 0 ：默认从小到大
	for i in slots.size():
		var s := slots[i]
		# 槽位不空
		if !s or !s.item:
			continue 
		# 仓储格子物品和传入物品相同
		if s.item.id != _slot.item.id:
			continue
			
		var put := mini(s.count, _slot.count)
		s.count -= put
		if s.count == 0:
			slots[i] = Slot.new()
		_slot.count -= put
		if _slot.count == 0:
			inventory_update.emit()
			return null
	inventory_update.emit()
	return _slot
"""
