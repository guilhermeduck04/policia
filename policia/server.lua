-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
local Tools = module("vrp","lib/Tools")
vRPclient = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
local idgens = Tools.newIDGenerator()
src = {}
Tunnel.bindInterface("policia",src)
--------------------------------------------------------------------------------------------------------------------------------------------------
-- DISPAROS
--------------------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent('atirando')
AddEventHandler('atirando',function(x,y,z)
	local user_id = vRP.getUserId(source)
	if user_id then
		if not vRP.hasPermission(user_id,"policia.permissao") then
			local policiais = vRP.getUsersByPermission("policia.permissao")
			for l,w in pairs(policiais) do
				local player = vRP.getUserSource(w)
				if player then
					TriggerClientEvent("NotifyPush",player,{ time = os.date("%H:%M:%S - %d/%m/%Y"), code = 10, title = "Confronto em andamento", x = x, y = y, z = z, criminal = "Disparos de arma de fogo", rgba = {242,46,46} })
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- P
-----------------------------------------------------------------------------------------------------------------------------------------
local policia = {}
RegisterServerEvent('info:coord:police')
AddEventHandler('info:coord:police',function()
	local source = source
	local user_id = vRP.getUserId(source)
	local uplayer = vRP.getUserSource(user_id)
	local identity = vRP.getUserIdentity(user_id)
	local x,y,z = vRPclient.getPosition(source)
	if vRPclient.getHealth(source) > 101 and vRP.hasPermission(user_id,"policia.permissao") then
		local soldado = vRP.getUsersByPermission("policia.permissao")
		for l,w in pairs(soldado) do
			local player = vRP.getUserSource(parseInt(w))
			if player and player ~= uplayer then
				TriggerClientEvent("NotifyPush",player,{ time = os.date("%H:%M:%S - %d/%m/%Y"), code = 10, title = "Pedido de reforço", x = x, y = y, z = z, police = "Localização recebida de "..identity.name.." "..identity.firstname.."", rgba = {9,142,224} })
			end
		end
		TriggerClientEvent("Notify",source,"importante","Localização enviada com sucesso.")
		vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
	end
end)
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--[ MULTAR ]-------------------------------------------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('multar',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"polpar.permissao") then
		local id = vRP.prompt(source,"Passaporte:","")
		local valor = vRP.prompt(source,"Valor:","")
		local motivo = vRP.prompt(source,"Motivo:","")
		if id == "" or valor == "" or motivo == "" then
			return
		end
		local value = vRP.getUData(parseInt(id),"vRP:multas")
		local multas = json.decode(value) or 0
		vRP.setUData(parseInt(id),"vRP:multas",json.encode(parseInt(multas)+parseInt(valor)))
		local oficialid = vRP.getUserIdentity(user_id)
		local identity = vRP.getUserIdentity(parseInt(id))
		local nplayer = vRP.getUserSource(parseInt(id))
		
		sendLog("multas","```prolog\n[OFICIAL]: "..user_id.." "..oficialid.name.." "..oficialid.firstname.." \n[==============MULTOU==============] \n[PASSAPORTE]: "..id.." "..identity.name.." "..identity.firstname.." \n[VALOR]: $"..vRP.format(parseInt(valor)).." \n[MOTIVO]: "..motivo.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
		
		TriggerClientEvent("Notify",source,"sucesso","Multa aplicada com sucesso.")
		TriggerClientEvent("Notify",nplayer,"importante","Você foi multado em <b>$"..vRP.format(parseInt(valor)).." dólares</b>.<br><b>Motivo:</b> "..motivo..".")
		vRPclient.playSound(source,"Hack_Success","DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CALL
-----------------------------------------------------------------------------------------------------------------------------------------
local blips = {}
RegisterCommand('call',function(source,args,rawCommand)
	local source = source
	local answered = false
	local user_id = vRP.getUserId(source)
	local uplayer = vRP.getUserSource(user_id)
	vRPclient._CarregarObjeto(source,"cellphone@","cellphone_call_to_text","prop_amb_phone",50,28422)
	if user_id then
		local descricao = vRP.prompt(source,"Descrição:","")
		if descricao == "" then
			vRPclient._stopAnim(source,false)
			vRPclient._DeletarObjeto(source)
			return
		end

		local x,y,z = vRPclient.getPosition(source)
		local players = {}
		vRPclient._stopAnim(source,false)
		vRPclient._DeletarObjeto(source)
		local especialidade = false
		if args[1] == "911" then
			players = vRP.getUsersByPermission("policia.permissao")
			especialidade = "Polícia"
		elseif args[1] == "112" then
			players = vRP.getUsersByPermission("ems.permissao")
			especialidade = "Hospital"
		elseif args[1] == "mec" then
			players = vRP.getUsersByPermission("mecanico.permissao")
			especialidade = "Mecânicos"
		elseif args[1] == "adm" then
			players = vRP.getUsersByPermission("teste.permissao")	
			especialidade = "Administradores"
		end
		local adm = ""
		if especialidade == "Administradores" then
			adm = "[ADM] "
		end
		
		vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
		if #players == 0  and especialidade ~= "policiais" then
			TriggerClientEvent("Notify",source,"importante","Não há "..especialidade.." em serviço.")
		else
			local identitys = vRP.getUserIdentity(user_id)
			TriggerClientEvent("Notify",source,"sucesso","Chamado enviado com sucesso.")
			for l,w in pairs(players) do
				local player = vRP.getUserSource(parseInt(w))
				local nuser_id = vRP.getUserId(player)
				if player and player ~= uplayer then
					async(function()
						vRPclient.playSound(player,"Out_Of_Area","DLC_Lowrider_Relay_Race_Sounds")
						TriggerClientEvent('chat:addMessage',player,"CHAMADO",{19,197,43},adm.."Enviado por ^1"..identitys.name.." "..identitys.firstname.."^0 ["..user_id.."], "..descricao)
						local ok = vRP.request(player,"Aceitar o chamado de <b>"..identitys.name.." "..identitys.firstname.."</b>?",30)
						if ok then
							if not answered then
								answered = true
								local identity = vRP.getUserIdentity(nuser_id)
								TriggerClientEvent("Notify",source,"importante","Chamado atendido por <b>"..identity.name.." "..identity.firstname.."</b>, aguarde no local.")
								vRPclient.playSound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
								vRPclient._setGPS(player,x,y)
							else
								TriggerClientEvent("Notify",player,"importante","Chamado ja foi atendido por outra pessoa.")
								vRPclient.playSound(player,"CHECKPOINT_MISSED","HUD_MINI_GAME_SOUNDSET")
							end
						end
						local id = idgens:gen()
						blips[id] = vRPclient.addBlip(player,x,y,z,358,71,"Chamado",0.6,false)
						SetTimeout(300000,function() vRPclient.removeBlip(player,blips[id]) idgens:free(id) end)
					end)
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- Hospital
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('hp',function(source,args,rawCommand)
	if args[1] then
		local user_id = vRP.getUserId(source)
		local identity = vRP.getUserIdentity(user_id)
		if vRP.hasPermission(user_id,"ems.permissao") then
			if user_id then
				TriggerClientEvent('chat:addMessage',-1,identity.name.." "..identity.firstname,rawCommand:sub(4),"Hospital")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- Mecanico
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('mc',function(source,args,rawCommand)
	if args[1] then
		local user_id = vRP.getUserId(source)
		local identity = vRP.getUserIdentity(user_id)
		if vRP.hasPermission(user_id,"mecanico.permissao") then
			if user_id then
				TriggerClientEvent('chat:addMessage',-1,identity.name.." "..identity.firstname,rawCommand:sub(4),"Mecânico")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- Polícia
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('190',function(source,args,rawCommand)
	if args[1] then
		local user_id = vRP.getUserId(source)
		local identity = vRP.getUserIdentity(user_id)
		if vRP.hasPermission(user_id,"policia.permissao") then
			if user_id then
				TriggerClientEvent('chat:addMessage',-1,identity.name.." "..identity.firstname,rawCommand:sub(4),"Polícia")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- id
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('id',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"polpar.permissao") or vRP.hasPermission(user_id,"teste.permissao") then
		if args[1] then
			local nplayer = vRP.getUserSource(parseInt(args[1]))
			if nplayer == nil then
				TriggerClientEvent("Notify",source,"aviso","Passaporte <b>"..vRP.format(args[1]).."</b> indisponível no momento.")
				return
			end
			nuser_id = vRP.getUserId(nplayer)
			if nuser_id then
				local value = vRP.getUData(nuser_id,"vRP:multas")
				local valormultas = json.decode(value) or 0
				local identity = vRP.getUserIdentity(nuser_id)
				local carteira = vRP.getMoney(nuser_id)
				local banco = vRP.getBankMoney(nuser_id)
				vRPclient.setDiv(source,"completerg",".div_completerg { background-color: rgba(0,0,0,0.60); font-size: 13px; font-family: arial; color: #fff; width: 420px; padding: 20px 20px 5px; bottom: 8%; right: 2.5%; position: absolute; border: 1px solid rgba(255,255,255,0.2); letter-spacing: 0.5px; } .local { width: 220px; padding-bottom: 15px; float: left; } .local2 { width: 200px; padding-bottom: 15px; float: left; } .local b, .local2 b { color: #d1257d; }","<div class=\"local\"><b>Nome:</b> "..identity.name.." "..identity.firstname.." ( "..vRP.format(identity.user_id).." )</div><div class=\"local2\"><b>Identidade:</b> "..identity.registration.."</div><div class=\"local\"><b>Idade:</b> "..identity.age.." Anos</div><div class=\"local2\"><b>Telefone:</b> "..identity.phone.."</div><div class=\"local\"><b>Multas pendentes:</b> "..vRP.format(parseInt(valormultas)).."</div><div class=\"local2\"><b>Carteira:</b> "..vRP.format(parseInt(carteira)).."</div><div class=\"local2\"><b>Banco:</b> "..vRP.format(parseInt(banco)).."</div>")
				vRP.request(source,"Você deseja fechar o registro geral?",1000)
				vRPclient.removeDiv(source,"completerg")
			end
		else
			local nplayer = vRPclient.getNearestPlayer(source,2)
			local nuser_id = vRP.getUserId(nplayer)
			if nuser_id then
				local value = vRP.getUData(nuser_id,"vRP:multas")
				local valormultas = json.decode(value) or 0
				local identity = vRP.getUserIdentity(nuser_id)
				local carteira = vRP.getMoney(nuser_id)
				local banco = vRP.getBankMoney(nuser_id)
				vRPclient.setDiv(source,"completerg",".div_completerg { background-color: rgba(0,0,0,0.60); font-size: 13px; font-family: arial; color: #fff; width: 420px; padding: 20px 20px 5px; bottom: 8%; right: 2.5%; position: absolute; border: 1px solid rgba(255,255,255,0.2); letter-spacing: 0.5px; } .local { width: 220px; padding-bottom: 15px; float: left; } .local2 { width: 200px; padding-bottom: 15px; float: left; } .local b, .local2 b { color: #d1257d; }","<div class=\"local\"><b>Nome:</b> "..identity.name.." "..identity.firstname.." ( "..vRP.format(identity.user_id).." )</div><div class=\"local2\"><b>Identidade:</b> "..identity.registration.."</div><div class=\"local\"><b>Idade:</b> "..identity.age.." Anos</div><div class=\"local2\"><b>Telefone:</b> "..identity.phone.."</div><div class=\"local\"><b>Multas pendentes:</b> "..vRP.format(parseInt(valormultas)).."</div><div class=\"local2\"><b>Carteira:</b> "..vRP.format(parseInt(carteira)).."</div><div class=\"local2\"><b>Banco:</b> "..vRP.format(parseInt(banco)).."</div>")
				vRP.request(source,"Você deseja fechar o registro geral?",1000)
				vRPclient.removeDiv(source,"completerg")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- Staff
----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('staff', function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local player = vRP.getUserSource(user_id)
	local oficiais = vRP.getUsersByPermission("teste.permissao")
	local staff = 0
	local staff_nomes = ""
	if user_id then
		for k,v in ipairs(oficiais) do
			local identity = vRP.getUserIdentity(parseInt(v))
			staff_nomes = staff_nomes .. "<b>" .. v .. "</b>: " .. identity.name .. " " .. identity.firstname .. "<br>"
			staff = staff + 1
		end
		TriggerClientEvent("Notify",source,"importante", "Atualmente <b>"..staff.." Staff</b> em serviço.")
		if parseInt(staff) > 0 then
			TriggerClientEvent("Notify",source,"importante", staff_nomes)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PTR
----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('ptr', function(source,args,rawCommand)
 	local user_id = vRP.getUserId(source)
 	local player = vRP.getUserSource(user_id)
 	local oficiais = vRP.getUsersByPermission("policia.permissao")
 	local policia = 0
 	local policia_nomes = ""
 	if user_id then
 		for k,v in ipairs(oficiais) do
 			local identity = vRP.getUserIdentity(parseInt(v))
 			policia_nomes = policia_nomes .. "<b>" .. v .. "</b>: " .. identity.name .. " " .. identity.firstname .. "<br>"
 			policia = policia + 1
 		end
 		TriggerClientEvent("Notify",source,"importante", "Atualmente <b>"..policia.." Policiais</b> em serviço.")
 		if parseInt(policia) > 0 then
	 		TriggerClientEvent("Notify",source,"importante", policia_nomes)
	 	end
 	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- EMS
 ----------------------------------------------------------------------------------------------------------------------------------------
 RegisterCommand('ems', function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local player = vRP.getUserSource(user_id)
	local oficiais = vRP.getUsersByPermission("ems.permissao")
	local paramedicos = 0
	local paramedicos_nomes = ""
	if user_id then
		for k,v in ipairs(oficiais) do
			local identity = vRP.getUserIdentity(parseInt(v))
			paramedicos_nomes = paramedicos_nomes .. "<b>" .. v .. "</b>: " .. identity.name .. " " .. identity.firstname .. "<br>"
			paramedicos = paramedicos + 1
		end
		TriggerClientEvent("Notify",source,"importante", "Atualmente <b>"..paramedicos.." Paramédicos</b> em serviço.")
		if parseInt(paramedicos) > 0 then
			TriggerClientEvent("Notify",source,"importante", paramedicos_nomes)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- Mecs
----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('mec', function(source,args,rawCommand)
 	local user_id = vRP.getUserId(source)
 	local player = vRP.getUserSource(user_id)
 	local oficiais = vRP.getUsersByPermission("mecanico.permissao")
 	local mecanico = 0
 	local mecanico_nomes = ""
 	if user_id then
 		for k,v in ipairs(oficiais) do
 			local identity = vRP.getUserIdentity(parseInt(v))
 			mecanico_nomes = mecanico_nomes .. "<b>" .. v .. "</b>: " .. identity.name .. " " .. identity.firstname .. "<br>"
 			mecanico = mecanico + 1
 		end
 		TriggerClientEvent("Notify",source,"importante", "Atualmente <b>"..mecanico.." Mecânicos</b> em serviço.")
 		if parseInt(mecanico) > 0 then
	 		TriggerClientEvent("Notify",source,"importante", mecanico_nomes)
	 	end
 	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ALGEMAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("vrp_policia:algemar")
AddEventHandler("vrp_policia:algemar",function()
	local source = source
	local user_id = vRP.getUserId(source)
	local nplayer = vRPclient.getNearestPlayer(source,2)
	if nplayer then
		if not vRPclient.isHandcuffed(source) then
			if vRP.getInventoryItemAmount(user_id,"algema") >= 1 then
				if vRPclient.isHandcuffed(nplayer) then
					TriggerClientEvent('carregar',nplayer,source)
					vRPclient._playAnim(source,false,{{"mp_arresting","a_uncuff"}},false)
					SetTimeout(5000,function()
						vRPclient.toggleHandcuff(nplayer)
						TriggerClientEvent('carregar',nplayer,source)
						TriggerClientEvent("sound:source",source,'uncuff',0.1)
						TriggerClientEvent("sound:source",nplayer,'uncuff',0.1)
						TriggerClientEvent('removealgemas',nplayer)
					end)
				else
					TriggerClientEvent('cancelando',source,true)
					TriggerClientEvent('cancelando',nplayer,true)
					TriggerClientEvent('carregar',nplayer,source)
					vRPclient._playAnim(source,false,{{"mp_arrest_paired","cop_p2_back_left"}},false)
					vRPclient._playAnim(nplayer,false,{{"mp_arrest_paired","crook_p2_back_left"}},false)
					SetTimeout(3500,function()
						vRPclient._stopAnim(source,false)
						vRPclient.toggleHandcuff(nplayer)
						TriggerClientEvent('carregar',nplayer,source)
						TriggerClientEvent('cancelando',source,false)
						TriggerClientEvent('cancelando',nplayer,false)
						TriggerClientEvent("sound:source",source,'cuff',0.1)
						TriggerClientEvent("sound:source",nplayer,'cuff',0.1)
						TriggerClientEvent('setalgemas',nplayer)
					end)
				end
			else
				if vRP.hasPermission(user_id,"policia.permissao") or vRP.hasPermission(user_id,"admin.permissao") then
					if vRPclient.isHandcuffed(nplayer) then
						TriggerClientEvent('carregar',nplayer,source)
						vRPclient._playAnim(source,false,{{"mp_arresting","a_uncuff"}},false)
						SetTimeout(5000,function()
							vRPclient.toggleHandcuff(nplayer)
							TriggerClientEvent('carregar',nplayer,source)
							TriggerClientEvent("sound:source",source,'uncuff',0.1)
							TriggerClientEvent("sound:source",nplayer,'uncuff',0.1)
							TriggerClientEvent('removealgemas',nplayer)
						end)
					else
						TriggerClientEvent('cancelando',source,true)
						TriggerClientEvent('cancelando',nplayer,true)
						TriggerClientEvent('carregar',nplayer,source)
						vRPclient._playAnim(source,false,{{"mp_arrest_paired","cop_p2_back_left"}},false)
						vRPclient._playAnim(nplayer,false,{{"mp_arrest_paired","crook_p2_back_left"}},false)
						SetTimeout(3500,function()
							vRPclient._stopAnim(source,false)
							vRPclient.toggleHandcuff(nplayer)
							TriggerClientEvent('carregar',nplayer,source)
							TriggerClientEvent('cancelando',source,false)
							TriggerClientEvent('cancelando',nplayer,false)
							TriggerClientEvent("sound:source",source,'cuff',0.1)
							TriggerClientEvent("sound:source",nplayer,'cuff',0.1)
							TriggerClientEvent('setalgemas',nplayer)
						end)
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CARREGAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("carregarnoh")
AddEventHandler("carregarnoh",function()
	local source = source
	local user_id = vRP.getUserId(source)
	local nplayer = vRPclient.getNearestPlayer(source,2)
	if vRP.hasPermission(user_id,"polpar.permissao") then	
		if nplayer then
			if not vRPclient.isHandcuffed(source) then
				TriggerClientEvent('carregar',nplayer,source)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CV
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('cv',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"polpar.permissao") then
		local nplayer = vRPclient.getNearestPlayer(source,10)
		if nplayer then
			vRPclient.putInNearestVehicleAsPassenger(nplayer,7)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RV
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('rv',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"polpar.permissao") then
		local nplayer = vRPclient.getNearestPlayer(source,10)
		if nplayer then
			vRPclient.ejectVehicle(nplayer)
		end
	end
end)
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--[ PLACA ]--------------------------------------------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("Target:Placa")
AddEventHandler("Target:Placa",function()
	local source = source
	local Vehicle,Network,Plate,Model = vRPclient.VehicleList(source,7)
	local Consult = vRP.query("vehicles/selectVehicle",{ plate = Plate, vehicle = Model })
	local identity = vRP.getUserIdentity(Consult[1].user_id)
	TriggerClientEvent('Notify',source,"sucesso","<b>Passaporte: </b>"..identity.user_id.."<br><b>RG: </b>"..identity.registration.."<br><b>Proprietário: </b>"..identity.name.." "..identity.firstname.."<br><b>ID: </b>  "..identity.age.."<br><b>Celular: </b>"..identity.phone)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RMASCARA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('rmascara',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"polpar.permissao") then
		local nplayer = vRPclient.getNearestPlayer(source,2)
		if nplayer then
			TriggerClientEvent('rmascara',nplayer)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RCHAPEU
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('rchapeu',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"polpar.permissao") then
		local nplayer = vRPclient.getNearestPlayer(source,2)
		if nplayer then
			TriggerClientEvent('rchapeu',nplayer)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RCAPUZ
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('rcapuz',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"polpar.permissao") then
		local nplayer = vRPclient.getNearestPlayer(source,2)
		if nplayer then
			if vRPclient.isCapuz(nplayer) then
				vRPclient.setCapuz(nplayer)
				TriggerClientEvent("Notify",source,"sucesso","Capuz colocado com sucesso.")
			else
				TriggerClientEvent("Notify",source,"importante","A pessoa não está com o capuz na cabeça.")
			end
		end
	end
end)
-----------------------
-- PARAMEDIC:ANIMDEITAR
-----------------------
RegisterServerEvent("paramedic:maca")
AddEventHandler("paramedic:maca",function(nplayer)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id and GetEntityHealth(ped) <= 101 then
		if vRP.hasPermission(user_id,"ems.permissao") then
			TriggerClientEvent("target:pacienteDeitar",nplayer)
		end
	end
end)
---------------------
-- PARAMEDIC:REANIMAR
---------------------
RegisterServerEvent("paramedic:reanimar")
AddEventHandler("paramedic:reanimar",function(nplayer)
	local source = source
	local user_id = vRP.getUserId(source)
	if vRP.hasPermission(user_id,"ems.permissao") then
		local nplayer = vRPclient.getNearestPlayer(source,2)
			if nplayer then
				if user_id and GetEntityHealth(ped) <= 101 then

				local nuser_id = vRP.getUserId(nplayer)
				TriggerClientEvent('cancelando',source,true)
				vRPclient._playAnim(source,false,{{"amb@medic@standing@tendtodead@base","base"},{"mini@cpr@char_a@cpr_str","cpr_pumpchest"}},true)
				TriggerClientEvent("progress",source,30000,"reanimando")

				SetTimeout(30000,function()
					vRPclient.killGod(nplayer)
					vRPclient._stopAnim(source,false)
					TriggerClientEvent('cancelando',source,false)
				end)
			else
				TriggerClientEvent("Notify",source,"importante","A pessoa precisa estar em coma para prosseguir.")
			end
	 	end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
--[ TRATAMENTO - Efetua tratamento mediante pagamento de cobrança ao paciente ]-------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('tratamento2',function(source,args,rawCommand)
	local valor_tratament = 4000 -- Alterar para o valor de tratamento desejado
	local user_id = vRP.getUserId(source)
	local consulta = vRPclient.getNearestPlayer(source,3)
	local nuser_id = vRP.getUserId(consulta)
	local resultado = json.decode(consulta) or 0
	local banco = vRP.getBankMoney(nuser_id)
	local identity =  vRP.getUserIdentity(user_id)
	local identityu = vRP.getUserIdentity(nuser_id)
	if vRP.hasPermission(user_id,"ems.permissao") then
		local nplayer = vRPclient.getNearestPlayer(source,3)
		if nplayer then
			if not vRPclient.isComa(nplayer) then
				if vRP.request(consulta,"Deseja pagar <b>$"..vRP.format(parseInt(valor_tratament)).."</b> dólares para <b>"..identity.name.." "..identity.firstname.."</b>?",30) then
					if banco >= parseInt(valor_tratament) then
						vRP.setBankMoney(nuser_id,parseInt(banco-valor_tratament))
						vRP.giveBankMoney(user_id,parseInt(valor_tratament))
						vRPclient._playAnim(source,true,{{"mp_common","givetake1_a"}},false)
						vRPclient._playAnim(nuser_id,true,{{"mp_common","givetake1_a"}},false)
						TriggerClientEvent("tratamento",nplayer)
						TriggerClientEvent("Notify",source,"sucesso","Recebeu <b>$"..vRP.format(parseInt(valor_tratament)).." dólares</b> de <b>"..identityu.name.. " "..identityu.firstname.."</b>.<br>Tentando tratar o paciente.",10000)
						local player = vRP.getUserSource(parseInt(args[2]))
						if player == nil then
							return
						else
							local identity = vRP.getUserIdentity(user_id)
							TriggerClientEvent("Notify",player,"importante","<b>"..identity.name.." "..identity.firstname.."</b> transferiu <b>$"..vRP.format(parseInt(valor_tratament)).." dólares</b> para sua conta.")
						end
					else
						TriggerClientEvent("Notify",source,"negado","Dinheiro insuficiente.")
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PRESET
-----------------------------------------------------------------------------------------------------------------------------------------
local preset2 = {
	["1"] = {
		["mp_m_freemode_01"] = {
			["hat"] = { item = -1, texture = 0 },
			["pants"] = { item = 56, texture = 0 },
			["vest"] = { item = 0, texture = 0 },
			["bracelet"] = { item = -1, texture = 0 },
			["decals"] = { item = 0, texture = 0 },
			["mask"] = { item = 0, texture = 0 },
			["shoes"] = { item = 16, texture = 0 },
			["t-shirt"] = { item = 15, texture = 0 },
			["torso"] = { item = 15, texture = 0 },
			["accessory"] = { item = 0, texture = 0 },
			["watch"] = { item = -1, texture = 0 },
			["arms"] = { item = 15, texture = 0 },
			["glass"] = { item = 0, texture = 0 },
			["ear"] = { item = -1, texture = 0 }
		},
		["mp_f_freemode_01"] = {
			["hat"] = { item = -1, texture = 0 },
			["pants"] = { item = 57, texture = 0 },
			["vest"] = { item = 0, texture = 0 },
			["bracelet"] = { item = -1, texture = 0 },
			["decals"] = { item = 0, texture = 0 },
			["mask"] = { item = 0, texture = 0 },
			["shoes"] = { item = 16, texture = 0 },
			["t-shirt"] = { item = 15, texture = 0 },
			["torso"] = { item = 15, texture = 0 },
			["accessory"] = { item = 0, texture = 0 },
			["watch"] = { item = -1, texture = 0 },
			["arms"] = { item = 15, texture = 0 },
			["glass"] = { item = 0, texture = 0 },
			["ear"] = { item = -1, texture = 0 }
		}
	},
	["2"] = {
		["mp_m_freemode_01"] = {
			["hat"] = { item = -1, texture = 0 },
			["pants"] = { item = 84, texture = 0 },
			["vest"] = { item = 0, texture = 0 },
			["bracelet"] = { item = -1, texture = 0 },
			["decals"] = { item = 0, texture = 0 },
			["mask"] = { item = 122, texture = 0 },
			["shoes"] = { item = 47, texture = 3 },
			["t-shirt"] = { item = 15, texture = 0 },
			["torso"] = { item = 186, texture = 0 },
			["accessory"] = { item = 0, texture = 0 },
			["watch"] = { item = -1, texture = 0 },
			["arms"] = { item = 110, texture = 3 },
			["glass"] = { item = 0, texture = 0 },
			["ear"] = { item = -1, texture = 0 }
		},
		["mp_f_freemode_01"] = {
			["hat"] = { item = -1, texture = 0 },
			["pants"] = { item = 86, texture = 0 },
			["vest"] = { item = 0, texture = 0 },
			["bracelet"] = { item = -1, texture = 0 },
			["decals"] = { item = 90, texture = 0 },
			["mask"] = { item = 122, texture = 0 },
			["shoes"] = { item = 48, texture = 3 },
			["t-shirt"] = { item = 15, texture = 0 },
			["torso"] = { item = 188, texture = 0 },
			["accessory"] = { item = 0, texture = 0 },
			["watch"] = { item = -1, texture = 0 },
			["arms"] = { item = 127, texture = 3 },
			["glass"] = { item = 0, texture = 0 },
			["ear"] = { item = -1, texture = 0 }
		}
	}
}
--------------------
-- PLAYER:PRESETBURN
--------------------
RegisterServerEvent("paramedic:presetBurn")
AddEventHandler("paramedic:presetBurn",function(nplayer)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if  vRP.hasPermission(user_id,"ems.permissao") then
			local model = vRP.modelPlayer(nplayer)

			if model == "mp_m_freemode_01" or "mp_f_freemode_01" then
				TriggerClientEvent("updateRoupas",nplayer,preset2["1"][model])
			end
		end
	end
end)
-----------------------
-- PLAYER:PRESETPLASTER
-----------------------
RegisterServerEvent("paramedic:presetPlaster")
AddEventHandler("paramedic:presetPlaster",function(nplayer)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		if  vRP.hasPermission(user_id,"ems.permissao") then
			local model = vRP.modelPlayer(nplayer)

			if model == "mp_m_freemode_01" or "mp_f_freemode_01" then
				TriggerClientEvent("updateRoupas",nplayer,preset2["2"][model])
			end
		end
	end
end)
----------------------------------------------------------------------------------------------------
-- ENTRAR EM SERVIÇO POLÍCIA
----------------------------------------------------------------------------------------------------
RegisterCommand('toogle',function(source,args,rawCommand)
	local user_id = vRP.getUserId(source)
	local identity = vRP.getUserIdentity(user_id)

	if vRP.hasGroup(user_id,"ComandanteBaep") then
		vRP.addUserGroup(user_id,"PaisanaComandanteBaep")
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaComandanteBaep") then
		vRP.addUserGroup(user_id,"ComandanteBaep")
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

    -------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"CoronelBaep") then
		vRP.addUserGroup(user_id,"PaisanaCoronelBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCoronelBaep") then
		vRP.addUserGroup(user_id,"CoronelBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

    -------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"TenenteCoronelBaep") then
		vRP.addUserGroup(user_id,"PaisanaTenenteCoronelBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTenenteCoronelBaep") then
		vRP.addUserGroup(user_id,"TenenteCoronelBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"MajorBaep") then
		vRP.addUserGroup(user_id,"PaisanaMajorBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMajorBaep") then
		vRP.addUserGroup(user_id,"MajorBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"CapitaoBaep") then
		vRP.addUserGroup(user_id,"PaisanaCapitaoBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCapitaoBaep") then
		vRP.addUserGroup(user_id,"CapitaoBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"1TenenteBaep") then
		vRP.addUserGroup(user_id,"Paisana1TenenteBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1TenenteBaep") then
		vRP.addUserGroup(user_id,"1TenenteBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"2TenenteBaep") then
		vRP.addUserGroup(user_id,"Paisana2TenenteBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2TenenteBaep") then
		vRP.addUserGroup(user_id,"2TenenteBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"AspiranteBaep") then
		vRP.addUserGroup(user_id,"PaisanaAspiranteBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAspiranteBaep") then
		vRP.addUserGroup(user_id,"AspiranteBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"SubTenenteBaep") then
		vRP.addUserGroup(user_id,"PaisanaSubTenenteBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSubTenenteBaep") then
		vRP.addUserGroup(user_id,"SubTenenteBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"1SargentoBaep") then
		vRP.addUserGroup(user_id,"Paisana1SargentoBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1SargentoBaep") then
		vRP.addUserGroup(user_id,"1SargentoBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"2SargentoBaep") then
		vRP.addUserGroup(user_id,"Paisana2SargentoBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2SargentoBaep") then
		vRP.addUserGroup(user_id,"2SargentoBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"3SargentoBaep") then
		vRP.addUserGroup(user_id,"Paisana3SargentoBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana3SargentoBaep") then
		vRP.addUserGroup(user_id,"3SargentoBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"CaboBaep") then
		vRP.addUserGroup(user_id,"PaisanaCaboBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCaboBaep") then
		vRP.addUserGroup(user_id,"CaboBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"SoldadoBaep") then
		vRP.addUserGroup(user_id,"PaisanaSoldadoBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSoldadoBaep") then
		vRP.addUserGroup(user_id,"SoldadoBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"RecrutaBaep") then
		vRP.addUserGroup(user_id,"PaisanaRecrutaBaep")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaRecrutaBaep") then
		vRP.addUserGroup(user_id,"RecrutaBaep")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Baep",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)


	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------


	elseif vRP.hasGroup(user_id,"Delegado") then
		vRP.addUserGroup(user_id,"PaisanaDelegado")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaDelegado") then
		vRP.addUserGroup(user_id,"Delegado")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Civil",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"Escrivao") then
		vRP.addUserGroup(user_id,"PaisanaEscrivao")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaEscrivao") then
		vRP.addUserGroup(user_id,"Escrivao")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Civil",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"PeritoCriminal") then
		vRP.addUserGroup(user_id,"PaisanaPeritoCriminal")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaPeritoCriminal") then
		vRP.addUserGroup(user_id,"PeritoCriminal")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Civil",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"Investigador") then
		vRP.addUserGroup(user_id,"PaisanaInvestigador")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaInvestigador") then
		vRP.addUserGroup(user_id,"Investigador")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Civil",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"AgenteCriminal") then
		vRP.addUserGroup(user_id,"PaisanaAgenteCriminal")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAgenteCriminal") then
		vRP.addUserGroup(user_id,"AgenteCriminal")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Civil",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)
		

	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------


	elseif vRP.hasGroup(user_id,"Comandante") then
		vRP.addUserGroup(user_id,"PaisanaComandante")
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaComandante") then
		vRP.addUserGroup(user_id,"Comandante")
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

    -------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Coronel") then
		vRP.addUserGroup(user_id,"PaisanaCoronel")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCoronel") then
		vRP.addUserGroup(user_id,"Coronel")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

    -------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"TenenteCoronel") then
		vRP.addUserGroup(user_id,"PaisanaTenenteCoronel")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTenenteCoronel") then
		vRP.addUserGroup(user_id,"TenenteCoronel")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Major") then
		vRP.addUserGroup(user_id,"PaisanaMajor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMajor") then
		vRP.addUserGroup(user_id,"Major")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Capitao") then
		vRP.addUserGroup(user_id,"PaisanaCapitao")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCapitao") then
		vRP.addUserGroup(user_id,"Capitao")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"1Tenente") then
		vRP.addUserGroup(user_id,"Paisana1Tenente")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1Tenente") then
		vRP.addUserGroup(user_id,"1Tenente")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"2Tenente") then
		vRP.addUserGroup(user_id,"Paisana2Tenente")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2Tenente") then
		vRP.addUserGroup(user_id,"2Tenente")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Aspirante") then
		vRP.addUserGroup(user_id,"PaisanaAspirante")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAspirante") then
		vRP.addUserGroup(user_id,"Aspirante")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"SubTenente") then
		vRP.addUserGroup(user_id,"PaisanaSubTenente")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSubTenente") then
		vRP.addUserGroup(user_id,"SubTenente")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"1Sargento") then
		vRP.addUserGroup(user_id,"Paisana1Sargento")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1Sargento") then
		vRP.addUserGroup(user_id,"1Sargento")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"2Sargento") then
		vRP.addUserGroup(user_id,"Paisana2Sargento")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2Sargento") then
		vRP.addUserGroup(user_id,"2Sargento")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"3Sargento") then
		vRP.addUserGroup(user_id,"Paisana3Sargento")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana3Sargento") then
		vRP.addUserGroup(user_id,"3Sargento")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Cabo") then
		vRP.addUserGroup(user_id,"PaisanaCabo")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCabo") then
		vRP.addUserGroup(user_id,"Cabo")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Soldado") then
		vRP.addUserGroup(user_id,"PaisanaSoldado")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSoldado") then
		vRP.addUserGroup(user_id,"Soldado")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Recruta") then
		vRP.addUserGroup(user_id,"PaisanaRecruta")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaRecruta") then
		vRP.addUserGroup(user_id,"Recruta")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Milítar",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)


	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------
	
	
	elseif vRP.hasGroup(user_id,"Marechal") then
		vRP.addUserGroup(user_id,"PaisanaMarechal")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMarechal") then
		vRP.addUserGroup(user_id,"Marechal")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

    -------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"GeneralExercito") then
		vRP.addUserGroup(user_id,"PaisanaGeneralExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaGeneralExercito") then
		vRP.addUserGroup(user_id,"GeneralExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"GeneralDivisao") then
		vRP.addUserGroup(user_id,"PaisanaGeneralDivisao")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaGeneralDivisao") then
		vRP.addUserGroup(user_id,"GeneralDivisao")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"GeneralBrigada") then
		vRP.addUserGroup(user_id,"PaisanaGeneralBrigada")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaGeneralBrigada") then
		vRP.addUserGroup(user_id,"GeneralBrigada")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"CoronelExercito") then
		vRP.addUserGroup(user_id,"PaisanaCoronelExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCoronelExercito") then
		vRP.addUserGroup(user_id,"CoronelExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"TenenteCoronelExercito") then
		vRP.addUserGroup(user_id,"PaisanaTenenteCoronelExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTenenteCoronelExercito") then
		vRP.addUserGroup(user_id,"TenenteCoronelExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"MajorExercito") then
		vRP.addUserGroup(user_id,"PaisanaMajorExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMajorExercito") then
		vRP.addUserGroup(user_id,"MajorExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"CapitaoExercito") then
		vRP.addUserGroup(user_id,"PaisanaCapitaoExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCapitaoExercito") then
		vRP.addUserGroup(user_id,"CapitaoExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"1TenenteExercito") then
		vRP.addUserGroup(user_id,"Paisana1TenenteExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1TenenteExercito") then
		vRP.addUserGroup(user_id,"1TenenteExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"2TenenteExercito") then
		vRP.addUserGroup(user_id,"Paisana2TenenteExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2TenenteExercito") then
		vRP.addUserGroup(user_id,"2TenenteExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"AspiranteExercito") then
		vRP.addUserGroup(user_id,"PaisanaAspiranteExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAspiranteExercito") then
		vRP.addUserGroup(user_id,"AspiranteExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"SubTenenteExercito") then
		vRP.addUserGroup(user_id,"PaisanaSubTenenteExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSubTenenteExercito") then
		vRP.addUserGroup(user_id,"SubTenenteExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"1SargentoExercito") then
		vRP.addUserGroup(user_id,"Paisana1SargentoExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1SargentoExercito") then
		vRP.addUserGroup(user_id,"1SargentoExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"2SargentoExercito") then
		vRP.addUserGroup(user_id,"Paisana2SargentoExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2SargentoExercito") then
		vRP.addUserGroup(user_id,"2SargentoExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"3SargentoExercito") then
		vRP.addUserGroup(user_id,"Paisana3SargentoExercito")
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana3SargentoExercito") then
		vRP.addUserGroup(user_id,"3SargentoExercito")
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

    -------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"CaboExercito") then
		vRP.addUserGroup(user_id,"PaisanaCaboExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCaboExercito") then
		vRP.addUserGroup(user_id,"CaboExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"TaifeiroMor") then
		vRP.addUserGroup(user_id,"PaisanaTaifeiroMor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTaifeiroMor") then
		vRP.addUserGroup(user_id,"TaifeiroMor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Taifeiro1Clasee") then
		vRP.addUserGroup(user_id,"PaisanaTaifeiro1Clasee")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTaifeiro1Clasee") then
		vRP.addUserGroup(user_id,"Taifeiro1Clasee")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"Taifeiro2Clasee") then
		vRP.addUserGroup(user_id,"PaisanaTaifeiro2Clasee")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTaifeiro2Clasee") then
		vRP.addUserGroup(user_id,"Taifeiro2Clasee")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"SoldadoExercito") then
		vRP.addUserGroup(user_id,"PaisanaSoldadoExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSoldadoExercito") then
		vRP.addUserGroup(user_id,"SoldadoExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"RecrutaExercito") then
		vRP.addUserGroup(user_id,"PaisanaRecrutaExercito")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaRecrutaExercito") then
		vRP.addUserGroup(user_id,"RecrutaExercito")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Exército",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)


	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------


	elseif vRP.hasGroup(user_id,"DelegadoFederal") then
		vRP.addUserGroup(user_id,"PaisanaDelegadoFederal")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaDelegadoFederal") then
		vRP.addUserGroup(user_id,"DelegadoFederal")
		
		TriggerEvent("blipsystem:serviceEnter",source,"FEDERAL",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"AgenteEspecial") then
		vRP.addUserGroup(user_id,"PaisanaAgenteEspecial")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAgenteEspecial") then
		vRP.addUserGroup(user_id,"AgenteEspecial")
		
		TriggerEvent("blipsystem:serviceEnter",source,"FEDERAL",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"AgentePrimeiraClasse") then
		vRP.addUserGroup(user_id,"PaisanaAgentePrimeiraClasse")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAgentePrimeiraClasse") then
		vRP.addUserGroup(user_id,"AgentePrimeiraClasse")
		
		TriggerEvent("blipsystem:serviceEnter",source,"FEDERAL",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"AgenteSegundaClasse") then
		vRP.addUserGroup(user_id,"PaisanaAgenteSegundaClasse")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAgenteSegundaClasse") then
		vRP.addUserGroup(user_id,"AgenteSegundaClasse")
		
		TriggerEvent("blipsystem:serviceEnter",source,"FEDERAL",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"AgenteTerceiraClasse") then
		vRP.addUserGroup(user_id,"PaisanaAgenteTerceiraClasse")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAgenteTerceiraClasse") then
		vRP.addUserGroup(user_id,"AgenteTerceiraClasse")
		
		TriggerEvent("blipsystem:serviceEnter",source,"FEDERAL",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"Aluno") then
		vRP.addUserGroup(user_id,"PaisanaAluno")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAluno") then
		vRP.addUserGroup(user_id,"Aluno")
		
		TriggerEvent("blipsystem:serviceEnter",source,"FEDERAL",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)


	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"InspetorGeral") then
		vRP.addUserGroup(user_id,"PaisanaInspetorGeral")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaInspetorGeral") then
		vRP.addUserGroup(user_id,"InspetorGeral")
		
		TriggerEvent("blipsystem:serviceEnter",source,"GCM",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"Corregedor") then
		vRP.addUserGroup(user_id,"PaisanaCorregedor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCorregedor") then
		vRP.addUserGroup(user_id,"Corregedor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"GCM",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"InspetorAdjunto") then
		vRP.addUserGroup(user_id,"PaisanaInspetorAdjunto")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaInspetorAdjunto") then
		vRP.addUserGroup(user_id,"InspetorAdjunto")
		
		TriggerEvent("blipsystem:serviceEnter",source,"GCM",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"Inspetor") then
		vRP.addUserGroup(user_id,"PaisanaInspetor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaInspetor") then
		vRP.addUserGroup(user_id,"Inspetor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"GCM",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"SubInspetor") then
		vRP.addUserGroup(user_id,"PaisanaSubInspetor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSubInspetor") then
		vRP.addUserGroup(user_id,"SubInspetor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"GCM",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)
	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"Coordenador") then
		vRP.addUserGroup(user_id,"PaisanaCoordenador")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCoordenador") then
		vRP.addUserGroup(user_id,"Coordenador")
		
		TriggerEvent("blipsystem:serviceEnter",source,"GCM",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"ClasseA") then
		vRP.addUserGroup(user_id,"PaisanaClasseA")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaClasseA") then
		vRP.addUserGroup(user_id,"ClasseA")
		
		TriggerEvent("blipsystem:serviceEnter",source,"GCM",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"ClasseB") then
		vRP.addUserGroup(user_id,"PaisanaClasseB")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaClasseB") then
		vRP.addUserGroup(user_id,"ClasseB")
		
		TriggerEvent("blipsystem:serviceEnter",source,"GCM",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)


	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------


	elseif vRP.hasGroup(user_id,"DiretorPrf") then
		vRP.addUserGroup(user_id,"PaisanaDiretorPrf")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaDiretorPrf") then
		vRP.addUserGroup(user_id,"DiretorPrf")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"Coordenador") then
		vRP.addUserGroup(user_id,"PaisanaCoordenador")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCoordenador") then
		vRP.addUserGroup(user_id,"Coordenador")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"ChefeDivisao") then
		vRP.addUserGroup(user_id,"PaisanaChefeDivisao")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaChefeDivisao") then
		vRP.addUserGroup(user_id,"ChefeDivisao")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)	

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"ChefeServico") then
		vRP.addUserGroup(user_id,"PaisanaChefeServico")
		
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaChefeServico") then
		vRP.addUserGroup(user_id,"ChefeServico")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"ChefeSecao") then
		vRP.addUserGroup(user_id,"PaisanaChefeSecao")
		
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaChefeSecao") then
		vRP.addUserGroup(user_id,"ChefeSecao")

		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)	
		
	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"ChefeSetor") then
		vRP.addUserGroup(user_id,"PaisanaChefeSetor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaChefeSetor") then
		vRP.addUserGroup(user_id,"ChefeSetor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"ChefeNucleo") then
		vRP.addUserGroup(user_id,"PaisanaChefeNucleo")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaChefeNucleo") then
		vRP.addUserGroup(user_id,"ChefeNucleo")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"ClasseEspecial") then
		vRP.addUserGroup(user_id,"PaisanaClasseEspecial")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaClasseEspecial") then
		vRP.addUserGroup(user_id,"ClasseEspecial")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"PrimeiraClasse") then
		vRP.addUserGroup(user_id,"PaisanaPrimeiraClasse")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaPrimeiraClasse") then
		vRP.addUserGroup(user_id,"PrimeiraClasse")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"SegundaClasse") then
		vRP.addUserGroup(user_id,"PaisanaSegundaClasse")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSegundaClasse") then
		vRP.addUserGroup(user_id,"SegundaClasse")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"TerceiraClasse") then
		vRP.addUserGroup(user_id,"PaisanaTerceiraClasse")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTerceiraClasse") then
		vRP.addUserGroup(user_id,"TerceiraClasse")
		
		TriggerEvent("blipsystem:serviceEnter",source,"PRF",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)
		
		
	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------


	elseif vRP.hasGroup(user_id,"ComandanteRota") then
		vRP.addUserGroup(user_id,"PaisanaComandanteRota")
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaComandanteRota") then
		vRP.addUserGroup(user_id,"ComandanteRota")
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

    -------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"CoronelRota") then
		vRP.addUserGroup(user_id,"PaisanaCoronelRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCoronelRota") then
		vRP.addUserGroup(user_id,"CoronelRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

    -------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"TenenteCoronelRota") then
		vRP.addUserGroup(user_id,"PaisanaTenenteCoronelRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTenenteCoronelRota") then
		vRP.addUserGroup(user_id,"TenenteCoronelRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"MajorRota") then
		vRP.addUserGroup(user_id,"PaisanaMajorRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMajorRota") then
		vRP.addUserGroup(user_id,"MajorRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"CapitaoRota") then
		vRP.addUserGroup(user_id,"PaisanaCapitaoRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCapitaoRota") then
		vRP.addUserGroup(user_id,"CapitaoRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"1TenenteRota") then
		vRP.addUserGroup(user_id,"Paisana1TenenteRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1TenenteRota") then
		vRP.addUserGroup(user_id,"1TenenteRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"2TenenteRota") then
		vRP.addUserGroup(user_id,"Paisana2TenenteRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2TenenteRota") then
		vRP.addUserGroup(user_id,"2TenenteRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"AspiranteRota") then
		vRP.addUserGroup(user_id,"PaisanaAspiranteRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAspiranteRota") then
		vRP.addUserGroup(user_id,"AspiranteRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"SubTenenteRota") then
		vRP.addUserGroup(user_id,"PaisanaSubTenenteRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSubTenenteRota") then
		vRP.addUserGroup(user_id,"SubTenenteRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"1SargentoRota") then
		vRP.addUserGroup(user_id,"Paisana1SargentoRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1SargentoRota") then
		vRP.addUserGroup(user_id,"1SargentoRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"2SargentoRota") then
		vRP.addUserGroup(user_id,"Paisana2SargentoRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2SargentoRota") then
		vRP.addUserGroup(user_id,"2SargentoRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"3SargentoRota") then
		vRP.addUserGroup(user_id,"Paisana3SargentoRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana3SargentoRota") then
		vRP.addUserGroup(user_id,"3SargentoRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"CaboRota") then
		vRP.addUserGroup(user_id,"PaisanaCaboRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCaboRota") then
		vRP.addUserGroup(user_id,"CaboRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"SoldadoRota") then
		vRP.addUserGroup(user_id,"PaisanaSoldadoRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSoldadoRota") then
		vRP.addUserGroup(user_id,"SoldadoRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

    elseif vRP.hasGroup(user_id,"RecrutaRota") then
		vRP.addUserGroup(user_id,"PaisanaRecrutaRota")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaRecrutaRota") then
		vRP.addUserGroup(user_id,"RecrutaRota")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Rota",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)


	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"ComandanteTor") then
		vRP.addUserGroup(user_id,"PaisanaComandanteTor")
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaComandanteTor") then
		vRP.addUserGroup(user_id,"ComandanteTor")
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"CoronelTor") then
		vRP.addUserGroup(user_id,"PaisanaCoronelTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCoronelTor") then
		vRP.addUserGroup(user_id,"CoronelTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"TenenteCoronelTor") then
		vRP.addUserGroup(user_id,"PaisanaTenenteCoronelTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaTenenteCoronelTor") then
		vRP.addUserGroup(user_id,"TenenteCoronelTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"MajorTor") then
		vRP.addUserGroup(user_id,"PaisanaMajorTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMajorTor") then
		vRP.addUserGroup(user_id,"MajorTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"CapitaoTor") then
		vRP.addUserGroup(user_id,"PaisanaCapitaoTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCapitaoTor") then
		vRP.addUserGroup(user_id,"CapitaoTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"1TenenteTor") then
		vRP.addUserGroup(user_id,"Paisana1TenenteTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1TenenteTor") then
		vRP.addUserGroup(user_id,"1TenenteTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"2TenenteTor") then
		vRP.addUserGroup(user_id,"Paisana2TenenteTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2TenenteTor") then
		vRP.addUserGroup(user_id,"2TenenteTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"AspiranteTor") then
		vRP.addUserGroup(user_id,"PaisanaAspiranteTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaAspiranteTor") then
		vRP.addUserGroup(user_id,"AspiranteTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"SubTenenteTor") then
		vRP.addUserGroup(user_id,"PaisanaSubTenenteTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSubTenenteTor") then
		vRP.addUserGroup(user_id,"SubTenenteTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"1SargentoTor") then
		vRP.addUserGroup(user_id,"Paisana1SargentoTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana1SargentoTor") then
		vRP.addUserGroup(user_id,"1SargentoTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"2SargentoTor") then
		vRP.addUserGroup(user_id,"Paisana2SargentoTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana2SargentoTor") then
		vRP.addUserGroup(user_id,"2SargentoTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"3SargentoTor") then
		vRP.addUserGroup(user_id,"Paisana3SargentoTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"Paisana3SargentoTor") then
		vRP.addUserGroup(user_id,"3SargentoTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"CaboTor") then
		vRP.addUserGroup(user_id,"PaisanaCaboTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaCaboTor") then
		vRP.addUserGroup(user_id,"CaboTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"SoldadoTor") then
		vRP.addUserGroup(user_id,"PaisanaSoldadoTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaSoldadoTor") then
		vRP.addUserGroup(user_id,"SoldadoTor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"RecrutaTor") then
		vRP.addUserGroup(user_id,"PaisanaRecrutaTor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaRecrutaTor") then
		vRP.addUserGroup(user_id,"RecrutaTor")
	
	TriggerEvent("blipsystem:serviceEnter",source,"Tor",3)
	TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)


	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------


    elseif vRP.hasGroup(user_id,"LiderMecanico") then
		vRP.addUserGroup(user_id,"PaisanaMecanicoLider")
		
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMecanicoLider") then
		vRP.addUserGroup(user_id,"LiderMecanico")
		
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)


	elseif vRP.hasGroup(user_id,"Mecanico") then
		vRP.addUserGroup(user_id,"PaisanaMecanico")
		
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMecanico") then
		vRP.addUserGroup(user_id,"Mecanico")
		
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)	
		
	-------------------------------------------------------------------------
	--=====================================================================--
	-------------------------------------------------------------------------

	elseif vRP.hasGroup(user_id,"Diretor") then
		vRP.addUserGroup(user_id,"PaisanaDiretor")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaDiretor") then
		vRP.addUserGroup(user_id,"Diretor")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Diretor",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"Medico") then
		vRP.addUserGroup(user_id,"PaisanaMedico")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaMedico") then
		vRP.addUserGroup(user_id,"Medico")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Médico",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"Paramedico") then
		vRP.addUserGroup(user_id,"PaisanaParamedico")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaParamedico") then
		vRP.addUserGroup(user_id,"Paramedico")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Paramédico",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)

	-------------------------------------------------------------------------
	
	elseif vRP.hasGroup(user_id,"Enfermeiro") then
		vRP.addUserGroup(user_id,"PaisanaEnfermeiro")
		
		TriggerEvent("blipsystem:serviceExit",source)
		TriggerClientEvent("Notify",source,"sucesso","Você saiu de serviço.",5000)

	elseif vRP.hasGroup(user_id,"PaisanaEnfermeiro") then
		vRP.addUserGroup(user_id,"Enfermeiro")
		
		TriggerEvent("blipsystem:serviceEnter",source,"Enfermeiro",6)
		TriggerClientEvent("Notify",source,"sucesso","Você entrou em serviço.",5000)
	end
end)