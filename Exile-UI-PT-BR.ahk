#NoEnv
#SingleInstance Force
#Requires AutoHotkey >=1.1.36 <2 64-bit
#InstallKeybdHook
#InstallMouseHook
#Hotstring NoMouse
#UseHook
#MaxThreads 255
#MaxMem 1024
#Include %A_ScriptDir%
#Include data\Class_CustomFont.ahk
#Include data\External Functions.ahk
#Include data\JSON.ahk

SetWorkingDir %A_ScriptDir%
DllCall("SetThreadDpiAwarenessContext", "ptr", -3, "ptr")
OnMessage(0x0204, "CliqueDireito")
OnMessage(0x004A, "ReceberString")
StringCaseSense, Locale
SetKeyDelay, 100
CoordMode, Mouse, Screen
CoordMode, Pixel, Screen
CoordMode, ToolTip, Screen
SendMode, Input
SetTitleMatchMode, 2
SetBatchLines, -1
OnExit("Sair")
Menu, Tray, Tip, Interface de Exílio (Exile UI)
Menu, Tray, Icon, img\GUI\tray.ico

vars := {"general": {"runcheck": A_TickCount}, "logging": FileExist("data\log.txt"), "MainThread": 1, "news": {}, "update": [0]}, LLK_Log("aguardando clientes de jogo válidos...")
timeout := [LLK_IniRead("ini\config.ini", "settings", "kill script", 1), LLK_IniRead("ini\config.ini", "settings", "kill-timeout", 1)]
While !WinExist("ahk_class POEWindowClass") && !WinExist("ahk_exe GeForceNOW.exe") ;aguarde a janela do cliente do jogo
{
	If timeout.1 && (A_TickCount >= vars.general.runcheck + 60000 * timeout.2)
		ExitApp
	win_not_exist := 1
	Sleep, 500
}

;correção rápida para situações em que o cliente foi lançado após o script
If (WinExist("ahk_class POEWindowClass") || WinExist("ahk_exe GeForceNOW.exe")) && win_not_exist
	Sleep, 4000
LLK_Log("cliente de jogo encontrado")
vars.poe_version := VerificarCliente(), LLK_Log("--- ferramenta iniciada" (vars.poe_version ? " (PoE 2)" : "") " ---")

If LLK_IniRead("ini\config.ini", "versions", "apply update")
{
	VerificacaoAtualizacao(2)
	IniDelete, % "ini\config.ini", versions, apply update
}

Inicializar_vars()
Inicializacao()
Inicializar_verificacoes(), LLK_Log("configurações de verificações de tela inicializadas")
Inicializar_geral(), LLK_Log("configurações gerais inicializadas")
Inicializar_unguentos(), LLK_Log("configurações de unguentos inicializadas")
Inicializar_traicao(), LLK_Log("configurações de traição inicializadas")
Inicializar_fichasEnganosas(), LLK_Log("configurações de fichas de trapaça inicializadas")
Inicializar_molduras(), LLK_Log("configurações de molduras clonadas inicializadas")
Inicializar_troca(), LLK_Log("configurações da rua de vaal inicializadas")
If WinExist("ahk_exe GeForceNOW.exe")
	Inicializar_geforce(), LLK_Log("configurações do geforce now inicializadas")
Inicializar_infoitens(), LLK_Log("configurações de informações de itens inicializadas")
Inicializar_legioes(), LLK_Log("configurações do explorador de sementes inicializadas")
Inicializar_FiltroSaque(), LLK_Log("configurações do FilterSpoon inicializadas")
Inicializar_macros(), LLK_Log("configurações de macros de bate-papo inicializadas")
Inicializar_infoMapa(), LLK_Log("configurações de informações de mapa inicializadas")
Inicializar_OCR(), LLK_Log("configurações de OCR inicializadas")
Inicializar_stringsBusca(), LLK_Log("configurações de strings de busca inicializadas")
Inicializar_rastreador(), LLK_Log("configurações de rastreador de atos inicializadas")
Inicializar_decodificador(), LLK_Log("configurações de decodificador de atos inicializadas")
Inicializar_rastreadorMapa(), LLK_Log("configurações de rastreador de mapa inicializadas")
Inicializar_qol(), LLK_Log("configurações de QoL menores inicializadas")
Inicializar_recombinacao(), LLK_Log("configurações de recombinação inicializadas")
Inicializar_sanctum(), LLK_Log("configurações de planejador de santuário inicializadas")
Inicializar_saque(), LLK_Log("configurações de stash-ninja inicializadas")
Inicializar_statlas(), LLK_Log("configurações de statlas inicializadas")
Inicializar_atalhos(), LLK_Log("configurações de atalhos inicializadas")
VerificacaoResolucao()

