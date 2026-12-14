#Requires AutoHotkey v2.0
#Include ../Script.ahk
#Include ../Void.ahk
#Include ../SecureUserSettings.ahk
#Include ../SecureSessionSettings.ahk

Script.Globals["SettingsFile"] := "SettingsTest.ini"
;SettingsFile := Script.Globals["SettingsFile"]

class UserConfig extends SecureUserSettings {
	file => Script.Globals["SettingsFile"]
}

class SessionConfig extends SecureSessionSettings {
	file => Script.Globals["SettingsFile"]
}
Config := UserConfig()
;these were previously set, so can be read
Config.Set("1","One")
Config.Set("2","Two")
Config.Set("3","Three")
Config.Set("4","Four")
Config.Set("5","Five")

; these dissapear when script close
Session := SessionConfig()
Session.Set("1","One")
Session.Set("2","Two")
Session.Set("3","Three")
Session.Set("4","Four")
Session.Set("5","Five")

MsgBox(
	"file:`t" Script.Globals["SettingsFile"] "`n`n"
	"config4:`t" Config.Get("4") "`n`n"
	"session5:`t" Session.Get("5") "`n`n"
	)

;Config.Remove("3")
