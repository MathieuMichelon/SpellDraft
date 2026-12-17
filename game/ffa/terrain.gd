extends RefCounted

var vertices := []
var covers := []
var spawns := []
var ore := []
var camps := []
var normals := []
var radius: float

func _init(data: Dictionary) -> void:
	radius = data.cover_radius
	for key in ["vertices","covers","spawns","ore","camps"]:
		for pair in data[key]:
			get(key).append(Vector2(pair[0],pair[1]))
	ore.append(Vector2.ZERO)
	for i in 5:
		normals.append((vertices[(i+1)%5]-vertices[i]).orthogonal().normalized())

func clamp_point(p: Vector2, margin := 0.38) -> Vector2:
	for i in 5:
		var n: Vector2 = normals[i]
		p -= n*maxf(0,(p-vertices[i]).dot(n)+margin)
	for c in covers:
		if p.distance_squared_to(c)<pow(radius+margin,2):
			p = c + ((p-c).normalized() if p!=c else Vector2.RIGHT)*(radius+margin)
	return p

# Premier contact du segment avec un côté ou un pilier. Direction unitaire.
func trace(p: Vector2, dir: Vector2, length: float, margin := 0.0) -> Dictionary:
	var normal := Vector2.ZERO
	for i in 5:
		var n: Vector2 = normals[i]
		var dot := dir.dot(n)
		if dot<=0: continue
		var distance := (n.dot(vertices[i]-p)-margin)/dot
		if distance <= length:
			length = maxf(distance,0)
			normal = n
	for c in covers:
		var offset: Vector2 = c-p
		var along := offset.dot(dir)
		if along<=0: continue
		var h := (radius+margin)**2-offset.length_squared()+along*along
		if h<0: continue
		var distance := maxf(0,along-sqrt(h))
		if distance<=length:
			length = distance
			normal = (p+dir*length-c).normalized()
	return {"distance":length,"normal":normal}

func steer(p: Vector2, target: Vector2, margin := 0.55) -> Vector2:
	var dir := p.direction_to(target)
	var hit := trace(p,dir,minf(p.distance_to(target),5.0),margin)
	if hit.normal==Vector2.ZERO: return dir
	var tangent: Vector2 = hit.normal.orthogonal()
	if tangent.dot(dir)<0: tangent = -tangent
	return (tangent+hit.normal*0.12).normalized()
