;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0

#Include System.ahk
#Include Script.ahk
#Include Void.ahk
#Include MessageQueue.ahk
#Include SecureUserSettings.ahk
#Include SecureSessionSettings.ahk

F7::Script.Exit()

Script.Globals["SettingsFile"] := "SettingsTest.ini"
;SettingsFile := Script.Globals["SettingsFile"]

class UserConfig extends SecureUserSettings {
	file => Script.Globals["SettingsFile"]
}

class SessionConfig extends SecureSessionSettings {
	file => Script.Globals["SettingsFile"]
}

; create the queue
Queue := MessageQueue.PRIORITY()
;submit messages to it
Queue.Submit({msg:"foo"}) ; default priority
Queue.Submit({msg:"foo3"},Priority := 3)
Queue.Submit({msg:"foo4"},Priority := 3)
Queue.Submit({msg:"foo5"},Priority := 4)
Queue.Submit({msg:"foo2"},Priority := 2)
;get next  message
Content := Queue.get()
;show the msg
Msgbox(Content.msg) ; foo3
;process the rest of the queue
; should see foo2 then foo
while(Queue.Available()){
	Content := Queue.get()
	;show the msg
	Msgbox(Content.msg)
}

Config := UserConfig()
Session := SessionConfig()

Config.Set("1","One")
Config.Set("2","Two")
Config.Set("3","Three")
Config.Set("4","Four")
Config.Set("5","Five")

Session.Set("1","One")
Session.Set("2","Two")
Session.Set("3","Three")
Session.Set("4","Four")
Session.Set("5","Five")

MsgBox(
	System.Get("SM_CXICONSPACING") "`n`n"
	Config.Get("4") "`n`n"
	System.GenerateUUID() "`n`n"
	System.GenerateUUID() "`n`n"
	System.GenerateUUID() "`n`n"
	)

Config.Remove("3")

Script.ListVars()
Script.Pause()
Script.Exit()
