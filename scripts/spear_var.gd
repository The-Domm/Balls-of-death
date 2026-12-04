class_name SpearVariables
extends RefCounted

var spear_owner: Node2D
var max_health: int
var spear_sprite: Texture2D

func _init(spear_owner: Node2D = null, max_health: int = 2, spear_sprite: Texture2D = null) -> void:
	self.spear_owner = spear_owner
	self.max_health = max_health
	self.spear_sprite = spear_sprite
