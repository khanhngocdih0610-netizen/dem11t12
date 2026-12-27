# StateMachine + Quest/Clue + Ending
extends Node
signal say(t)
signal ended(t)
enum S{MENU,PLAY,PAUSE,END}
var state=S.MENU
var data={}
func new_game(from={}):
	data={"sanity":100.0,"battery":100.0,"step":0,"secrets":[],"pos":[-3,0,3],"yaw":0.0}
	data.merge(from,true)
	data.step=int(data.step)
	data.secrets=data.secrets.map(func(i): return int(i))
func end(kind):
	if state==S.END: return
	state=S.END
	ended.emit({"am":"KẾT 1 – ÁM ẢNH\nQuạt vẫn quay. Có người đang đếm đến bốn.",
	"thoat":"KẾT 2 – THOÁT THÂN\nBạn chạy khỏi nhà trọ và không dám quay lại.",
	"phoi":"KẾT 3 – PHƠI BÀY\nBa trang rách đủ làm bằng chứng. Công an mở giếng. Ba cô gái được về nhà."}[kind])
