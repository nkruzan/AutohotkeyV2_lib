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

Queue := MessageQueue.PRIORITY()
Queue.Submit("QueueItem1") ; default priority
Queue.Submit("QueueItem2",Priority:=MessageQueue.Message.Priority.HIGH)
Queue.Submit("Alert!!",Priority:=MessageQueue.Message.Priority.ALERT)
Queue.Submit("QueueItem3",Priority:=MessageQueue.Message.Priority.HIGH)
Queue.Submit("QueueItem4",Priority:=MessageQueue.Message.Priority.LOW)

Config := UserConfig()
;these were previously set, so can be read
;Config.Set("1","One")
;Config.Set("2","Two")
;Config.Set("3","Three")
;Config.Set("4","Four")
;Config.Set("5","Five")

; these dissapear when script close
Session := SessionConfig()
Session.Set("1","One")
Session.Set("2","Two")
Session.Set("3","Three")
Session.Set("4","Four")
Session.Set("5","Five")

MsgBox(
	"SM_CXICONSPACING: " System.Get("SM_CXICONSPACING") "`n`n"
	"script.globals:" Script.Globals["SettingsFile"] "`n`n"
	"config4:" Config.Get("4") "`n`n"
	"session5:" Session.Get("5") "`n`n"
	"uuid1:" System.GenerateUUID() "`n`n"
	"uuid2:" System.GenerateUUID() "`n`n"
	"uuid3:" System.GenerateUUID() "`n`n"
	"QueueMessage1:" Queue.get() "`n`n"
	"QueueMessage2:" Queue.get() "`n`n"
	"QueueMessage3:" Queue.get() "`n`n"
	"QueueMessage4:" Queue.get() "`n`n"
	"QueueMessage5:" Queue.get() "`n`n"
	)

;Config.Remove("3")

;Script.ListVars()
;Script.Pause()
Script.Exit()
