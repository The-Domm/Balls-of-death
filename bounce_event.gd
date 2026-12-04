
extends RefCounted

class_name  BounceEvent
var time:int
var pos:Vector2
var pre_vel:Vector2
var projectile:CharacterBody2D

func _init(time:int,pos:Vector2,pre_vel:Vector2,projectile:CharacterBody2D):
	self.time=time
	self.pos=pos
	self.pre_vel=pre_vel
	self.projectile=projectile