SetTimer, Laco, 1000
SetTimer, Laco_Principal, 50

vars.system.timeout := 0
LLK_Log("aguardando foco na janela do cliente...")
If !settings.general.dev
	WinWaitActive, ahk_group poe_window
Else
{
	WinWaitActive, ahk_group poe_ahk_window
	SoundBeep, 100
}
LLK_Log("cliente está em foco")

SetTimer, Log_Laco, 1000

If (check := LLK_IniRead("ini" vars.poe_version "\config.ini", "versions", "reload settings"))
{
	Menu_Configuracoes(check,, 0)
	IniDelete, % "ini" vars.poe_version "\config.ini", Versions, reload settings
}
If vars.ini_integrity
{
	MsgBox, % "A ferramenta tentou corrigir arquivos de configuração mal configurados para resolver um bug do AHK, mas houve um erro.`n`nPara corrigir manualmente, você precisa abrir os arquivos listados abaixo (esquerda) em um editor de texto e copiar seu conteúdo nos arquivos corrigidos (direita), substituindo tudo:` n`n" vars.ini_integrity "`n`nEsta lista também está armazenada em \"ini\file check.ini\" caso você queira fazer isso mais tarde.`nSe você pular essa correção manual, terá que reconfigurar os recursos que dependem dos arquivos listados acima."
	Reload
	ExitApp
}
LLK_Log("+++ ferramenta está em execução +++")

Menu, Tray, Add
Menu, Tray, Add, Configurações, Menu_Configuracoes
Return

#Include modules\_functions.ahk
#Include modules\act-decoder.ahk
#Include modules\anoints.ahk
#Include modules\betrayal-info.ahk
#Include modules\cheat sheets.ahk
#Include modules\client log.ahk
#Include modules\clone-frames.ahk
#Include modules\exchange.ahk
#Include modules\GUI.ahk
#Include modules\hotkeys.ahk
#Include *i modules\hotkeys custom.ahk
#Include modules\item-checker.ahk
#Include modules\languages.ahk
#Include modules\leveling tracker.ahk
#Include modules\lootfilter.ahk
#Include modules\macros.ahk
#Include modules\map-info.ahk
#Include modules\map tracker.ahk
#Include modules\ocr.ahk
#Include modules\omni-key.ahk
#Include modules\qol tools.ahk
#Include modules\recombination.ahk
#Include modules\sanctum.ahk
#Include modules\screen-checks.ahk
#Include modules\search-strings.ahk
#Include modules\seed-explorer.ahk
#Include modules\settings menu.ahk
#Include modules\stash-ninja.ahk
#Include modules\statlas.ahk

Sair()
{
	local
	global vars, settings, Json

	Gdip_Shutdown(vars.general.Gdip)
	vars.log.file.Close()

	If vars.general.MultiThreading
		PostMessage, 0x8000, 0, 0,, % vars.general.bThread

	If (vars.system.timeout != 0) ;script saiu antes de completar rotinas de inicialização
		Return
	If !vars.poe_version && IsObject(vars.betrayal.board) && (vars.betrayal.board0 != Json.Dump(vars.betrayal.board))
		IniWrite, % "\"\"" Json.Dump(vars.betrayal.board) "\"\"", ini\betrayal info.ini, settings, board
	timer := vars.leveltracker.timer
	If IsNumber(timer.current_split) && (timer.current_split != timer.current_split0)
		IniWrite, % vars.leveltracker.timer.current_split, % "ini" vars.poe_version "\leveling tracker.ini", % "current run" settings.leveltracker.profile, time

	If vars.maptracker.map.date_time
		Salvar_RastreadorMapa()
}

