;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0

#Include List.ahk
#Include Dictionary.ahk
#Include WindowPosition.ahk
class Control extends Object {

;TODO - rework to eliminate the first 2 of these
	static Win32Types := List("Static","Button","Combobox","SysMonthCal32","SysTabControl32","SysDateTimePick32","msctls_statusbar32","msctls_progress32","msctls_trackbar32","msctls_hotkey32","msctls_updown32","SysTreeView32","SysListView32","Edit","ListBox")

	static BaseTypes := List("Picture","Text","Radio","CheckBox","GroupBox","Button","Combobox","DropDownList","MonthCal","Tab2","DateTime","StatusBar","Progress","Slider","Hotkey","UpDown","TreeView","ListView","Edit","ListBox")

	static TypeList := Dictionary(
		"Static",["Text","Picture"],
		"Button",["Button","Radio","Checkbox","GroupBox"],
		"Combobox",["Combobox","DropDownList"],
		"SysMonthCal32","MonthCal",
		"SysTabControl32","Tab2",
		"SysDateTimePick32","DateTime",
		"msctls_statusbar32","StatusBar",
		"msctls_progress32","Progress",
		"msctls_trackbar32","Slider",
		"msctls_hotkey32","Hotkey",
		"msctls_updown32","UpDown",
		"SysTreeView32","TreeView",
		"SysListView32","ListView",
		"Edit","Edit",
		"ListBox","ListBox"
		)

	hwnd := 0

	__New(hwnd){
		this.hwnd := hwnd
	}

	Parent {
		get{
			try DllCall("GetParent", "Ptr", this.hwnd, "Ptr")
		}
	}

	ClassNN {
		get{
			try ControlGetClassNN(this.hwnd)
		}
	}

	Items {
		get{
			try ControlGetItems(this.hwnd)
		}
	}

	CurrentCol {
		get{
			try EditGetCurrentCol(this.hwnd)
		}
	}

	CurrentLine {
		get{
			try EditGetCurrentLine(this.hwnd)
		}
	}

	GetLine(LineNumber){
		try return EditGetLine(LineNumber, this.hwnd)
	}

	LineCount{
		get{
			try EditGetLineCount(this.hwnd)
		}
	}

	SelectedText {
		get{
			try EditGetSelectedText(this.hwnd)
		}
	}

	Paste(String){
		try return EditPaste(String, this.hwnd)
	}

	Type => this.GetAHKType(this.ClassNN)

	GetAHKType(ClassNN){
		undef := "__undefined__"
		ambiguous_types := List("Button","Combobox","Static")
		if(!Control.Win32Types.contains(ClassNN))
			return undef
		If ambiguous_types.contains(ClassNN)
			Style := this.Style & 0x0f
		switch(ClassNN){
			Case "Button":
				Switch(Style){
					Case 0x9,0x4:
						return "Radio"
					Case 0x2,0x3,0x6:
						return "CheckBox"
					Case 0x7:
						return "GroupBox"
					Default:
						return "Button"
				}
			Case "ComboBox":
				Switch(Style){
					Case 0x1,0x2:
						return "ComboBox"
					Case 0x3:
						return "DropDownList"
					Default:
						return undef
				}
			Case "Static":
				Switch(Style){
					Case 0xe,0x3,0xF:
						return "Picture"
					Case 0xC,0x0,0x1,0x2,0xB:
						return "Text"
					Default:
						return undef
				}
			Default:
				return Control.TypeList[ClassNN]
		}
	}

	Enabled{
		get{
			try ControlGetEnabled(this.hwnd)
		}
		set{
			try ControlSetEnabled(value, this.hwnd)
		}
	}

	Checked{
		get{
			try ControlGetChecked(this.hwnd)
		}
		set{
			try ControlSetChecked(value, this.hwnd)
		}
	}

	Choice{
		get{
			try ControlGetChoice(this.hwnd)
		}
		set{
			try ControlChooseString(value, this.hwnd)
		}
	}

	Index{
		get{
			try ControlGetIndex(this.hwnd)
		}
		set{
			try ControlChooseIndex(value, this.hwnd)
		}
	}

	Visible{
		get{
			try ControlGetVisible(this.hwnd)
		}
		set{
			try value ? ( !this.visible ? ControlShow(this.hwnd) : i:=0 ) : (this.visible ? ControlHide(this.hwnd): i:=0 )
		}
	}

	Text{
		get{
			try ControlGetText(this.hwnd)
		}
		set{
			try ControlSetText(value, this.hwnd)
		}
	}

	Style{
		get{
			try ControlGetStyle(this.hwnd)
		}
		set{
			try ControlSetStyle(value, this.hwnd)
		}
	}

	ExStyle{
		get{
			try ControlGetExStyle(this.hwnd)
		}
		set{
			try ControlSetExStyle(value, this.hwnd)
		}
	}

	Position{
		get {
			try ControlGetPos(&OutX, &OutY, &OutWidth, &OutHeight, this.hwnd)
			return WindowPosition(OutX,OutY,OutHeight,OutWidth)
		}
		set {
			try ControlMove(value.x, value.y, value.w, value.h, this.hwnd)
		}
	}

	Hide() => this.Visible := False

	Show() => this.Visible := True

	ShowDropDown(){
		try ControlShowDropDown(this.hwnd)
	}
	HideDropDown(){
		try ControlHideDropDown(this.hwnd)
	}

	AddItem(String){
		try ControlAddItem(String, this.hwnd)
	}

	FindItem(String){
		try ControlFindItem(String, this.hwnd)
	}

	DeleteItem(Index){
		try ControlDeleteItem(Index, this.hwnd)
	}

	Click(){
		try ControlClick(this.hwnd)
	}

	Send(Keys){
		try ControlSend(Keys,this.hwnd)
	}

	SendText(Keys){
		try ControlSendText(Keys,this.hwnd)
	}

	Focus(){
		try ControlFocus(this.hwnd)
	}
}
