;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0


class DynamicObject extends Object {
	__Imports => Array()
	__New(){
		For ClassName in this.__Imports
			this.__Import(ClassName)
	}
	__Import(classes*){
		DefProp := {}.DefineProp
		errors := Array()
		For c in classes {
			target := c
			isClass := (target is Class)
			proto := isClass ? target.Prototype : target
			clsObj := isClass ? target : ObjGetBase(target)
			if (clsObj is Class) {
				for name in clsObj.OwnProps() {
					if (name = "Prototype")
						continue
					desc := clsObj.GetOwnPropDesc(name)
					DefProp( this.base, Name, Desc )
				}
			}
			seen := Map()
			curr := proto
			while (curr && curr != Object.Prototype && curr != Any.Prototype) {
				owner := curr.HasOwnProp("__Class") ? curr.__Class : "Instance"
				for name in curr.OwnProps() {
					if (name = "__Class" || seen.Has(name))
						continue
					seen[name] := true

					desc := curr.GetOwnPropDesc(name)
					DefProp( this.base, Name, Desc )
				}
				curr := ObjGetBase(curr)
			}
		}
	}
}
