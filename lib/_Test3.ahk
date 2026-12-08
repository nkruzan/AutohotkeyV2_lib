;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0

#Include SecureUserSettings.ahk
#Include Script.ahk
#Include System.ahk
F7::Script.Exit()
SettingsFile := "SettingsTest.ini"

class SecureSettings extends SecureUserSettings {
	file => SettingsFile
}

Settings := SecureSettings()

Settings.Set("setting1","foobar1")
Settings.Set("setting2","foobar2")
Settings.Set("setting3","String3")
Settings.Set("Some Other Setting","Some Other Value Some Other Value ")

MsgBox(System.Get("SM_CXICONSPACING") "`n`n" Settings.Get("Some Other Setting"))
/*
Settings.Remove("Some Other Setting")
Settings.Remove("setting1")
Settings.Remove("setting2")
Settings.Remove("setting3")
*/
Settings.Remove()

Script.ListLines()
Script.Pause()
Script.Exit()
;encrypted := System.User.Encrypt(text)
;encrypted2 := System.User.Encrypt(text)
;hash := System.Hash.MD5.String(encrypted)
;decrypted := System.User.Decrypt(encrypted)
;decrypted2 := System.User.Decrypt(encrypted2)
;MsgBox("Encrypted (Base64):`n" encrypted "`n`nEncrypted (Base64):`n" encrypted2 "`n`nDecrypted:`n" decrypted "`n`nDecrypted:`n" decrypted2 "`n`nHash:`n" hash)








