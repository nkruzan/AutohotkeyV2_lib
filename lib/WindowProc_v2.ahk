;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0
#Include Dictionary.ahk

class WindowProc_v2 extends Object {
	hwnd := ""
	RegisterWindowProcCallback(Name,Callback){
		this.WindowProcCallbacks := Dictionary()
	}
	EnableWindowProc(Name:="WindowProc"){
		Critical
		static GWL_WNDPROC := -4
		static WindowProcs := Dictionary()
		this.WindowProcs := WindowProcs
		if(this.WindowProcs.Has(Name))
			return
		this.WindowProcs[Name] := Dictionary()
		SetWindowLong := A_PtrSize=8 ? "SetWindowLongPtr" : "SetWindowLong"
		this.WindowProcs[Name]["NewProc"] := CallbackCreate(ObjBindMethod(this, Name))  ; Avoid fast-mode for subclassing.
		this.WindowProcs[Name]["OldProc"] := DllCall(SetWindowLong, "Ptr", this.hwnd, "Int", GWL_WNDPROC, "Ptr", this.WindowProcs[Name]["NewProc"], "Ptr")
		WindowProcs := this.WindowProcs
	}

	DisableWindowProc(Name:="WindowProc"){
		Critical
		static GWL_WNDPROC := -4
		if(!this.WindowProcs.Has(Name))
			return
		SetWindowLong := A_PtrSize=8 ? "SetWindowLongPtr" : "SetWindowLong"
		DllCall(SetWindowLong, "Ptr", this.hwnd, "Int", GWL_WNDPROC, "Ptr", this.WindowProcs[Name]["OldProc"], "Ptr")
		CallbackFree(this.WindowProcs[Name]["NewProc"])
		this.WindowProcs[Name] := ""
	}

	;example window procedure
	WindowProc(hwnd, uMsg, wParam, lParam){
		Name := SubStr(A_ThisFunc, InStr(A_ThisFunc, ".", , -1) + 1)
		Critical
		;do your stuff here
		if(this.WindowProcs.Has(Name))
			return DllCall("CallWindowProc", "Ptr", this.WindowProcs[Name]["OldProc"], "Ptr", hwnd, "UInt", uMsg, "Ptr", wParam, "Ptr", lParam)
	}
}
