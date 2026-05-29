;
; MÓDULO: ATALHOS (hotkeys) - Path of Exile UI
; Arquivo original: modules/hotkeys.ahk
; Tradução para português brasileiro
;

; Inicializa configurações de atalhos
Inicializar_atalhos()
{
	local
	global vars, settings, db

	If !FileExist("ini" vars.poe_version "\atalhos.ini")
		IniWrite, % "", % "ini" vars.poe_version "\atalhos.ini", settings

	If !IsObject(vars.atalhos)
		vars.atalhos := {"codigos_scan": {"00A": 9, "00B": 0}}

	settings.atalhos := {}, ini := IniBatchRead("ini" vars.poe_version "\atalhos.ini")
	settings.atalhos.alt_rebinded := !vars.poe_version && !Blank(check := ini.settings["advanced item-info rebound"]) ? check : 0
	settings.atalhos.descricoes_itens := !vars.poe_version && !Blank(check := ini.atalhos["item-descriptions key"]) ? check : ""
	If !settings.atalhos.descricoes_itens
		settings.atalhos.alt_rebinded := 0
	settings.atalhos.tecla_c_rebind := !Blank(check := ini.settings["c-key rebound"]) ? check : 0
	settings.atalhos.tecla_movimento := !Blank(check := ini.atalhos["move-key"]) ? check : "lbutton"
	settings.atalhos.tecla_omni := vars.omnikey.hotkey := !Blank(check := ini.atalhos["omni-hotkey"]) ? check : "capslock"
	If !Converter_Atalhos(settings.atalhos.tecla_omni)
		settings.atalhos.tecla_omni := vars.omnikey.hotkey := "F1"

	settings.atalhos.tecla_omni2 := vars.omnikey.hotkey2 := !Blank(check := ini.atalhos["omni-hotkey2"]) ? check : ""
	settings.atalhos.emergencia := !Blank(check := ini.atalhos["emergency hotkey"]) ? check : "space"
	settings.atalhos.emergencia_ctrl := !Blank(check := ini.atalhos["emergency key ctrl"]) ? check : 1
	settings.atalhos.emergencia_alt := !Blank(check := ini.atalhos["emergency key alt"]) ? check : 1
	settings.atalhos.menu_alternativo := !Blank(check := ini.atalhos["menu-widget alternative"]) ? (check = "blank" ? "" : check) : ""

	Hotkey, If,
	Hotkey, % (settings.atalhos.emergencia_ctrl ? "^" : "") . (settings.atalhos.emergencia_alt ? "!" : "") . Converter_Atalhos(settings.atalhos.emergencia), Reiniciar_LLK, On

	If !settings.atalhos.tecla_omni2
		settings.atalhos.tecla_c_rebind := 0
	settings.atalhos.tab := vars.atalhos.tab := !Blank(check := ini.atalhos["tab replacement"]) ? check : "tab"
	settings.atalhos.tab_bloqueado := !Blank(check := ini.atalhos["block tab-key's native function"]) ? check : 0

	If (StrLen(vars.atalhos.tab) > 1)
		Loop, Parse, % "!+#^"
			vars.atalhos.tab := StrReplace(vars.atalhos.tab, A_LoopField)

	LLK_Log("configurações de atalhos inicializadas")
}

; Converte atalhos para códigos internos do AHK
Converter_Atalhos(tecla)
{
	local
	static exceções := ["LButton", "MButton", "RButton", "WheelUp", "WheelDown", "XButton", "Up", "Down", "Left", "Right"], modificadores := ["~", "*", "#", "+", "!", "^"]

	If (StrLen(tecla) > 1)
		For index, modificador in modificadores
			If InStr(tecla, modificador) && (SubStr(tecla, 0) != modificador)
				tecla := StrReplace(tecla, modificador,,, 1), anexo .= modificador

	For index, exceção in exceções
		If InStr(tecla, exceção)
			Return anexo . tecla

	If GetKeySC(tecla)
		Return anexo "SC0" Format("{:X}", GetKeySC(tecla))
}

; Remove modificadores de atalhos
Remover_Modificadores_Atalhos(atalho)
{
	local
	global vars, settings

	atalho0 := atalho
	Loop, Parse, % "~*#+!^"
		atalho := StrReplace(atalho, A_LoopField)

	If Blank(atalho)
		atalho := atalho0
	Return atalho
}

; Trata tecla ESC (escape)
Tecla_ESC()
{
	local
	global vars, settings

	If vars.hwnd.radial.main && WinExist("ahk_id " vars.hwnd.radial.main)
	{
		LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""
		KeyWait, ESC
		Return
	}

	; Fecha várias janelas de overlay baseadas em contexto
	If WinExist("Exile UI: Menu de Seleção")
		Gui, DDL: Hide
	Else If WinExist("Exile UI: Selecionador de Cores RGB")
		vars.RGB_picker.cancel := 1
	Else If vars.hwnd.notas.main && WinExist("ahk_id " vars.hwnd.notas.main)
		Notas("salvar"), LLK_Overlay(vars.hwnd.notas.main, "destroy"), vars.hwnd.notas.main := ""
	Else If WinExist("ahk_id " vars.hwnd.mapa.principal)
		LLK_Overlay(vars.hwnd.mapa.principal, "destroy")
	Else If WinExist("ahk_id " vars.hwnd.rastreador_mapa.principal)
		LLK_Overlay(vars.hwnd.rastreador_mapa.principal, "hide")
	Else
	{
		SendInput, {ESC down}
		KeyWait, ESC
		SendInput, {ESC up}
	}

	KeyWait, ESC
}

; Trata tecla TAB
Tecla_TAB()
{
	local
	global vars, settings
	static stash_toggle := 0

	start := A_TickCount

	; Alterna visualização do mapa quando TAB é pressionado
	If settings.features.mapinfo && settings.mapinfo.tabtoggle && WinExist("ahk_id " vars.hwnd.mapa.principal)
	{
		While GetKeyState(vars.atalhos.tab, "P")
			If (A_TickCount >= start + 200)
			{
				vars.mapa.toggle := 1
				Mapa_GUI(2)
				Break
			}
	}

	KeyWait, % vars.atalhos.tab
}

; Predefine contextos para comando hotkey
#If WinExist("ahk_group poe_window")

SC001::Tecla_ESC()

#If
