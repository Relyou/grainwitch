# factor_inventory.gd
class_name FactorInventory
extends Resource

@export var fire_factor: FactorData = preload("uid://de7508v843tfa")
@export var ice_factor: FactorData = preload("uid://dmtuajuyfijyw")
@export var water_factor: FactorData
@export var earth_factor: FactorData
@export var wind_factor: FactorData

# 从 name 到 FactorData 的映射表
var ALL: Dictionary[String, FactorData] = {
	"fire_factor": fire_factor,
	"ice_factor": ice_factor
}