Atualizar_Economia(type := "currency", minutes := 60)
{
	local
	global vars, settings

	timestamp := vars.economy[type].timestamp, league := settings.general.league.Clone(), league := (vars.poe_version ? vars.leagues[league.1].trade[league.3] : vars.leagues[league.1].trade.normal[league.4])
	If (timestamp.2 != "failed" && (!IsNumber(timestamp) || LLK_TimeElapsed(timestamp) > minutes)) || (timestamp.2 = "failed" && LLK_TimeElapsed(timestamp.1) > 10)
	{
		If !IsNumber(vars.stash[type].timestamp) || (vars.stash[type].league != league) || (LLK_TimeElapsed(vars.stash[type].timestamp) > minutes)
		{
			LLK_ToolTip(Lang_Trans("stash_update"), 10000,,, "stashprices", "lime")
			success := Saque_BuscaPreco(type)
			vars.tooltip[vars.hwnd["tooltipstashprices"]] := A_TickCount
		}
		If success || IsNumber(vars.stash[type].timestamp) && (LLK_TimeElapsed(vars.stash[type].timestamp) <= minutes)
		{
			vars.economy[type] := {"timestamp": A_NowUTC}, ini := IniBatchRead("data\global\[stash-ninja] prices" vars.poe_version ".ini", type)
			For key, val in ini[type]
				If !InStr(key, "_trend")
					vars.economy[type][key] := StrSplit(val, ",", " ")[(vars.poe_version ? 2 : 1)]
			If (type = "currency")
			{
				If vars.poe_version
					vars.economy.currency.exalted := 1
				Else vars.economy.currency.chaos := 1

				IniWrite, % (settings.exchange.chaos_div := Round(StrSplit(ini.currency.divine, ",", " ").1)), % "ini" vars.poe_version "\vaal street.ini", settings, chaos-div ratio
				IniWrite, % (settings.exchange.exalt_div := Round(StrSplit(ini.currency.divine, ",", " ").2)), % "ini" vars.poe_version "\vaal street.ini", settings, exalt-div ratio
			}
			If !IsObject(vars.economy.names)
				vars.economy.names := {}
			ini := IniBatchRead("data\global\[stash-ninja] prices" vars.poe_version ".ini", type " names")
			For key, val in ini[type " names"]
				vars.economy.names[key] := val
		}
		Else If !success
			vars.economy[type] := {"timestamp": [A_NowUTC, "failed"]}
	}
}

; Função para verificar clique direito
CliqueDireito()
{
	local
	global vars, settings

	If GetKeyState("LButton", "P")
		Return
	vars.system.click := 2
	SendInput, {LButton}
	KeyWait, RButton
	vars.system.click := 1
}

; Função para receber string (OCR)
ReceberString(wParam, string)
{
	local
	global vars, settings

	StringAddress := NumGet(string + 2*A_PtrSize), string := StrGet(StringAddress)
	If InStr(string, "OCR ")
		vars.statlas.text := LLK_StringCase(string)
	Return true
}

