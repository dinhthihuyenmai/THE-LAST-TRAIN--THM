class_name Passenger
extends MeshInstance3D
## Hành khách đã lên tàu: ảnh 2D luôn quay về camera trong toa 3D.

func setup(id: String) -> void:
	var tex: Texture2D = load("res://assets/characters/%s/idle.png" % id)
	var m: Array = Girl.META[id]
	var h: float = 1.64 * tex.get_height() / (m[1] - m[0])
	var quad := QuadMesh.new()
	quad.size = Vector2(h * tex.get_width() / tex.get_height(), h)
	quad.center_offset = Vector3(0, h * (float(m[1]) / tex.get_height() - 0.5), 0)
	mesh = quad
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mat.albedo_color = Color(0.95, 0.88, 0.84)
	material_override = mat
