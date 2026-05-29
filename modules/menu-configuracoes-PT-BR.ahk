;
; MÓDULO: MENU DE CONFIGURAÇÕES
; Arquivo original: modules/settings menu.ahk
; Tradução para português brasileiro (primeira parte - essencial)
;

; Abre o menu de decodificador de atos
Configuracoes_DecodificadorAtos()
{
	local
	global vars, settings

	GUI := "menu_configuracoes" vars.settings.GUI_toggle
	
	Gui, %GUI%: Add, Link, % "Section x" vars.settings.x_anchor " y" vars.settings.ySelection, <a href=\"https://github.com/Lailloken/Exile-UI/wiki/Act‐Decoder\">página da wiki</a>

	Gui, %GUI%: Add, Checkbox, % "xs y+" vars.settings.spacing " Section gConfiguracoes_DecodificadorAtos2 HWNDhwnd Checked" settings.features.actdecoder, % "Ativar Decodificador de Atos"
	vars.hwnd.settings.ativar := hwnd

	If !settings.features.actdecoder
		Return

	Gui, %GUI%: Font, bold underline
	Gui, %GUI%: Add, Text, % "Section xs y+" vars.settings.spacing, % "Geral"
	Gui, %GUI%: Font, norm

	Gui, %GUI%: Add, Text, % "Section xs", % "Atalho"
	Gui, %GUI%: Font, % "s" settings.general.fSize - 4
	Gui, %GUI%: Add, Edit, % "ys hp cBlack gConfiguracoes_DecodificadorAtos2 HWNDhwnd w" settings.general.fWidth * 10, % settings.actdecoder.hotkey
	Gui, %GUI%: Font, % "s" settings.general.fSize
}

; Processa eventos do menu de decodificador de atos
Configuracoes_DecodificadorAtos2(cHWND := "")
{
	local
	global vars, settings

	check := LLK_HasVal(vars.hwnd.settings, cHWND)
	KeyWait, LButton

	If (check = "ativar")
	{
		IniWrite, % (settings.features.actdecoder := LLK_ControlGet(cHWND)), % "ini" vars.poe_version "\config.ini", Features, enable act-decoder
		Menu_Configuracoes("act-decoder")
	}
}

; Abre o menu de configurações de encantamentos
Configuracoes_Encantamentos()
{
	local
	global vars, settings, db

	GUI := "menu_configuracoes" vars.settings.GUI_toggle

	Gui, %GUI%: Add, Link, % "Section x" vars.settings.x_anchor " y" vars.settings.ySelection, <a href=\"https://github.com/Lailloken/Exile-UI/wiki/Enchant-Finder\">página da wiki</a>

	Gui, %GUI%: Add, Checkbox, % "Section xs HWNDhwnd gConfiguracoes_Encantamentos2 y+" vars.settings.spacing " Checked" settings.features.anoints, % "Ativar Localizador de Encantamentos"
	vars.hwnd.settings.ativar := hwnd

	If !settings.features.anoints
		Return

	Gui, %GUI%: Font, bold underline
	Gui, %GUI%: Add, Text, % "Section xs Center y+" vars.settings.spacing, % "Interface"
	Gui, %GUI%: Font, norm

	Gui, %GUI%: Add, Text, % "xs Section HWNDhwnd0", % "Tamanho da Fonte"
	Gui, %GUI%: Add, Text, % "ys x+" settings.general.fWidth/2 " Center Border gConfiguracoes_Encantamentos2 HWNDhwnd w" settings.general.fWidth*2, % "–"
	vars.hwnd.settings.font_minus := hwnd
	Gui, %GUI%: Add, Text, % "ys x+" settings.general.fWidth/4 " Center Border gConfiguracoes_Encantamentos2 HWNDhwnd w" settings.general.fWidth*3, % settings.anoints.fSize
	vars.hwnd.settings.font_reset := hwnd
	Gui, %GUI%: Add, Text, % "ys x+" settings.general.fWidth/4 " Center Border gConfiguracoes_Encantamentos2 HWNDhwnd w" settings.general.fWidth*2, % "+"
	vars.hwnd.settings.font_plus := hwnd
}

; Processa eventos do menu de encantamentos
Configuracoes_Encantamentos2(cHWND)
{
	local
	global vars, settings, json

	check := LLK_HasVal(vars.hwnd.settings, cHWND)

	If (check = "ativar")
	{
		IniWrite, % (settings.features.anoints := LLK_ControlGet(cHWND)), % "ini" vars.poe_version "\config.ini", features, enable enchant finder
		Menu_Configuracoes("enchant finder")
	}
	Else If InStr(check, "font_")
	{
		While GetKeyState("LButton", "P")
		{
			If (check = "font_minus") && (settings.anoints.fSize > 6)
				settings.anoints.fSize -= 1
			Else If (check = "font_reset")
				settings.anoints.fSize := settings.general.fSize
			Else If (check = "font_plus")
				settings.anoints.fSize += 1

			GuiControl, Text, % vars.hwnd.settings.font_reset, % settings.anoints.fSize
			Sleep 150
		}

		IniWrite, % settings.anoints.fSize, % "ini" vars.poe_version "\encantamentos.ini", settings, font-size
	}
}

; Menu de configurações geral
Menu_Configuracoes(secao := "")
{
	local
	global vars, settings

	If Blank(secao)
		secao := vars.settings.active := "geral"

	vars.settings.active := secao

	; Recarrega o menu com a seção selecionada
	if (secao = "geral")
		Configuracoes_Geral()
	else if (secao = "act-decoder")
		Configuracoes_DecodificadorAtos()
	else if (secao = "enchant finder")
		Configuracoes_Encantamentos()
}

; Abre o menu de configurações gerais
Configuracoes_Geral()
{
	local
	global vars, settings

	GUI := "menu_configuracoes" vars.settings.GUI_toggle

	Gui, %GUI%: Add, Link, % "Section x" vars.settings.x_anchor " y" vars.settings.ySelection, <a href=\"https://github.com/Lailloken/Exile-UI/wiki\">documentação</a>

	Gui, %GUI%: Font, bold
	Gui, %GUI%: Add, Text, % "xs y+" vars.settings.spacing, % "Bem-vindo ao Exile UI - Tradução PT-BR"
	Gui, %GUI%: Font, norm
	Gui, %GUI%: Add, Text, % "xs y+10", % "Esta é uma tradução comunitária em português brasileiro.`nPara suporte, visite o repositório original."
}
