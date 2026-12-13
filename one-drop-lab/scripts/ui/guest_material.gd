class_name GuestMaterial
extends RefCounted

static var _shader: Shader


static func for_hue(hue_shift: float) -> ShaderMaterial:
	if _shader == null:
		_shader = load("res://art/shaders/hue_shift.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	mat.set_shader_parameter("hue_shift", hue_shift)
	return mat
