;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0

#Include SecureUserSettings.ahk
#Include Script.ahk
#Include System.ahk
#Include Void.ahk

F7::Script.Exit()

Script.Globals["SettingsFile"] := "SettingsTest.ini"
;SettingsFile := Script.Globals["SettingsFile"]

class UserConfig extends SecureUserSettings {
	file => Script.Globals["SettingsFile"]
}

class SessionConfig extends SecureSessionSettings {
	file => Script.Globals["SettingsFile"]
}

class SecureSessionSettings extends SecureUserSettings {
	file => "SettingsTest.ini"
	__New() => Void(super.__New(),OnExit(ObjBindMethod(this,"CleanupSessionSettings")))
	Get(Key) => this.Decrypt(this.Read(this.SectionName(),"*" this.KeyName(Key)))
	Remove(Key:=unset) => (IsSet(Key) ? this.Delete(this.SectionName(),"*" this.KeyName(Key)) : this.Delete(this.SectionName()))
	Set(Key,Value) => this.Write(this.Encrypt(Value),this.SectionName(),"*" this.KeyName(Key))
	CleanupSessionSettings(*) => Void(content := FileRead(this.file),newContent := RegExReplace(content, "m)^[ \t]*\*.*\R?", ""),FileOpen(this.file, "w").Write(newContent))
}


class MessageQueue extends Array {
	class Message {
		uuid(){
			static uuid := System.GenerateUUID()
			return uuid
		}
		Priority := 0
	}
	available() => this.Length
	next() => this.first()
	first() => this.Length ? this.RemoveAt(1) : ""
	last() => this.Length ? this.Pop() : ""
	class FIFO extends MessageQueue {
		next() => this.first()
	}
	class LIFO extends MessageQueue {
		next() => this.last()
	}
	class PRIORITY extends MessageQueue {
		next(){
			hk := hp := 0
			for k,v in this
				if( v.Has("Priority") && v.Priority >= hp )
					hk := k, hp := v.Priority
			return hk ? this.RemoveAt(hk) : ""
		}
	}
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
