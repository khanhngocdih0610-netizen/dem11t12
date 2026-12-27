# The gioi (phong tro, nha chu tro, vuon, ngo) + cot truyen 5 chuong
extends Node3D
# [vi tri, model, muc tieu, loi ke]
const STEPS=[
[Vector3(-1,0,1),"fan","Kiểm tra cái quạt","Phích đã rút từ tối qua. Quạt vẫn quay. Dưới đế có khắc: LAN – phòng số 2."],
[Vector3(-5,.78,4),"diary","Đọc cuốn sổ trên bàn","Nhật ký của Lan, người thuê trước: 'Đêm nào bà chủ cũng đứng ngoài cửa đếm: một, hai, ba...'"],
[Vector3(-4.2,.05,1.5),"diary","Tìm quanh giường","Dưới giường là chìa khóa và mảnh giấy: 'Nếu tôi không về, hãy ra giếng.' Cửa phòng đã mở được."],
[Vector3(5,0,-7),"well","Ra giếng ngoài vườn","Trên thành giếng có chiếc kẹp tóc. Dưới đáy vọng lên: '...gốc cây...'"],
[Vector3(-5.6,.05,-8),"diary","Đào dưới gốc cây","Hộp thiếc: ảnh ba cô gái, cả ba từng thuê phòng 2. Kèm chìa khóa nhà chủ trọ."],
[Vector3(1.2,0,-1.2),"motorbike","Xem chiếc xe máy cũ","Xe của Lan. Vé gửi xe ghi ngày đi, nhưng xe chưa từng rời khỏi đây."],
[Vector3(5,0,4.4),"altar","Xem bàn thờ bà chủ","Sau di ảnh đứa con gái bà chủ là ba tờ giấy ghi ngày sinh của ba người thuê."],
[Vector3(1,0,4.4),"wardrobe","Mở tủ bà chủ","Sổ thu tiền trọ: Lan vẫn 'đóng tiền' hằng tháng sau khi mất tích. Có chìa cổng."],
[Vector3(-11,0,-18.9),"door","Gõ cửa nhà hàng xóm","Giọng ông già: 'Bà ấy mất con, rồi tin thầy bói: mượn tuổi người sống. Ra miếu đầu ngõ.'"],
[Vector3(14,0,-15),"shrine","Đến miếu cuối ngõ","Trong bát hương là lá bùa ghi tên BẠN. Ngày làm lễ: đêm nay."],
[Vector3(5,0,-7),"well","Quay lại giếng","Bạn thả lá bùa xuống. Tiếng đếm dừng ở 'ba'. 'Về phòng đi, trước khi bà ấy đếm đến bốn.'"],
[Vector3(-1,0,1),"fan","Về phòng, tắt quạt",""]]
const SECRETS=[[Vector3(7,.05,-2),"Trang rách 1: hóa đơn mua thuốc ngủ, người mua là bà chủ."],
[Vector3(5.2,.05,1),"Trang rách 2: sơ đồ giếng và ngày lấp."],
[Vector3(-17,.05,-13.5),"Trang rách 3: đơn trình báo của hàng xóm chưa kịp gửi."]]
var items=[]
var doors=[]
var blades:Node3D
var ghost:Node3D
var glow:=OmniLight3D.new()
var timer=15.0
func model(n,pos,rot=0.0)->Node3D:
	var m=load("res://assets/models/%s.glb"%n).instantiate()
	m.position=pos
	m.rotation.y=rot
	add_child(m)
	return m
func solid(pos,size):
	var b=StaticBody3D.new()
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=size
	b.add_child(c)
	b.position=pos
	add_child(b)
	return b
func block(pos,size,tex):
	var b=solid(pos,size)
	var m=MeshInstance3D.new()
	m.mesh=BoxMesh.new()
	m.mesh.size=size
	var mt=StandardMaterial3D.new()
	mt.albedo_texture=load("res://assets/textures/%s.png"%tex)
	mt.uv1_triplanar=true
	mt.uv1_world_triplanar=true
	m.material_override=mt
	b.add_child(m)
func wall(x1,z1,x2,z2,h=2.8,tex="plaster"):
	block(Vector3((x1+x2)/2.0,h/2.0,(z1+z2)/2.0),Vector3(abs(x2-x1)+.2,h,abs(z2-z1)+.2),tex)
func light(pos,col,r,e=1.0):
	var l=OmniLight3D.new()
	l.position=pos
	l.light_color=Color(col)
	l.omni_range=r
	l.light_energy=e
	add_child(l)