; Inicialização de variáveis
Inicializar_vars()
{
	local
	global vars, settings, CustomFont, db, Json

	db := {}
	settings := {}
	settings.features := {}
	settings.geforce := {}

	vars.betrayal := {}
	vars.cheatsheets := {}
	vars.client := {}
	vars.ddl := {}
	vars.economy := {}
	vars.GUI := []
	vars.omnikey := {}

	vars.lang := {}, vars.lang2 := {}
	vars.log := {} ;dados relacionados ao log do jogo
	vars.mapinfo := {}
	vars.hwnd := {"help_tooltips": {}}, vars.radial := {"last": 0, "order": [4, 6, 2, 8, 1, 3, 7, 9]}
	vars.help := Json.Load(LLK_FileRead("data\english\help tooltips.json",, "65001"))
	vars.pixels := {}
	vars.recombination := {"classes": ["shield", "sword", "quiver", "bow", "claw", "dagger", "mace", "ring", "amulet", "helmet", "glove", "boot", "belt", "wand", "staves", "axe", "sceptre", "body"]}
	vars.snip := {}
	Loop, Files, data\alt_font*
		alt_font := A_LoopFileName
	vars.system := {"timeout": 1, "font1": New CustomFont("data\" (!Blank(alt_font) ? alt_font : "Fontin-SmallCaps.ttf")), "click": 1}
	vars.tooltip := {}
	vars.general := {"buggy_resolutions": {768: 1, 1024: 1, 1050: 1}, "inactive": 0, "startup": A_TickCount, "updatetick": 0}
	If !IsObject(vars.updater)
	{
		version := Json.Load(LLK_FileRead("data\versions.json")), version := version._release.1 . (version.hotfix ? "." (version.hotfix < 10 ? "0" : "") version.hotfix : "")
		vars.updater := {"version": [version, UpdateParseVersion(version)]}
	}

	LLK_Log("objetos globais inicializados")
}

; Loop de verificação principal
Laco()
{
	local
	global vars, settings
	static news_tick := 0

	If !WinExist("ahk_group poe_window")
		vars.client.closed := 1, vars.hwnd.poe_client := ""

	If WinExist("ahk_group poe_window")
	{
		vars.general.runcheck := A_TickCount
		If !vars.hwnd.poe_client
			If (vars.poe_version != VerificarCliente())
			{
				MsgBox, O cliente de jogo errado está em execução. Inicie o jogo correto e feche esta mensagem.
				Return
			}
			Else vars.hwnd.poe_client := WinExist("ahk_class POEWindowClass")

		If vars.client.closed
		{
			If (vars.client.fullscreen = "true")
			{
				WinWaitActive, ahk_group poe_window
				Sleep, 4000
			}
			Inicializar_cliente(), Inicializar_idioma(), Inicializar_verificacoes()
		}
		vars.client.closed := 0

		If settings.updater.update_check && !vars.update.1 && (A_TickCount >= vars.general.updatetick + 1200000)
			vars.general.updatetick := A_TickCount, Verificacao_Atualizacao(1)

		If vars.general.MultiThreading && !WinExist(vars.general.bThread)
			LLK_Error("Thread secundária falhou. A ferramenta precisa ser reiniciada`n`nSe isso for um problema recorrente, desabilite multi-threading nas configurações <geral>", 1)

		If (vars.news.unread || vars.update.1) && (WinExist("ahk_id " vars.hwnd.radial.main) || WinExist("ahk_id " vars.hwnd.settings.main))
		{
			news_tick += 1
			If (Blank(vars.radial.click_select) || vars.radial.click_select = "settings") && WinExist("ahk_id " vars.hwnd.radial.main)
				GuiControl, % "+c" (Mod(news_tick, 2) ? "Black" : (vars.update.1 < 0 ? "Red" : "Lime")), % vars.hwnd.radial.settings
			If WinExist("ahk_id " vars.hwnd.settings.main)
			{
				If vars.news.unread
				{
					GuiControl, % "+c" (Mod(news_tick, 2) ? "White" : "Lime"), % vars.hwnd.settings.news
					GuiControl, % "movedraw", % vars.hwnd.settings.news
				}
				If vars.update.1
				{
					GuiControl, % "+c" (Mod(news_tick, 2) ? "White" : (vars.update.1 < 0 ? "Red" : "Lime")), % vars.hwnd.settings.updater
					GuiControl, % "movedraw", % vars.hwnd.settings.updater
				}
			}
		}
	}

	If !WinExist("ahk_group poe_window") && (A_TickCount >= vars.general.runcheck + settings.general.kill[2]* 60000) && settings.general.kill[1]
		ExitApp
}

; Loop principal atualizado
Laco_Principal()
{
	local
	global vars, settings, json
	static tick_helptooltips := 0, ClientFiller_count := 0, priceindex_count := 0, tick_recombination := 0, stashhover := {}, tick := 0

	Critical
	tick += 1

	PosicaoMouse()
	If Mod(tick, 2)
		Return

	If !Mod(tick, 10) && !vars.radial.wait && vars.hwnd.radial.main && !vars.radial.click_select && WinExist("ahk_id " vars.hwnd.radial.main)
	&& !(LLK_IsBetween(vars.general.xMouse, vars.radial.window.x1, vars.radial.window.x2) && LLK_IsBetween(vars.general.yMouse, vars.radial.window.y1, vars.radial.window.y2))
		LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""

	If vars.general.MultiThreading
	{
		WinGetText, comms_text, % vars.general.bThread
		If !(Blank(comms_text) || ErrorLevel)
		{
			comms_object := json.Load(comms_text), vars.pixels := comms_object.pixels.Clone()
			If !Mod(tick, 10) && (vars.settings.active = "clone-frames") && vars.hwnd.settings.fps && (vars.cloneframes.list.Count() > 1)
			{
				GuiControl, Text, % vars.hwnd.settings.fps, % " " (fps := Round(comms_object["clone-speed"]))
				GuiControl, % "+c" (fps <= settings.cloneframes.fps * 0.75 ? "Red" : fps < settings.cloneframes.fps ? "Yellow" : "lime"), % vars.hwnd.settings.fps
				GuiControl, % "movedraw", % vars.hwnd.settings.fps
			}
		}
	}

	If (tick = 10)
		tick := 0
}

; Rastrear posição do mouse
PosicaoMouse()
{
	local
	global vars, settings

	MouseGetPos, xPos, yPos, win_hover, control_hover, 2
	vars.general.xMouse := xPos, vars.general.yMouse := yPos
	vars.general.wMouse := Blank(win_hover) ? 0 : win_hover, vars.general.cMouse := Blank(control_hover) ? 0 : control_hover
}

;Espaço para funções adicionais
;Nota: outras funções devem estar incluídas nos arquivos de módulos
