#Requires AutoHotkey v1.1.37+
#Include %A_ScriptDir%
#Include .\lib\getUnixTime.ahk
;==============================================================
; getHttpResponseText — Fetches HTTP response text with optional cache-busting and timeout
;
; GitHub: https://github.com/SevenKeyboard/get-http-response-text
; Author: SevenKeyboard Ltd. (2026)
; License: MIT License
;
; Documentation / References:
;   IXMLHTTPRequest Members
;     https://learn.microsoft.com/en-us/previous-versions/windows/desktop/ms760305(v=vs.85)
;==============================================================

/*
Example Usage:
    msgbox % getHttpResponseText("https://www.autohotkey.com/download/1.1/version.txt")
*/

class VersionManager_getHttpResponseText
{
    static _ := VersionManager_getHttpResponseText._init()
    _init()    {
        global
        GETHTTPRESPONSETEXT_VERSION := "1.0.1"
    }
}
getHttpResponseText(url, timeout := 0, disableCache := true)    {
    return HttpTextFetcher_CE898A82.fetchResponseText(url, timeout, disableCache)
}
class HttpTextFetcher_CE898A82
{
    static _objbmHandleStateChange := objBindMethod(HttpTextFetcher_CE898A82, "_handleStateChange")
    fetchResponseText(url, timeout, disableCache := true)    {
        global
        static xhr := "httpTextFetcherXhr_E6BE5A61"
        if (disableCache)
            url .= (inStr(url, "?") ? "&t=" : "?t=") . getUnixTime()
        if (!isSet(%xhr%) || %xhr% == "")
            %xhr% := comObjCreate("Msxml2.XMLHTTP.6.0")
        if (!isObject(%xhr%))
            return
        %xhr%.open("GET", url, true)
        if (disableCache)    {
            %xhr%.setRequestHeader("Cache-Control", "no-cache, no-store, max-age=0")
            %xhr%.setRequestHeader("Expires", "Thu, 1 Jan 1970 00:00:00 GMT")
            %xhr%.setRequestHeader("Pragma", "no-cache")
        }
        %xhr%.onreadystatechange := this._objbmHandleStateChange, this._responseText := ""
        %xhr%.send()
        abortTick := timeout ? this._TickCount + timeout : 0
        while (%xhr%.readyState !== 4)    {
            sleep 100
            if (abortTick && abortTick < this._TickCount)    {
                %xhr%.abort()
                break
            }
        }
        return (this._responseText, this._responseText := "")
    }
    _handleStateChange()    {
        global
        static xhr := "httpTextFetcherXhr_E6BE5A61"
        if (%xhr%.readyState !== 4) ;  COMPLETED.
            return
        if (%xhr%.status == 200) ; OK.
            this._responseText := %xhr%.responseText
    }
    _TickCount    {
        get  {
            return A_Is64bitOS
                ? dllCall("Kernel32.dll\GetTickCount64", "Int64") & 0x7FFFFFFFFFFFFFFF
                : dllCall("Kernel32.dll\GetTickCount", "UInt")
        }
    }
}