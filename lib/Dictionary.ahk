;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0


class Dictionary extends Map {
	__Set(Key,Value){
		this[Key] := Value
	}

	__Get(Key){
		return this[Key]
	}

	contains(value,opt:=False){
		for k,v in this
			if (v == value)
				return (opt ? k : True)
		return (opt ? -1 : False)
	}
}