func _ready():
	var w=WorldEnvironment.new()
	var e=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("0b0e16")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("6c7088")
	e.ambient_light_energy=.55
	e.fog_enabled=true
	e.fog_light_color=Color("141821")
	e.fog_density=.035
	w.environment=e
	add_child(w)
	var moon=DirectionalLight3D.new()
	moon.rotation=Vector3(-.9,.5,0)
	moon.light_color=Color("8a9ac0")
	moon.light_energy=.35
	add_child(moon)
	block(Vector3(0,-.15,2.5),Vector3(12,.3,5),"tile")
	block(Vector3(0,-.15,-6),Vector3(40,.3,12),"dirt")
	block(Vector3(0,-.15,-16),Vector3(40,.3,8),"road")
	block(Vector3(0,2.95,2.5),Vector3(12.4,.2,5.4),"roof")
	for s in [[-6,0,-6,5],[6,0,6,5],[0,0,0,5],[-6,5,6,5],[-6,0,-3.6,0],[-2.4,0,0,0],[0,0,2.4,0],[3.6,0,6,0]]:
		wall(s[0],s[1],s[2],s[3])
	for s in [[-8,0,-6,0],[6,0,8,0],[-8,0,-8,-12],[8,0,8,-12],[-8,-12,-1,-12],[1,-12,8,-12],[-20,-12,-8,-12],[8,-12,20,-12],[-20,-12,-20,-20],[20,-12,20,-20],[-20,-20,20,-20]]:
		wall(s[0],s[1],s[2],s[3],2.0,"brick")
	for d in [[Vector3(-3,0,0),2],[Vector3(3,0,0),4],[Vector3(0,0,-12),7]]:
		var body=solid(d[0]+Vector3(0,1,0),Vector3(1.2,2,.1))
		doors.append([model("door",d[0]),body,d[1]])
	for f in [["bed",Vector3(-5,0,1.4),Vector3(1.1,.7,1.9)],["table",Vector3(-5,0,4),Vector3(1,.8,.6)],["wardrobe",Vector3(-1,0,4.5),Vector3(1.1,1.8,.5)]]:
		model(f[0],f[1])
		solid(f[1]+Vector3(0,f[2].y/2,0),f[2])
	for p in [Vector3(-6,0,-8.5),Vector3(6.5,0,-10),Vector3(-4,0,-3),Vector3(17,0,-18),Vector3(-16,0,-18)]:
		model("tree",p)
		solid(p+Vector3(0,1,0),Vector3(.45,2,.45))
	for x in [-11,-3,5]:
		model("house",Vector3(x,0,-20.5))
		solid(Vector3(x,1.5,-20.5),Vector3(5,3,3))
	for x in [-10,6]:
		model("lamppost",Vector3(x,0,-12.6))
		light(Vector3(x,3,-13),"ffb45a",8,1.4)
	light(Vector3(-3,2.5,2.5),"d8c98a",5,.9)
	light(Vector3(3,2.5,2.5),"c0603a",5,.7)
	for i in STEPS.size():
		if i==11: continue
		var s=STEPS[i]
		if i==10: continue
		var rot=PI if s[1]=="altar" or s[1]=="wardrobe" else 0.0
		model(s[1],s[0],rot)
		if s[1]=="fan":
			blades=model("blades",s[0]+Vector3(0,1.14,.13))
	for p in [Vector3(1,.9,4.4),Vector3(5,.6,4.4)]:
		solid(p,Vector3(1,1.2,.45))
	glow.light_color=Color("ff5030")
	glow.omni_range=1.6
	add_child(glow)
	for i in SECRETS.size():
		var m=model("diary",SECRETS[i][0],i*1.3)
		items.append(m)
		m.visible=i not in Game.data.secrets
	ghost=model("ghost",Vector3(0,-9,0))
	refresh()
	Snd.play("hum")
	Snd.play("fan")
func refresh():
	for d in doors:
		var open=Game.data.step>d[2]
		d[0].visible=not open
		d[1].process_mode=Node.PROCESS_MODE_DISABLED if open else Node.PROCESS_MODE_INHERIT
	if Game.data.step<STEPS.size():
		glow.position=STEPS[Game.data.step][0]+Vector3(0,1.3,.2)
func objective()->String:
	return STEPS[min(Game.data.step,STEPS.size()-1)][2]
func use(from:Vector3,dir:Vector3):
	var d=Game.data
	for i in SECRETS.size():
		if i not in d.secrets and aimed(from,dir,SECRETS[i][0]):
			d.secrets.append(i)
			items[i].hide()
			Snd.play("tape")
			Game.say.emit(SECRETS[i][1])
			return
	var s=STEPS[d.step]
	if not aimed(from,dir,s[0]+Vector3(0,.7 if s[0].y<.5 else 0.0,0)):
		Game.say.emit("Chưa có gì ở đây. Việc cần làm: "+s[2])
		return
	Settings.buzz()
	if d.step==STEPS.size()-1:
		Snd.stop("fan")
		Game.end("phoi" if d.secrets.size()==3 else "thoat")
		return
	d.step+=1
	d.pos=[from.x,0,from.z]
	d.sanity=min(100.0,d.sanity+8)
	Snd.play("tape")
	Game.say.emit(s[3])
	Save.write(0,d)
	refresh()
func aimed(from,dir,target)->bool:
	var v=target-from
	var flat=Vector2(v.x,v.z)
	return flat.length()<2.4 and Vector2(dir.x,dir.z).normalized().dot(flat.normalized())>.7
func _process(t):
	if Game.state!=Game.S.PLAY: return
	blades.rotation.z+=t*14
	Game.data.sanity-=t*.07
	glow.light_energy=.6+sin(Time.get_ticks_msec()*.004)*.4
	var cam=get_viewport().get_camera_3d()
	if ghost.position.y>-1:
		ghost.look_at(Vector3(cam.global_position.x,0,cam.global_position.z))
		if ghost.position.distance_to(cam.global_position)<4:
			ghost.position.y=-9
			Game.data.sanity-=12
			Snd.play("scare")
			Settings.buzz(250)
	timer-=t
	if timer<0:
		timer=randf_range(15,30)
		if Game.data.step>2 and randf()<.6:
			var p=cam.global_position-cam.global_basis.z*8
			ghost.position=Vector3(clamp(p.x,-18,18),0,clamp(p.z,-18,-2))
		else:
			Snd.play("knock")
			Game.say.emit("Một... hai... ba...")
	if Game.data.sanity<=0: Game.end("am")
