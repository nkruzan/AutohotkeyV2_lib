;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0
/*
;example test script
; create the queue
Queue := MessageQueue.PRIORITY()
;submit messages to it
Queue.Submit({msg:"foo"}) ; default priority
Queue.Submit({msg:"foo3"},Priority := 3)
Queue.Submit({msg:"foo2"},Priority := 2)
;get next  message
Message := Queue.get()
;Content is what we submitted
Content := Message.Content
;show the msg
Msgbox(Content.msg) ; foo3
;process the rest of the queue
; should see foo2 then foo
while(Queue.Available()){
	Message := Queue.get()
	;Content is what we submitted
	Content := Message.Content
	;show the msg
	Msgbox(Content.msg)
}
*/

class MessageQueue extends Array {
	class Message {
		Header := MessageQueue.Message.Header()
		Content := ""
		__New(Content,Priority:=1) => Void(this.Content := Content,this.Header.Priority := Priority)
		class Header {
			priority := 1
			uuid := ""
			__New(priority:=1) => Void(this.priority := priority,this.uuid := System.GenerateUUID())
		}

	}
	put(Content,Priority:=1) => this.submit(Content,Priority)
	submit(Content,Priority:=1) => this.Push(MessageQueue.Message(Content,Priority))
	get() => this.next()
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
			for k,v in this {
				p := v.Header.priority
				if( p >= hp ){
					if(p = hp)
						hk := (hk ? hk : k), hp := p
					else if(p > hp)
						hk := k, hp := p
				}
			}
			return hk ? this.RemoveAt(hk) : ""
		}
	}
}