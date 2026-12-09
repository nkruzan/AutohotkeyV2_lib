;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0


class DynamicObject_v2 extends Object {
	__Imports => Array()
	__New(){
		Import(Target,Item){
			ImportMethod(Target,ClassName,MethodName){
				DefProp := {}.DefineProp
				name := ClassName
				ClassName := %ClassName%()
				if ClassName.base.HasOwnProp(MethodName){
				;	MsgBox("Importing: " name "." MethodName)
					Desc := ClassName.base.GetOwnPropDesc(MethodName)
					DefProp( Target.base, MethodName, Desc )
				}
			}
			if(Item is Class){
				Target.__Import(Item)
				return
			}
			If(Item is String) && InStr(Item, "."){
				c := StrSplit(Item,".")
				ImportMethod(Target,c[1],c[2])
			}else{
				try {
					Item := %Item%
					Target.__Import(Item)
				}
			}
		}
		ProcessImports(Target,&Collection){
			For ClassName in Collection
				Import(Target,ClassName)
		}
		imp := this.__Imports
		ProcessImports(this,&imp)
	}

	__Import(ClassInstances*){
		DefProp := {}.DefineProp
		errors := Array()
		For c in ClassInstances {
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
	
	__AddMethod(Name,Function){
		DefProp := {}.DefineProp
		if(!this.base.HasOwnProp(Name))
			DefProp( this.base, Name, {call:Function})
	}

}