extends RefCounted
const Devices=preload("../input/input_manager.gd")
const DEFAULT={"dead":0.2,"icons":0,"music":0.64,"fx":0.8,"vibrate":true,"power":0.7,"resolution":0,"window":0,"vsync":true,"cap":60,"quality":1,"shadow":1,"particles":true,"language":"简体中文","mapping":Devices.DEFAULT,"solo":false}
var settings=DEFAULT.duplicate(true)
var unlocked=1
var results={}
var path="user://forest.cfg"

func restore():
	var f=ConfigFile.new()
	if f.load(path)!=OK: return
	unlocked=clampi(f.get_value("game","unlock",1),1,5)
	results=f.get_value("game","best",{})
	for k in DEFAULT:
		settings[k]=f.get_value("settings",k,DEFAULT[k])
func flush():
	var f=ConfigFile.new()
	f.set_value("game","unlock",unlocked)
	f.set_value("game","best",results)
	for k in settings: f.set_value("settings",k,settings[k])
	if f.save(path)!=OK: push_warning("存档写入失败")
func award(s):
	var n=s.index
	var stars=1+int(s.clock<=s.data.par)+int(s.counts==s.total)
	var old=results.get(n,[0,999999,0,0])
	results[n]=[max(old[0],stars),min(old[1],s.clock),max(old[2],s.counts[0]),max(old[3],s.counts[1])]
	unlocked=max(unlocked,min(n+1,5))
	flush()
	return stars
