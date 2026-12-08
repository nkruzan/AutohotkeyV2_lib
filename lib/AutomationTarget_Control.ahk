;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0

#Include DynamicObject_v2.ahk
#Include Control.ahk
class AutomationTarget_Control extends DynamicObject_v2 {
	hwnd := 0
	__Imports => [Control]
	__New(hwnd){
		this.hwnd := hwnd
	}
	}
}
