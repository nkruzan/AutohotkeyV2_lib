;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0

#Include DynamicObject_v2.ahk
#Include Dictionary.ahk
#Include ShellHook.ahk
#Include AutomationTarget_Window.ahk

class AdHocAutomation extends AutomationTarget_Application {
	exe := ""
	ahk_exe := ""
	__New(exe){
		super.__New()
		this.exe := exe
		this.ahk_exe := "ahk_exe " this.exe
	}
	AddMethod(Name,Function){
		DefProp := {}.DefineProp
		if(!this.base.HasOwnProp(Name))
			DefProp( this.base, Name, {call:Function})
	}
}

class AutomationTarget_Application extends DynamicObject_v2 {
	exe := "Autohotkey64.exe"
	ahk_exe := "ahk_exe " this.exe
	Instances := Dictionary()
	__New(){
		super.__New()
		this.EnableShellHook()
		this.GetRunningInstances()
	}

	__Imports => [ShellHook]

	GetRunningInstances(){
		For hwnd in WinGetList(this.ahk_exe)
			if(!this.Instances.Has(hwnd))
				this.Instances[hwnd] := AutomationTarget_Window(hwnd)
	}
	ShellMessage(*) => ""
}