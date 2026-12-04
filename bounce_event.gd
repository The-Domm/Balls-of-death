
extends RefCounted

class_name  BounceEvent
enum Type { SPAWN, BOUNCE, DEATH }
var time:int
var pos:Vector2
var pre_vel:Vector2
var projectile:CharacterBody2D
var type: Type
func _init(type:Type,time:int,pos:Vector2,pre_vel:Vector2,projectile:CharacterBody2D):
	self.type =type
	self.time=time
	self.pos=pos
	self.pre_vel=pre_vel
	self.projectile=projectile
	
