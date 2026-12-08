;Author: Nicholas Kruzan [nickkruzan@gmail.com]12-5-26
#Requires AutoHotkey v2.0

class System extends Object {
	__Get(Key) => SysGet(System.Constants[Key])
	class Hash extends Object {
		class MD5 {
			class _ {
				static ContextToHex(ctx, uppercase := false){
					; Digest is stored at byte offset 88 (16 bytes long) in the MD5_CTX struct
					; Flag 0x4000000C = CRYPT_STRING_HEXRAW (0xC) | CRYPT_STRING_NOCRLF (0x40000000)
					hexLen := 33
					VarSetStrCapacity(&hex, hexLen)
					DllCall("crypt32\CryptBinaryToString",
						"Ptr", ctx.Ptr + 88,
						"UInt", 16,
						"UInt", 0x4000000C,
						"Str", hex,
						"UInt*", &hexLen)
					return uppercase ? StrUpper(hex) : hex
				}
			}
			__New(str?){
				if (IsSet(str))
					return System.Hash.MD5.String(str)
			}

			static String(str, uppercase := false) {
				; Convert UTF-16 string to UTF-8 bytes (excluding null terminator)
				byteLen := StrPut(str, "UTF-8") - 1
				buf := Buffer(byteLen)
				StrPut(str, buf, "UTF-8")
				return System.Hash.MD5.Buffer(buf, uppercase)
			}
			static Buffer(buf, uppercase := false) {
				ctx := Buffer(104, 0)
				DllCall("advapi32\MD5Init", "Ptr", ctx)
				DllCall("advapi32\MD5Update", "Ptr", ctx, "Ptr", buf, "UInt", buf.Size)
				DllCall("advapi32\MD5Final", "Ptr", ctx)
				return System.Hash.MD5._.ContextToHex(ctx, uppercase)
			}
			static File(filePath, uppercase := false, chunkSize := 65536) {
				if !FileExist(filePath)
					throw Error("File not found: " filePath)

				file := FileOpen(filePath, "r")
				ctx := Buffer(104, 0)
				buf := Buffer(chunkSize)

				DllCall("advapi32\MD5Init", "Ptr", ctx)
				while (bytesRead := file.RawRead(buf)) > 0 {
					DllCall("advapi32\MD5Update", "Ptr", ctx, "Ptr", buf, "UInt", bytesRead)
				}
				file.Close()
				DllCall("advapi32\MD5Final", "Ptr", ctx)

				return System.Hash.MD5._.ContextToHex(ctx, uppercase)
			}

		}
	}
	class User {
		static Encrypt(str){
				; Convert string to UTF-8 buffer
				size := StrPut(str, "UTF-8")
				inBuf := Buffer(size)
				StrPut(str, inBuf, "UTF-8")

				; DATA_BLOB struct: cbData (UPtr on x64 alignment) + pbData (Ptr)
				inBlob := Buffer(A_PtrSize * 2, 0)
				NumPut("UInt", size, inBlob, 0)
				NumPut("Ptr", inBuf.Ptr, inBlob, A_PtrSize)

				outBlob := Buffer(A_PtrSize * 2, 0)

				if !DllCall("Crypt32\CryptProtectData", "Ptr", inBlob, "Ptr", 0, "Ptr", 0, "Ptr", 0, "Ptr", 0, "UInt", 0, "Ptr", outBlob)
					throw OSError()

				outSize := NumGet(outBlob, 0, "UInt")
				outPtr := NumGet(outBlob, A_PtrSize, "Ptr")

				; Encode binary output to Base64 string for easy storage
				b64Len := 0
				DllCall("Crypt32\CryptBinaryToStringW", "Ptr", outPtr, "UInt", outSize, "UInt", 0x40000001, "Ptr", 0, "UInt*", &b64Len) ; CRYPT_STRING_BASE64 | CRYPT_STRING_NOCRLF
				b64Buf := Buffer(b64Len * 2)
				DllCall("Crypt32\CryptBinaryToStringW", "Ptr", outPtr, "UInt", outSize, "UInt", 0x40000001, "Ptr", b64Buf, "UInt*", &b64Len)

				DllCall("Kernel32\LocalFree", "Ptr", outPtr)
				return StrGet(b64Buf, "UTF-16")
			}
		static Decrypt(b64Str){
			; Decode Base64 string back to binary
			binLen := 0
			if !DllCall("Crypt32\CryptStringToBinaryW", "Str", b64Str, "UInt", 0, "UInt", 0x1, "Ptr", 0, "UInt*", &binLen, "Ptr", 0, "Ptr", 0) ; CRYPT_STRING_BASE64
				throw OSError()

			binBuf := Buffer(binLen)
			DllCall("Crypt32\CryptStringToBinaryW", "Str", b64Str, "UInt", 0, "UInt", 0x1, "Ptr", binBuf, "UInt*", &binLen, "Ptr", 0, "Ptr", 0)

			inBlob := Buffer(A_PtrSize * 2, 0)
			NumPut("UInt", binLen, inBlob, 0)
			NumPut("Ptr", binBuf.Ptr, inBlob, A_PtrSize)

			outBlob := Buffer(A_PtrSize * 2, 0)

			if !DllCall("Crypt32\CryptUnprotectData", "Ptr", inBlob, "Ptr", 0, "Ptr", 0, "Ptr", 0, "Ptr", 0, "UInt", 0, "Ptr", outBlob)
				throw OSError()

			outSize := NumGet(outBlob, 0, "UInt")
			outPtr := NumGet(outBlob, A_PtrSize, "Ptr")

			result := StrGet(outPtr, outSize, "UTF-8")
			DllCall("Kernel32\LocalFree", "Ptr", outPtr)
			return result
		}
	}
	/*
	; for future use with sysget
	static Constants := Map("SM_ARRANGE", 56
		,"SM_CLEANBOOT", 67
		,"SM_CMONITORS", 80
		,"SM_CMOUSEBUTTONS", 43
		,"SM_CONVERTIBLESLATEMODE", 0x2003
		,"SM_CXBORDER", 5
		,"SM_CXCURSOR", 13
		,"SM_CXDLGFRAME", 7
		,"SM_CXDOUBLECLK", 36
		,"SM_CXDRAG", 68
		,"SM_CXEDGE", 45
		,"SM_CXFIXEDFRAME", 7
		,"SM_CXFOCUSBORDER", 83
		,"SM_CXFRAME", 32
		,"SM_CXFULLSCREEN", 16
		,"SM_CXHSCROLL", 21
		,"SM_CXHTHUMB", 10
		,"SM_CXICON", 11
		,"SM_CXICONSPACING", 38
		,"SM_CXMAXIMIZED", 61
		,"SM_CXMAXTRACK", 59
		,"SM_CXMENUCHECK", 71
		,"SM_CXMENUSIZE",54
		,"SM_CXMIN", 28
		,"SM_CXMINIMIZED", 57
		,"SM_CXMINSPACING", 47
		,"SM_CXMINTRACK", 34
		,"SM_CXPADDEDBORDER", 92
		,"SM_CXSCREEN", 0
		,"SM_CXSIZE", 30
		,"SM_CXSIZEFRAME", 32
		,"SM_CXSMICON", 49
		,"SM_CXSMSIZE", 52
		,"SM_CXVIRTUALSCREEN", 78
		,"SM_CXVSCROLL", 2
		,"SM_CYBORDER", 6
		,"SM_CYCAPTION", 4
		,"SM_CYCURSOR", 14
		,"SM_CYDLGFRAME", 8
		,"SM_CYDOUBLECLK", 37
		,"SM_CYDRAG", 69
		,"SM_CYEDGE", 46
		,"SM_CYFIXEDFRAME", 8
		,"SM_CYFOCUSBORDER", 84
		,"SM_CYFRAME", 33
		,"SM_CYFULLSCREEN", 17
		,"SM_CYHSCROLL", 3
		,"SM_CYICON", 12
		,"SM_CYICONSPACING", 39
		,"SM_CYKANJIWINDOW", 18
		,"SM_CYMAXIMIZED", 62
		,"SM_CYMAXTRACK", 60
		,"SM_CYMENU", 15
		,"SM_CYMENUCHECK", 72
		,"SM_CYMENUSIZE", 55
		,"SM_CYMIN", 29
		,"SM_CYMINIMIZED", 58
		,"SM_CYMINSPACING", 48
		,"SM_CYMINTRACK", 35
		,"SM_CYSCREEN", 1
		,"SM_CYSIZE", 31
		,"SM_CYSIZEFRAME", 33
		,"SM_CYSMCAPTION", 51
		,"SM_CYSMICON", 50
		,"SM_CYSMSIZE", 53
		,"SM_CYVIRTUALSCREEN", 79
		,"SM_CYVSCROLL", 20
		,"SM_CYVTHUMB", 9
		,"SM_DBCSENABLED", 42
		,"SM_DEBUG", 22
		,"SM_DIGITIZER", 94
		,"SM_IMMENABLED", 82
		,"SM_MAXIMUMTOUCHES", 95
		,"SM_MEDIACENTER", 87
		,"SM_MENUDROPALIGNMENT", 40
		,"SM_MIDEASTENABLED", 74
		,"SM_MOUSEPRESENT", 19
		,"SM_MOUSEHORIZONTALWHEELPRESENT", 91
		,"SM_MOUSEWHEELPRESENT", 75
		,"SM_NETWORK", 63
		,"SM_PENWINDOWS", 41
		,"SM_REMOTECONTROL", 0x2001
		,"SM_REMOTESESSION", 0x1000
		,"SM_SAMEDISPLAYFORMAT", 81
		,"SM_SECURE", 44
		,"SM_SERVERR2", 89
		,"SM_SHOWSOUNDS", 70
		,"SM_SHUTTINGDOWN", 0x2000
		,"SM_SLOWMACHINE", 73
		,"SM_STARTER", 88
		,"SM_SWAPBUTTON", 23
		,"SM_SYSTEMDOCKED", 0x2004
		,"SM_TABLETPC", 86
		,"SM_XVIRTUALSCREEN", 76
		,"SM_YVIRTUALSCREEN", 77)
	*/
}