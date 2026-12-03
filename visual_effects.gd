class_name VisualEffects
extends RefCounted

const GRAYSCALE_SHADER = preload("res://enemy.gdshader")

# Call this from ANY script on ANY Sprite2D, AnimatedSprite2D, TextureRect, etc.
static func set_grayscale(target: CanvasItem, is_on: bool) -> void:
	if not target:
		return
		
	if is_on:
		if not target.material is ShaderMaterial:
			var mat := ShaderMaterial.new()
			mat.shader = GRAYSCALE_SHADER
			target.material = mat
		target.material.set_shader_parameter("amount", 1.0)
	else:
		target.material = null
