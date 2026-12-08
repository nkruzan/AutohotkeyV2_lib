;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0

#Include DynamicObject.ahk
#Include Control.ahk
class AutomationTarget_Control extends DynamicObject {
	hwnd := 0
	__New(hwnd){
		this.hwnd := hwnd
		this.Import(Control)
	}
}
