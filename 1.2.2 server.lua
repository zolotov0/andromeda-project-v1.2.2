gg.setVisible(false)
local ANDROMEDA_VERSION = "v1.2.2 [ALPHA TEST]"
local Storage = "/storage/emulated/0/.Andromeda/Config.conf"
local mainHost = "https://andromeda-project.space";
local start_time = os.time()
local ignore = false
local mainPath = gg.EXT_STORAGE .. '/.Andromeda';
local onlineLossNum = 0;
local AntiBanAddress, AntiBanStatus, SaveStatus = 0, false, 3;
local ExternalFunction = {}
local helpError = {
    ['server'] = {"<font color='#ff9100'>SERVER ERROR</font>","⚠️ Server connection error. The script could not be run due to a fatal error.<br>ℹ️ <strong>Client version " .. ANDROMEDA_VERSION .. "</strong><br><br>🌐<i>Official Community @zolotov_script or @Kaban_prod.</i>"},
    ['gg'] = {"<font color='#ff9100'>SETUP ERROR</font>", "⚠️ For safety, download Game Guardian from the official telegram channel.<br>Your GameGuardian package <strong><font color='#fcba03'>" .. gg['PACKAGE'] .. "</font></strong> allowed package <strong><font color='#42f563'>com.andromeda.project</font></strong>.<br>ℹ️ <strong>Client version " .. ANDROMEDA_VERSION .. "</strong><br><br>🌐<i>Official Community @zolotov_script or @Kaban_prod.</i>"},
}

function scriptClose(header, text, noCritical)
	gg.setVisible(false)
	if (noCritical) then
         local toast = gg.colorAlert(header, text, database.BUTTON_EXIT, nil, database.BUTTON_IGNORE)
         if (toast ~= nil) and (toast ~= 1) then
             ignore = true
             gg.colorAlert(database.WARNING, database.IGNORE_WARNING .. database.LINK_TG_ALERT)
             return
         end
    else
         gg.colorAlert(header, text)
    end
	gg.clearResults()
	gg.setVisible(true)
	os.exit()
end

function GGSave()
	if (gg.BUILD ~= 2280228) then
		scriptClose(helpError.gg[1], helpError.gg[2])
	end
end

function AntiBanFatal()
	AntiBanUpdate(true)
	gg.colorAlert(database['ANTIBAN_FATAL_HEADER'], database['ANTIBAN_FATAL'])
	os.exit()
end

local initAntiBan = function()
	local metadata;

	function getMetadata()
		local a = gg.getRangesList('global-metadata.dat')
		if (#a > 0) then
			return a
		else
			return false
		end
	end

	function getCorrectClassname(tab)
		local t, temp = {}, {}
		for i, v in ipairs(tab) do
			temp[#temp + 1], temp[#temp + 2] = {address = v.address - 1, flags = 1}, {address = v.address + v.strLen, flags = 1}
		end
		temp = gg.getValues(temp)
		for i = 1, #temp, 2 do
			if (temp[i].value == 0) and (temp[i + 1].value == 0) then
				table.insert(t, tab[(i + 1) / 2])
			end
		end
		return t
	end

	function is_already_in_table(val, tab)
		for i, v in ipairs(tab) do
			if (val == v.address) then
				return true
			end
		end
		return false
	end

	function getField(Name, Offset, Type)
		gg.setVisible(false)
		gg.clearResults()
		gg.setRanges(-1)
		gg.searchNumber(':' .. Name, 4, false, gg.SIGH_EQUAL, metadata[1].start, metadata[1]['end'])
		local r = gg.getResults(gg.getResultsCount())
		gg.clearResults()

		if (#r == 0) then
			AntiBanFatal();
		end

		local count = #r / #Name
		local t = {}
		for i = 1, count do
			local index = ((i - 1) * #Name) + 1
			r[index].strLen = #Name
			table.insert(t, r[index])
		end

		local a = getCorrectClassname(t)

		if (#a == 0) then
			AntiBanFatal();
		end

		gg.setRanges(4)
		gg.loadResults(a)
		gg.searchPointer(0)

		local r = gg.getResults(gg.getResultsCount())
		local t = {}
		for i, v in ipairs(r) do
			local a = {{address = v.address - 0x10, flags = 1}, {address = v.address + 0x8, flags = 32}}
			a = gg.getValues(a)
			if (a[2].value >= metadata[1].start) and (a[2].value<metadata[1]['end']) then
				table.insert(t, a[1])
			end
		end

		gg.setRanges(32)
		gg.loadResults(t)
		gg.searchPointer(0)
		gg.loadResults(gg.getResults(gg.getResultsCount()))
		gg.searchPointer(0)

		local r = gg.getResults(gg.getResultsCount())
		local t = {}
		for i, v in ipairs(r) do
			if (not is_already_in_table(v.value, t)) then
				table.insert(t, {address = v.value + Offset, flags = Type})
			end
		end

		if (#t == 0) then
			AntiBanFatal();
		end
		AntiBanAddress = t[1].address;
		AntiBanStatus = true;
	end

	metadata = getMetadata()

	if (not metadata) then
		AntiBanFatal();
	end

	getField('NetworkingPeer', 0x188, 4)
	gg.clearResults()
end

mainPathBuilder = gg.EXT_STORAGE .. '/.Andromeda'
file.mkdir(mainPathBuilder)

function removeBytes(str, byte1, byte2)
    local result = ""
  	local bytesValue = gg.bytes(str)
    for i = 1, #str do
        local byteValue = bytesValue[i]
        if (byteValue ~= byte1) and (byteValue ~= byte2) then
            result = result .. str:sub(i, i)
        end
    end
    return result
end

function ConnectionError()
	gg.colorAlert(helpError.server[1], helpError.server[2], 'exit')
	gg.clearResults()
	gg.setVisible(true)
	return os.exit()
end

local function AES(str, mode)
    local status, content = pcall(string['AES'], str, 'PpNQF5QwkUX8YZYb', mode)
    if (not status) then
        ConnectionError()
    else
        return content
    end
end

function ServerConnection(link, option)
    local err, response = pcall(http['GET'], mainHost .. link)
    if (err) then
        return response
    else
    	if (onlineLossNum < 5 and option) then
    		gg.toast(string.format(database.ONLINE_LOSS, onlineLossNum))
    		onlineLossNum = onlineLossNum + 1
    	else
        	ConnectionError()
        end
    end
end

function isAllowedString(inputString)
    local pattern = "^[a-zA-Z0-9_]+$"
    return string.match(inputString, pattern) ~= nil
end

function isValidName(NickName)
    if (NickName == 0) or (#NickName < 3) or (#NickName > 32) or (not isAllowedString(NickName)) then
        gg.colorAlert(database.REGISTER_ERROR_HEADER, database.REGISTER_ERROR)
        return false;
    else
        return true;
    end
end

function OnlineManager(time)
    if (os.time() - start_time >= time) then
        onlineUpdate()
		start_time = os.time()
    end
end

function SpentTime(time, mode)
	if (mode) then
		expendTime = os.time()
	else
		if (os.time() - expendTime >= time) then
			ServerConnection('/Script/Profile/SpentTime.php?data=' .. AES('{"ID":"' .. ID .. '", "SPENT":' .. os.time() - expendTime .. '}', 'enc'), true)
			expendTime = os.time()
		end
	end
end

function Register(isFirst, nick, ref)
    if (isFirst) then
        randomNick = ServerConnection('/Script/Register/Generator.php')
        Ref = ""
    else
        randomNick = nick
        Ref = ref
    end
    local prompt = gg.prompt({database.REGISTER_HEADER .. '\n\n' .. database.REGISTER_NICK,
     database.REGISTER_REFERAL}, {randomNick, Ref}, {'text', 'text'})
    if (prompt ~= nil) then
        if (prompt[1] ~= '') and (isValidName(prompt[1])) then
            deviceInfo = getPhoneInfo()['brand'] .. ' ' .. getPhoneInfo()['model']
            text = AES([[{"NICK":"]] .. prompt[1] .. [[", "REF":"]] .. prompt[2] .. 
            [[", "DEVICE":"]] .. deviceInfo .. [[", "ID":"]] .. ID .. [[", "VERSION":"]] .. ANDROMEDA_VERSION .. [[", "LOCAL":"]] .. userInfo['LOCAL'] .. [["}]],'enc')
            if (removeBytes(ServerConnection('/Script/Register/Registration.php?data=' .. text), 10, 13) == 'Success') then
                gg.colorAlert(database.REGISTER_SUC_HEADER, database.REGISTER_SUC)
                return
            else
                gg.colorAlert(database.REGISTER_ERROR_HEADER, database.REGISTER_ERROR)
                Register(false, prompt[1], prompt[2])
            end
        else
            Register(false, prompt[1], prompt[2])
        end
    else
		gg.clearResults()
        gg.setVisible(true)
        os.exit()
    end
end

function getRandomString(offset)
    local _string = ''
    for i = 1, offset do
        _string = _string .. string.char(math.random(0, 255))
    end
    return _string
end

function StorageConnect()
    if (file.exists(Storage)) then
         load(AES(file.readFile(Storage), "dec"))()
    else
         io.open(Storage, "w+"):write(AES([[ID = "]] .. string['getHash'](getRandomString(32)) .. [["]], "enc"))
         StorageConnect()
    end
end

function ServerSetup()
    token = string['getHash'](getRandomString(32))
    userInfo = removeBytes(ServerConnection('/Script/Auth/Auth.php?data='..AES('{"LOCAL":"' .. gg.getLocale() .. '", "TOKEN":"' .. token .. '", "ID":"' .. ID .. '"}', "enc")), 10, 13)
    userInfo = table['json'](AES(userInfo, "dec"))
    if (userInfo['TOKEN'] ~= token) then
        ConnectionError()
    end
    load(ServerConnection('/Script/Localization.php?data=' .. userInfo['LOCAL']))()
    if (userInfo['REGISTER'] == 'YES') then
        Register(true)
    else
        gg.toast(string.format(database.WELCOME_TOAST, userInfo["NICK"]))
    end
end

function onlineUpdate()
	getOnline = ServerConnection('/Script/Online/Online.php?data=' .. AES('{"TOKEN":"' .. ID .. '"}', 'enc'), true);
	countOnline = tonumber(getOnline) or 'Online Error'
end

function loadVal()
	CrosshairColor = 'Lime'
	skins = load(ServerConnection('/Script/Builder/SkinTable.txt'))()
	local crossHairFromSave = loadfile(gg.EXT_STORAGE .. '/.Andromeda/Crosshair.conf')
	if (crossHairFromSave) then
		crossHairFromSave()
		isCrossHairSave = true
	else
		crosshairWidth = 6
    	isCrossHairSave = false
		offsetCrosshairX = getPhoneInfo()['power']['wide'] / 2
    	offsetCrosshairY = getPhoneInfo()['power']['high'] / 2
	end

	GAME_PACKAGE = "com.axlebolt.standoff2"
	SUPPORT_VERSION = "0.25.1 (3110)"
	gameData = gg.getTargetInfo() or scriptClose(database.GAME_DATA_ERROR_HEADER,
		database.GAME_DATA_ERROR .. database.LINK_TG_ALERT)
end

function getLibaryBase(libaryTable)
	if (#libaryTable.Lib > 1) then
		return (armDefine == 'arm32' and libaryTable.Lib[1] or libaryTable.Lib[2])
	end
	return libaryTable.Lib[1]
end

function memPatch(value, mode)
	local toPatch = {}
	local valuesFrom = value[armDefine]
	local hex = (mode ~= 'Hexes' and mode ~= 'offHexes') and mode
	local libBase = getLibaryBase(value)
    
	for k, v in ipairs(valuesFrom.Offsets) do
		toPatch[#toPatch + 1] = {
			address = libBase + v,
			value = (hex or valuesFrom[mode][k]) .. 'h',
			flags = 4
		}
	end
	gg.setValues(toPatch)

	return toPatch
end


local AntiBanUpdate = function(mode)
	if (mode) then
		for k, v in ipairs(targetChoice) do
			if (v['State'] == 1) then
				memPatch(v.Patch, 'offHexes')
			end
		end
		for k, v in ipairs(ExternalFunction) do
			memPatch(v.Patch, 'offHexes')
		end
	else
		gg.sleep(25)
		local get = gg.getValues({{['address'] = AntiBanAddress, ['flags'] = 4}})
		if (get[1].value == 1 and (SaveStatus == 0 or SaveStatus == 3)) then
		    if (SaveStatus == 0) then
		      	gg.sleep(10000)
		    end
		    for k, v in ipairs(targetChoice) do
		      	if (v['State'] == 1) then
		        	memPatch(v.Patch, 'Hexes')
		      	end
		    end
		    for k, v in ipairs(ExternalFunction) do
		      	memPatch(v.Patch, 'Hexes')
		    end
		    SaveStatus = 1
	  	elseif (get[1].value == 0 and (SaveStatus == 1 or SaveStatus == 3)) then
		    for k, v in ipairs(targetChoice) do
		      	if (v['State'] == 1) then
		        	memPatch(v.Patch, 'offHexes')
		      	end
		    end
		    for k, v in ipairs(ExternalFunction) do
		      	memPatch(v.Patch, 'offHexes')
		    end
	    	SaveStatus = 0
	    end
	end
end

function draw()
	removeAll()
    gg.sleep(100)
	setColor(CrosshairColor)
	drawLine(offsetCrosshairX - crosshairWidth / 2, offsetCrosshairY,
		offsetCrosshairX + crosshairWidth / 2, offsetCrosshairY)
		drawLine(offsetCrosshairX, offsetCrosshairY - crosshairWidth / 2,
		offsetCrosshairX, offsetCrosshairY + crosshairWidth / 2)
end

function CrosshairManager()
	crosshairMenuChoice = crosshairMenuChoice or 5
	local menu = gg.choice({
		'🎯 Crosshair Hack',
		'🎨 Crosshair Color',
		'📏 Crosshair Size',
	}, crosshairMenuChoice, database.CROSSHAIR_MAIN .. database.LINK_TG)
	if (menu == 1) and (crosshairMenuChoice == 1) then
		removeAll()
		crosshairMenuChoice = 5
	elseif (menu == 1) then
		crosshairMenuChoice = 1
		draw()
	elseif (menu == 2) then
		crosshairMenuColorChoice = crosshairMenuColorChoice or 1

		local menuColor = gg.choice({
			'🥝 Lime Color',
			'🍎 Red Color',
			'🫐 Aqua Color'
		}, crosshairMenuColorChoice, database.CROSSHAIR_COLOR_PICKER .. database.LINK_TG)

		if (menuColor == 1) then
			CrosshairColor = 'Lime'
		elseif (menuColor == 2) then
			CrosshairColor = 'Red'
		elseif (menuColor == 3) then
			CrosshairColor = 'Aqua'
		end

		if (menuColor) and (crosshairMenuChoice == 1) then
			draw()
		end

		crosshairMenuColorChoice = menuColor or crosshairMenuColorChoice

	elseif (menu == 3) then
		local prompt = gg.prompt({database.CROSSHAIR_SIZE_WIDTH, database.CROSSHAIR_OFFSET_X, database.CROSSHAIR_OFFSET_Y, database.CROSSHAIR_SAVE},
			{crosshairWidth, offsetCrosshairX, offsetCrosshairY, isCrossHairSave}, {'text', 'text', 'text', 'checkbox'})
		if (prompt ~= nil) then
			crosshairWidth = prompt[1]
			offsetCrosshairX = prompt[2]
			offsetCrosshairY = prompt[3]
			if (crosshairMenuChoice == 1) then
				draw()
			end
			if (prompt[4]) then
				io.open(gg.EXT_STORAGE .. '/.Andromeda/Crosshair.conf', 'w+'):write('crosshairWidth = ' .. crosshairWidth .. '\noffsetCrosshairX = ' .. offsetCrosshairX .. '\noffsetCrosshairY = ' .. offsetCrosshairY)
			else
				os.remove(gg.EXT_STORAGE .. '/.Andromeda/Crosshair.conf')
			end
		end
	end
end

function ChamsManager()
    local function StartChams(mode, dword)
        if (saveValue_Chams ~= nil) then
            gg.setValues(saveValue_Chams[1])
        end
        if (mode) then
            saveValue_Chams = {}
            gg.clearResults()
            gg.setRanges(gg.REGION_ANONYMOUS)
            gg.setVisible(false)
            gg.searchNumber(dword, gg.TYPE_DWORD)
            gg.refineNumber(dword, gg.TYPE_DWORD)
            local t = gg.getResults(gg.getResultCount())
			table.insert(saveValue_Chams, t)
			gg.editAll('1073741904', gg.TYPE_DWORD)
			gg.clearResults()
        end
    end

    chamsMenuChoice = chamsMenuChoice or 4
    local menu = gg.choice({
        '🥝 Lime Chams',
        '🍎 Red Chams',
        '🫐 Aqua Chams',
        '❌ Off Chams'
    }, chamsMenuChoice, database.CHAMS_MAIN .. database.LINK_TG)
    chamsMenuChoice = menu or chamsMenuChoice

    if (menu == 1) then
        StartChams(true, '1073741893')
    elseif (menu == 2) then 
        StartChams(true, '1073741892')
    elseif (menu == 3) then
        StartChams(true,'1073741894')
    elseif (menu == 4) then
        StartChams(false)
    end

end

function FastKnife(data, mode)
    if (mode) then
        saveValue_FastKnife = {}
        gg.clearResults()
        gg.setRanges(gg.REGION_ANONYMOUS)
        gg.setVisible(false)
        gg.searchNumber('0.80000001192', gg.TYPE_FLOAT)
        gg.refineNumber('0.80000001192', gg.TYPE_FLOAT)
        local t = gg.getResults(gg.getResultCount())
        for i = 1, #t do
            local value = gg.getValues({{address = t[i].address + 0x4, flags = 4}})
            if (value[1].value == 1050253722) then
                table.insert(saveValue_FastKnife, t[i])
                gg.setValues({{address = t[i].address, flags = 4, value = 0}})
            end
        end
		gg.clearResults()
    else
        gg.setValues(saveValue_FastKnife)
    end
end

function float2hex(float)
    local packed = string.pack('f', float)
    local unpacked = {string.byte(packed, 1, 4)}

    local hex_string = ""
    for i = #unpacked, 1, -1 do
        hex_string = hex_string .. string.format('%02x', unpacked[i])
    end

    return hex_string
end

function SetSpawn(data)
	spawnMenuChoice = spawnMenuChoice or 3
	local menu = gg.choice({
		'👮‍♂️ Set Spawn Ct',
		'💣 Set Spawn T',
		'❌ Off Set Spawn'
	}, spawnMenuChoice, database.SET_SPAWN_MAIN .. database.LINK_TG)
	spawnMenuChoice = menu or spawnMenuChoice

	local hexesValue
	if (menu == 1) then
	    hexesValue = {'52800053'}
	elseif (menu == 2) then
	    hexesValue = {'52800033'}
	elseif (menu == 3) then
	    hexesValue = {data['Patch']['offHexes'][1]}
	end

	table.insert(ExternalFunction, {
	['Name'] = "Spawn", 
	['Patch'] = {
	    ['arm64'] = {
	        ['Offsets'] = {data['arm64']['Offsets'][1]},
	        ['offHexes'] = {data['arm64']['offHexes'][1]},
	        ['Hexes'] = hexesValue,
	    },
	    ['Lib'] = data['Lib'],
	}})
end

function aimMenu(data)
	aimMenuChoice = aimMenuChoice or 5
	local menu = gg.choice({
		'🔥 Extra Hard Aim',
		'✨ Hard Aim',
		'⚡️ Medium Aim',
		'🎯 Legit Aim',
		'❌ Off Aim'
	}, aimMenuChoice, database.AIM_MAIN .. database.LINK_TG)
	aimMenuChoice = menu or aimMenuChoice

	local hexesValue
	if (menu == 1) then
	    hexesValue = {'1E249000'}
	elseif (menu == 2) then
	    hexesValue = {'1E211000'}
	elseif (menu == 3) then
	    hexesValue = {'1E2C1000'}
	elseif (menu == 4) then
	    hexesValue = {'1E281000'}
	elseif (menu == 5) then
	    hexesValue = {data['Patch']['offHexes'][1]}
	end

	table.insert(ExternalFunction, {
	['Name'] = "Aim", 
	['Patch'] = {
	    ['arm64'] = {
	        ['Offsets'] = {data['arm64']['Offsets'][1]},
	        ['offHexes'] = {data['arm64']['offHexes'][1]},
	        ['Hexes'] = hexesValue,
	    },
	    ['Lib'] = data['Lib'],
	}})
	
end

function blankMenu()
	return {
		{
			['Name'] = 'Aim | Settings',
			['Menu'] = aimMenu,
			['Patch'] = {
				['arm64'] = {
					['Offsets'] = {0x2D3DEC}
				},
				['Lib'] = {unity}
			}
		},
		{
			['Name'] = 'No Recoil' .. (armDefine == 'arm32' and ' | Settings' or ''),
			['Menu'] = noRecoilMenu,
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x80744}
				},
				['arm64'] = {
					['Offsets'] = {0x253D944, 0x2542E80, '+4', '+4'},
					['Hexes'] = {"D65F03C0", "1E2703E1", "1E2703E2", "D65F03C0"} --?
				},
				['Lib'] = {unity, il2cpp}
			}
		},
		{
			['Name'] = 'Crosshair | Settings',
			['Menu'] = CrosshairManager
		},
		{
			['Name'] = 'Hand Distance | Settings',
			['Menu'] = handDistanceMenu,
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x41E204},
				},
				['Lib'] = {unity}
			}
		},
		{
			['Name'] = 'Set Spawn',
			['Menu'] = SetSpawn,
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x286E720 + 0x8},
				},
				['arm64'] = {
					['Offsets'] = {0x1897EE4 + 0x18},
				},
				['Lib'] = {il2cpp}
			},
		},
		{
			['Name'] = 'Chams | Settings',
			['Menu'] = ChamsManager
		},
		{
			['Name'] = 'Radar Hack',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x30FA5A4 + 0x180},
					['Hexes'] = {'E3500001'}
				},
				['arm64'] = {
					['Offsets'] = {0x2F0A848 + 0x1C4},
					['Hexes'] = {'52800048'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'rh'
		},
		{
			['Name'] = 'Marker Hack',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x1174970 + 0x94, 0x1175708, 0x117575C},
					['Hexes'] = {'E1500000', 'e12fff1e', 'e12fff1e'}
				},
				['arm64'] = {
					['Offsets'] = {0x168FC34 + 0x94, 0x16902EC, 0x1690330},
					['Hexes'] = {'6b08011f', 'd65f03c0', 'd65f03c0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'mh'
		},
		{
			['Name'] = 'Wall Shot',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x1DF88A8},
					['Hexes'] = {'E3A00000'}
				},
				['arm64'] = {
					['Offsets'] = {0x25342F0, '+8'},
					['Hexes'] = {'D2800000', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'ws'
		},
		{
			['Name'] = 'Anti Grenade',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x1F9C0B8},
					['Hexes'] = {'e12fff1e'}
				},
				['arm64'] = {
					['Offsets'] = {0x2714054},
					['Hexes'] = {'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'ag'
		},
		{
			['Name'] = 'Anti Flash',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x1F92CD0},
					['Hexes'] = {'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x270D314},
					['Hexes'] = {'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'af'
		},
		{
			['Name'] = 'Anti Smoke',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x21D14B8, '+4', '+4', '+4'},
					['Hexes'] = {'0', '0', '0', '0'}
				},
				['arm64'] = {
					['Offsets'] = {0x271A0D4, 0x2718618},
					['Hexes'] = {'D65F03C0', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'as'
		},
		{
			['Name'] = 'Anti Molotov',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x1F9F7E4},
					['Hexes'] = {'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x2716B20},
					['Hexes'] = {'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'am'
		},
		{
			['Name'] = 'Respawn Hack',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x32826FC, '+4'},
					['Hexes'] = {'E3A00001', 'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x2E33D00, '+4'},
					['Hexes'] = {'D2800020', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			}
			,
			['tag'] = 'reh'
		},
		{
			['Name'] = 'Infinity Ammo',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x29F9AC8, '+4'},
					['Hexes'] = {'E302070F', 'e12fff1e'}
				},
				['arm64'] = {
					['Offsets'] = {0x15460BC, '+4'},
					['Hexes'] = {'D2845700', 'D61F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'ia'
		},
		{
			['Name'] = 'Fast Grenades',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x1F8F68C, '+4'},
					['Hexes'] = {'E3A00001','E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x270AC04, '+4'},
					['Hexes'] = {'D2800020', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'fg'
		},
		{
			['Name'] = 'Money Hack',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x2624450, '+4'},
					['Hexes'] = {'E3A00000', 'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x285FBF8, '+4'},
					['Hexes'] = {'D2800000', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'moh'
		},
		{
			['Name'] = 'Buy Hack',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x328DDD0, '+4', 0x328DE5C, '+4', 0x2623324 + 0x220},
					['Hexes'] = {'E3A00001', 'E12FFF1E', 'E3A00001', 'E12FFF1E', 'EE088A08'}
				},
				['arm64'] = {
					['Offsets'] = {0x2E3C4B4, '+4', 0x2E3C4F4, '+4', 0x285EEF0 + 0x1C4},
					['Hexes'] = {'D2800020', 'D65F03C0', 'D2800020', 'D65F03C0', '1F010421'} 
				},
				['Lib'] = {il2cpp}
			}
			,
			['tag'] = 'bh'
		},
		{
			['Name'] = 'Only HeadShot',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x175C674, '+4'},
					['Hexes'] = {'E3A00001', 'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x1D9AA7C, '+4'},
					['Hexes'] = {'D2800020', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'oh'
		},
		{
			['Name'] = 'Damage Hack',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x1DFB744, '+4'},
					['Hexes'] = {'E3A000C8', 'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x2536940, '+4'},
					['Hexes'] = {'D2801900', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'dh'
		},
		{
			['Name'] = 'Disable Kill Animation',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x1A953A8},
					['Hexes'] = {'E12fff1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x1EAB50C},
					['Hexes'] = {'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'dka'
		},
		{
			['Name'] = 'Air Jump',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x2BD6918, '+4'},
					['Hexes'] = {'E3A00001', 'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x2BC61E8, '+4'},
					['Hexes'] = {'D2800020', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'aj'
		},
		{
			['Name'] = 'Friendly Fire',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x175AC7C, '+4'},
					['Hexes'] = {'E3A00001', 'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x1D995F0, '+4'},
					['Hexes'] = {'D2800020', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'ff'
		},
		{
			['Name'] = 'Fire Rate',
			['Patch'] = {
			  ['arm32'] = {
				['Offsets'] = {0x1E00478, '+4', 0x1DFFD1C},
				['Hexes'] = {'E3A00001', 'E12FFF1E', 'E12FFF1E'}
			  },
			  ['arm64'] = {
				['Offsets'] = {0x253A980, '+4', 0x253A43C},
				['Hexes'] = {'D2800020', 'D65F03C0', 'D65F03C0'}
			  },
			  ['Lib'] = {il2cpp}
			},
			['tag'] = 'fr'
		  },
		{
			['Name'] = 'Drop Hack',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x190771C},
					['Hexes'] = {'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x1C59D2C},
					['Hexes'] = {'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'dh'
		},
		{
			['Name'] = 'Don\'t Return Spawn',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x26205DC},
					['Hexes'] = {'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x285CBE0},
					['Hexes'] = {'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'drh'
		},
		{
			['Name'] = 'Don\'t Block Move',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x29E7D60},
					['Hexes'] = {'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x2CEC8F4},
					['Hexes'] = {'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'dbm'
		},
		{
			['Name'] = 'Bomb Immunity',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x240BC98},
					['Hexes'] = {'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x2912EB0},
					['Hexes'] = {'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'bi'
		},
		{
			['Name'] = 'All Stattrack Weapons',
			['Patch'] = {
				['arm32'] = {
					['Offsets'] = {0x2195C58, '+4'},
					['Hexes'] = {'E3A00001', 'E12FFF1E'}
				},
				['arm64'] = {
					['Offsets'] = {0x2020414, '+4'},--+
					['Hexes'] = {'D2800020', 'D65F03C0'}
				},
				['Lib'] = {il2cpp}
			},
			['tag'] = 'asw'
		},
		{
			['Name'] = 'Fast Knife',
			['Menu'] = FastKnife,
			true
		}
	}
end

function getBitness()
	return (gameData.x64 and 'arm64') or 'arm32'
end

function getPackageVersion()
	loadVal()
	currentVersion = gameData.versionName .. ' (' .. gameData.versionCode .. ')'
    if (gameData.packageName == GAME_PACKAGE) then
        return currentVersion == SUPPORT_VERSION and '0' or '1'
    else
        return '2'
    end
end

function status(value)
    if (value == '2') then
        scriptClose(database.PACKAGE_ERROR_HEADER, 
        	string.format(database.PACKAGE_ERROR, GAME_PACKAGE, gameData.packageName) .. database.LINK_TG_ALERT, true)
    elseif (value == '1') then
        scriptClose(database.GAME_VERSION_ERROR_HEADER, 
        	string.format(database.GAME_VERSION_ERROR, SUPPORT_VERSION, currentVersion) .. database.LINK_TG_ALERT, true)
    end
end

function autoGetTypeLib(Libary)
	local baseLibary = gg.getRangesList(Libary)
	for k, v in ipairs(baseLibary) do
		if (v['state'] == 'Xa') then
			return v['start']
		end
	end
	return scriptClose(database.LIB_ERROR_HEADER, database.LIB_ERROR .. database.LINK_TG_ALERT)
end

function formatValue(value)
    if (value < 0) then
        return string.format('%x', value + 0xFFFFFFFF + 1)
    else
        return string.format('%x', value)
    end
end

function autoGetHexes()
	for k, v in ipairs(targetChoice) do
		if (v.Patch and v.Patch[armDefine]) then
			local libBase = getLibaryBase(v.Patch)
			local root = v.Patch[armDefine]

			root.offHexes = {}
			for i, j in ipairs(root.Offsets) do
				local value = gg.getValues({
					{
						address = libBase + j,
						flags = 4
					}
				})
				table.insert(root.offHexes, formatValue(value[1].value))
			end
		end
	end
end

function getModifyAddr(valuesFrom)

	local function defineAddr(addr)
		for i = 1, #valuesFrom do
			if (type(valuesFrom[i]) == 'string') then
				return valuesFrom[i - 1] + addr
			end
		end
	end

	for k, v in ipairs(valuesFrom) do
		if (type(v) == 'string') then
			valuesFrom[k] = defineAddr(v)
		end
	end
end

function updateMenu(isFirst)
	local stateChoice, menuChoice;

	if (isFirst) then
		targetChoice = {}
	    armDefine = getBitness()
		if (armDefine == 'arm32') then
			gg.colorAlert(database.BITNESS_FALSE_HEADER, database.BITNESS_FALSE)
			os.exit()
		end

		if (not ignore) then
			gg.setConfig(2131427463, 2)
		    il2cpp = autoGetTypeLib('libil2cpp.so')
		    unity = autoGetTypeLib('libunity.so')
		end

		choice = blankMenu()

		for k, v in ipairs(choice) do
			local patch = v.Patch
			if (patch and patch[armDefine]) or (v.Menu and (not patch)) then
				v.State = 0;
				if (patch) then
					getModifyAddr(patch[armDefine].Offsets)
				end
				table.insert(targetChoice, v)
			end
		end

		if (not ignore) then
			autoGetHexes()
		end
	else
		stateChoice, menuChoice = {}, {}
		for k, v in ipairs(targetChoice) do
			table.insert(stateChoice, v.State > 0)
			table.insert(menuChoice, v.Name)
		end
		table.insert(menuChoice, '↩️ Back')
		return addVisual(menuChoice, 1, '🔸'), stateChoice, string.format(database.FUNCTION_HEADER, countOnline) .. database.LINK_TG;
	end
end

function ifDoubleSided(array, active)
	if (array.Patch and array.Patch[armDefine] and array.Patch[armDefine].Hexes) then
		array.State = active and 1 or 0
	else
		array.Menu(array.Patch, active)
	end
end

function getState(array1, array2, number)
	return array1 and array2.State == number
end

function showMenu()
	menuChoice = gg.multiChoice(updateMenu())

	if (menuChoice ~= nil) then
		if (ignore) and (not menuChoice[#targetChoice + 1]) then
			return gg.colorAlert(database.WARNING, database.IGNORE_WARNING .. database.LINK_TG_ALERT)
		end

		for k, v in ipairs(targetChoice) do

			local isMenu = type(v.Menu) == 'function'

			if (isMenu) and (getState(menuChoice[k], v, 0)) then
				v.State = v[1] and 1 or 0;
				ifDoubleSided(v, true)
			elseif (isMenu) and (getState(not menuChoice[k], v, 1)) then
				v.State = 0;
				ifDoubleSided(v, false)
			elseif (getState(menuChoice[k], v, 0)) then
				v.State = 1
				SaveStatus = 3
			elseif (getState(not menuChoice[k], v, 1)) then
				v.State = 0
				SaveStatus = 3
			end

			if (k == #targetChoice and (not menuChoice[#targetChoice + 1])) then
				gg.toast('OK')
			end

			if (k == #targetChoice) and (menuChoice[#targetChoice + 1]) then
				stateFuncMenu = false
				mainMenu();
			end
		end
	end
end

function addVisual(array, max, smile, min)
	local newArray = {}
	for i = 1, #array do
		newArray[i] = ((#array - max < i or i < (min or 1)) and '' or smile) .. ' ' .. array[i]
	end
	return newArray
end

function skinsBuilder()

	local configMenu;
	local Config = loadfile(mainPathBuilder .. '/.skinsBuilder.conf')
	Config = Config and Config() or {}

	local skinsChoice = {{}}
	for u, j in ipairs(skins) do
		for k, v in pairs(j) do
			table.insert(skinsChoice[1], k)
			for i, j in pairs(v) do
				skinsChoice[k] = skinsChoice[k] or {}
				table.insert(skinsChoice[k], i)
			end
			table.sort(skinsChoice[k])
			table.insert(skinsChoice[k], '↩️ Back')
		end
	end

	table.insert(skinsChoice[1], '🔎 Search Skin')
	table.insert(skinsChoice[1], '↩️ Back')

	function updateConfig()
		configMenu = {}

		for k, v in ipairs(Config) do
			table.insert(configMenu, v[1])
		end

		table.insert(configMenu, '➕ New Config')
		table.insert(configMenu, '↩️ Back')
		gg.saveVariable(Config, mainPathBuilder .. '/.skinsBuilder.conf')
	end

	function addSkin(index)
		local skinValues = {}
		local categoryHistory = {}

		local function stattrackManage(skinName, skinValue)
			local choiceVariant = gg.choice({
				'🔸' .. skinName,
				'🔹' .. skinName .. ' [Stattrack]',
				'↩️ Back'
			}, nil, database.CONFIG_SELECT_RARE)
			if (not choiceVariant) or (choiceVariant == 3) then
				return
			elseif (choiceVariant == 2) then
				return skinName .. ' [Stattrack]', skinValue + 1000000
			end
			return skinName, skinValue
		end

		local function checkValid(category)
			table.insert(categoryHistory, category)
			local validCategories = {'Charms', 'Stickers', 'Medals', 'Freames'}
			if #categoryHistory == 2 then
				for _, validCategory in ipairs(validCategories) do
					if ((categoryHistory[1] ~= validCategory) and (categoryHistory[2] == validCategory)) or ((categoryHistory[1] == validCategory) and (categoryHistory[2] ~= validCategory)) then
						gg.toast('Error, skins from different categories')
						table.remove(categoryHistory, #categoryHistory)
						return false
					end
				end
			end
			return true
		end

		local function manageAdd(skinName, skinValue, isStattrak, category)

			if (isStattrak) then
				skinName, skinValue = stattrackManage(skinName, skinValue)
				if (not skinValue) then
					return false
				end
			end

			if (not checkValid(category)) then
				return false
			end

			table.insert(skinValues, {skinValue, skinName, (category == 'Charms' or category == 'Stickers')})
			return true
		end

		local function searchSkin()
			local found, skinFound = {}, {}
			local searchSkin = gg.prompt({database.CONFIG_SEARCH}, {'AKR Treasure Hunter'}, {'text'})
			if (not searchSkin) then
				return
			end
			for _, category in ipairs(skins) do
				for _, subCategory in pairs(category) do
					for skinName, skinInfo in pairs(subCategory) do
						if string.find(string.lower(skinName), string.lower(searchSkin[1]), 1, true) then
							table.insert(found, skinInfo)
							table.insert(skinFound, skinName)
						end
					end
				end
			end
			table.insert(skinFound, '↩️ Back')
			return found, skinFound
		end

		local function selectSkin(choiceCategory)
			local skinCategory = skinsChoice[1][choiceCategory]
			local choiceSkin = gg.choice(addVisual(skinsChoice[skinCategory], 1, '🔸'), nil, database.CONFIG_BUILDER_CHOOSE_SKIN .. database.LINK_TG)
			if (not choiceSkin) or (choiceSkin == #skinsChoice[skinCategory]) then
				return false
			end
			local skinName = skinsChoice[skinCategory][choiceSkin]
			local skinInfo = skins[choiceCategory][skinCategory][skinName]
			return manageAdd(skinName, skinInfo[1], skinInfo[2], skinCategory)
		end

		local function selectSkinFromFound(skinFound, found)
			::showfoundedSkins::
			local foundedSkins = gg.choice(addVisual(skinFound, 1, '🔸'), nil, ((#skinFound - 1 == 0 and database.CONFIG_ITEM_NOT_FOUND) or (string.format(database.CONFIG_ITEM_FOUND, #skinFound - 1)) .. database.LINK_TG))
			if (not foundedSkins) or (foundedSkins == #skinFound) then
				return false
			elseif (not manageAdd(skinFound[foundedSkins], found[foundedSkins][1], found[foundedSkins][2])) then
				goto showfoundedSkins
			end
			return true
		end

		function addController()
			local choiceCategory = gg.choice(addVisual(skinsChoice[1], 2, '🔹'), nil, database.CONFIG_BUILDER_CHOOSE .. database.LINK_TG)
			if (not choiceCategory) or (choiceCategory == #skinsChoice[1]) then
				return false
			elseif choiceCategory == #skinsChoice[1] - 1 then
				local found, skinFound = searchSkin()
				if (not skinFound) then
					addController()
				end
				if (not selectSkinFromFound(skinFound, found)) then
					addController()
				end
			else
				if (not selectSkin(choiceCategory)) then
					addController()
				end
			end
			return true;
		end

		for _ = 1, 2 do
			if (not addController()) then
				break
			end
		end

		if (skinValues[1] and skinValues[2]) then
			gg.toast('Skins added')
			table.insert(Config[index], skinValues)
			updateConfig()
		end
		manageSkins(index)
	end

	function deleteSkin(index, position, stroke)
		if (gg.colorAlert(database.CONFIG_WANT, string.format(database.CONFIG_WANT_DELETE_SKIN, stroke), 'Yes', 'No') == 1) then
			table.remove(Config[index], position)
			gg.toast('Skins is removed')
			updateConfig()
			manageSkins(index)
		end
	end

	function manageSkins(index)
		stateBuilder = 'Adding'
		local skinsInConfig = {}

		for i = 2, #Config[index] do
			table.insert(skinsInConfig, Config[index][i][1][2] .. ' --> ' .. Config[index][i][2][2])
		end

		table.insert(skinsInConfig, '➕ Add Skin')
		table.insert(skinsInConfig, '↩️ Back')

		local listSkins = gg.choice(addVisual(skinsInConfig, 2, '🗑'), nil, database.CONFIG_BUILDER_CHANGE_LIST .. database.LINK_TG)
		if (listSkins == #skinsInConfig) then
			return actionConfig(index)
		elseif (listSkins == #skinsInConfig - 1) then
			addSkin(index)
		elseif (listSkins) then
			deleteSkin(index, listSkins + 1, skinsInConfig[listSkins])
		end
	end

	function loadConfig(index)
		if #Config[index] == 1 then
			gg.toast('Config is Empty')
			return
		end

		gg.setRanges(gg.REGION_ANONYMOUS)
		gg.clearResults()

		backupSkins = backupSkins or {}

		for i = 2, #Config[index] do
			local searchValue = Config[index][i][1][1]
			local replaceValue = Config[index][i][2][1]
			local checkValue = Config[index][i][1][3] and 256 or 1
			local offset = Config[index][i][1][3] and 0x10 or 4

			gg.searchNumber(searchValue, 4)
			local result = gg.getResults(gg.getResultsCount())
			gg.clearResults()

			for _, v in ipairs(result) do
				v.address = v.address + offset
			end

			local getValues = gg.getValues(result)

			for _, v in ipairs(getValues) do
				if (v.value == checkValue) then
					backupSkins[#backupSkins + 1] = {
						address = v.address - offset,
						value = searchValue,
						flags = 4
					}

					v.address = v.address - offset
					v.value = replaceValue
					gg.setValues({v})
				end
			end
		end

		gg.toast('Config is Loaded')
	end

	function returnSkins()
		if (backupSkins) then
			gg.setValues(backupSkins)
			backupSkins = {}
			gg.toast('Skins returned')
		else
			gg.toast('Error backup skins')
		end
	end

	function setNameConfig(index)
		local configName = gg.prompt({database.CONFIG_ENTER_NAME .. database.LINK_TG}, {Config[index] and Config[index][1] or 'Config #' .. #configMenu - 1}, {'text'})
		if (configName ~= nil) then
			if (index) then
				Config[index][1] = configName[1]
				gg.toast('Config is Re-named')
			else
				table.insert(Config, {configName[1]})
				gg.toast('Config is Created')
			end
			updateConfig()
		end
		mainBuilderMenu()
	end

	function skinsController(index)
		local configAction = gg.choice({
			'📥 Load Skins',
			'📤 Return Skins',
			'↩️ Back'
		}, nil, database.CONFIG_BUILDER_TOGGLE .. database.LINK_TG)
		if (ignore) and (configAction ~= 3) then
			return gg.colorAlert(database.WARNING, database.IGNORE_WARNING .. database.LINK_TG_ALERT)
		elseif (configAction == 1) then
			loadConfig(index)
		elseif (configAction == 2) then
			returnSkins()
		end
	end

	function deleteConfig(index)
		stateBuilder = 'Main'
		table.remove(Config, index)
		updateConfig()
		gg.toast('Config is removed')
		mainBuilderMenu()
	end

	function actionConfig(index)
		stateBuilder = 'Action'
		local actionChoice = gg.choice({
			'✏️ Add skins',
			'📤 Load/Return Skins 📥',
			'📝 Rename Config',
			'🗑 Delete Config',
			'↩️ Back'
		}, nil, database.CONFIG_BUILDER_ACTION .. configMenu[index] .. database.LINK_TG)
		if (actionChoice == 1) then
			manageSkins(index)
		elseif (actionChoice == 2) then
			skinsController(index)
		elseif (actionChoice == 3) then
			setNameConfig(index)
		elseif (actionChoice == 4) then
			deleteConfig(index)
		elseif (actionChoice == 5) or (actionChoice == 4) then
			mainBuilderMenu()
		end
	end

	function mainBuilderMenu()
		stateBuilder = 'Main'
		selectedConfig = gg.choice(addVisual(configMenu, 2, '📝'), nil, database.CONFIG_BUILDER_SKIN_LIST .. database.LINK_TG)
		if (selectedConfig) then
			if (selectedConfig == #configMenu) then
				stateBuilder = 'Close'
			elseif (selectedConfig == #configMenu - 1) then
				setNameConfig()
			else
				actionConfig(selectedConfig)
			end
		end
	end

	local function initializate()
		updateConfig()
		mainBuilderMenu()
	end

	initializate()

	while (true) do
		OnlineManager(40)
		SpentTime(40)
		if (stateBuilder == 'Close') then
			return chooseBuilder()
		elseif (gg.isVisible()) then
			gg.setVisible(false)
			OnlineManager(30)
			SpentTime(30)
			if (stateBuilder == 'Main') then
				mainBuilderMenu()
			elseif (stateBuilder == 'Action') then
				actionConfig(selectedConfig)
			elseif (stateBuilder == 'Adding') then
				manageSkins(selectedConfig)
			end
		end
	end
end

function funcBuilder()
	local configMenu;
	local Config = loadfile(mainPathBuilder .. '/.funcBuilder.conf')
	Config = Config and Config() or {}

	local function updateConfig()
		configMenu = {}

		for k, v in ipairs(Config) do
			table.insert(configMenu, v[1])
		end

		table.insert(configMenu, '➕ New Config')
		table.insert(configMenu, '↩️ Back')
		gg.saveVariable(Config, mainPathBuilder .. '/.funcBuilder.conf')
	end


	local function setNameConfig(index)
		local configName = gg.prompt({database.CONFIG_ENTER_NAME .. database.LINK_TG}, {Config[index] and Config[index][1] or 'Config #' .. #configMenu - 1}, {'text'})
		if (configName ~= nil) then
			if (index) then
				Config[index][1] = configName[1]
			else
				table.insert(Config, {configName[1]})
			end
			updateConfig()
		end
		mainFuncBuilderMenu()
	end

	function addFunc(index)
		local choiceFunc = {{}, {}, {}}
		for k, v in ipairs(targetChoice) do
			if (v.tag) then
				table.insert(choiceFunc[1], v.Name)
				table.insert(choiceFunc[2], v.tag)
				table.insert(choiceFunc[3], false)
			end
		end
		table.insert(choiceFunc[1], '↩️ Back')

		for k, v in pairs(Config[index]) do
			for i, j in ipairs(choiceFunc[2]) do
				if (k == j) then
					choiceFunc[3][Config[index][k][1]] = Config[index][k][2]
				end
			end
		end

		local funcChosen = gg.multiChoice(addVisual(choiceFunc[1], 1, '🔸'), choiceFunc[3], database.CONFIG_ENTER_FUNCTION .. database.LINK_TG)
		if (funcChosen ~= nil) then
			local isUpdated;
			for i = 1, #choiceFunc[2] do
				if (funcChosen[i]) and not (Config[index][choiceFunc[2][i]] and Config[index][choiceFunc[2][i]][2]) then
					Config[index][choiceFunc[2][i]] = {i, true}
					isUpdated = true
				elseif (not funcChosen[i]) and (choiceFunc[3][i]) then
					Config[index][choiceFunc[2][i]] = {i, false}
					isUpdated = true
				end
			end
			if (isUpdated) then
				gg.toast('Config updated')
			end
			updateConfig()
		end
		actionConfig(index)
	end

	function manageFunc(index, state)
		for k, v in ipairs(targetChoice) do
			for i, j in pairs(Config[index]) do
				if (i == v.tag) then
					if (j[2]) then
						memPatch(v.Patch, state)
					end
				end
			end
		end
	end

	function loadFunc(index)

		local i = 0;
		for k, v in pairs(Config[index]) do
			i = i + 1
			if (not tonumber(k)) then
				break
			end
		end

		if (i == 1) then
			return gg.toast('Config is empty')
		end

		local actionChoisen = gg.choice({
			'✅ Enable Functions',
			'❌ Disable Functions',
			'↩️ Back'
		}, nil, database.CONFIG_BUILDER_TOGGLE .. database.LINK_TG)
		if (ignore) and (actionChoisen ~= 3) then
			return gg.colorAlert(database.WARNING, database.IGNORE_WARNING .. database.LINK_TG_ALERT)
		elseif (actionChoisen == 1) then
			manageFunc(index, 'Hexes')
		elseif (actionChoisen == 2) then
			manageFunc(index, 'offHexes')
		end
	end

	function actionConfig(index)
		local actionChoice = gg.choice({
			'✏️ Add Function',
			'📥 Load Function',
			'📝 Rename Config',
			'🗑 Delete Config',
			'↩️ Back'
		}, nil, database.CONFIG_BUILDER_FUNCTION_LIST .. configMenu[index] .. database.LINK_TG)
		if (actionChoice == 1) then
			addFunc(index)
		elseif (actionChoice == 2) then
			loadFunc(index)
		elseif (actionChoice == 3) then
			setNameConfig(index)
		elseif (actionChoice == 4) then
			table.remove(Config, index)
			updateConfig()
		end
		if (actionChoice == 5) or (actionChoice == 4) then
			stateFuncBuilder = 'Main'
			mainFuncBuilderMenu()
		end
	end

	function mainFuncBuilderMenu()
		selectedConfig = gg.choice(addVisual(configMenu, 2, '📝'), nil, database.CONFIG_BUILDER_FUNCTION_LIST .. database.LINK_TG)

		if (selectedConfig) then
			if (selectedConfig == #configMenu) then
				stateFuncBuilder = "Close"
			elseif (selectedConfig == #configMenu - 1) then
				setNameConfig()
			else
				stateFuncBuilder = "Action"
				actionConfig(selectedConfig)
			end
		end
	end


	local function initializate()
		stateFuncBuilder = "Main"
		updateConfig()
		mainFuncBuilderMenu()
	end

	initializate()

	while (true) do
		OnlineManager(40)
		SpentTime(40)
		if (stateFuncBuilder == 'Close') then
			return chooseBuilder()
		elseif (gg.isVisible()) then
			gg.setVisible(false)
			OnlineManager(30)
			SpentTime(30)
			if (stateFuncBuilder == 'Main') then
				mainFuncBuilderMenu()
			elseif (stateFuncBuilder == 'Action') then
				actionConfig(selectedConfig)
			end
		end
	end
end

function chooseBuilder()

	local builder_choice = gg.choice({
		'🛠 Skinchanger | Builder',
		'📋 Function | Builder',
		'↩️ Back'
	}, nil, database.CONFIG_BUILDER_MAIN .. database.LINK_TG)

	if (builder_choice == 1) then
		if (tonumber(userInfo['BALANCE']) >= 1) then
			return skinsBuilder()
		else
			gg.colorAlert(database.INVENTORY_FALSE_HEADER, database.INVENTORY_FALSE)
			return chooseBuilder()
		end
	elseif (builder_choice == 2) then
		return funcBuilder()
	end

	return mainMenu()
end

function profileManager()

	local function getStatusText(b, n)
		local statusCheck = {
			Inputs = tonumber(userInfo.NUMSTART),
			['Hours Online'] = tonumber(userInfo.ONLINETIME),
			Balance = tonumber(userInfo.BALANCE)
		}
		return statusCheck[b] and '✅' or '❌'
	end

	function setAvatar()

	    local response123 = response123 or AES(removeBytes(ServerConnection('/Script/Profile/AvatarList.php'), 10, 13), 'dec')
      	load(response123)()

		for i = 1, #emojiBase do
			if (emojiBase[i][userInfo.AVATAR]) then
				emojiBase[i][userInfo.AVATAR].INSTALLED = true
				break
			end
		end
		local choiceEmoji = {}
		local function getStatusText(b, n)
		    if (b == 'Inputs') then
		        return tonumber(userInfo.NUMSTART) >= n and '✅' or '❌'
		    elseif (b == 'Hours Online') then
		        return tonumber(userInfo.ONLINETIME) >= n and '✅' or '❌'
		    elseif (b == 'Balance') then
		        return tonumber(userInfo.BALANCE) >= n and '✅' or '❌'
		    end
		    return '❌'
		end
		for k, v in ipairs(emojiBase) do
		    for i, j in pairs(v) do
		        local str = ''
		        for b, n in pairs(j.REQUIREMENT) do
		            local status = getStatusText(b, n)
		            if (status == '❌') then
		            	emojiBase[k][i].isLock = true
		            end
		            str = str .. '-> ' .. b .. ' ' .. n .. '+ ' .. status .. '\n'
		        end
		        table.insert(choiceEmoji, string.format('[%s] [%s] %s\n%s', i, j.RARITY, j.INSTALLED and '[INSTALLED]' or '', str))
		    end
		end
		table.insert(choiceEmoji, '↩️ Back')
		local choice = gg.choice(choiceEmoji, nil, database.PROFILE_AVATAR_HEADER .. database.LINK_TG)
		if (choice == #choiceEmoji or choice == nil) then
			profileManager()
		else
			local avatar
			for key, value in pairs(emojiBase[choice]) do
			    avatar = key
			    break
			end
			if (not emojiBase[choice][avatar].isLock) then
				ServerConnection('/Script/Profile/Avatar.php?data=' .. AES('{"ID":"' .. userInfo['ID'] .. '", "AVATAR":"' .. avatar .. '"}', 'enc'))
				Update()
				gg.colorAlert(database.PROFILE_AVATAR_SUC_HEADER, database.PROFILE_AVATAR_SUC .. string.format(database.PROFILE_AVATAR_SUC_STATUS, userInfo['AVATAR'], userInfo['NICK']) .. database.LINK_TG_ALERT)
				setAvatar()
			else
				gg.colorAlert(database.PROFILE_AVATAR_ERROR_HEADER, database.PROFILE_AVATAR_ERROR .. database.LINK_TG_ALERT)
				setAvatar()
			end
		end
	end

	function enterPromo()
		local prompt = gg.prompt({database.PROFILE_ENTER_CODE .. database.LINK_TG}, {historyCode}, {'text'})
		if (prompt ~= nil) then
			if (#prompt[1] < 3 or #prompt[1] > 256) then
				historyCode = prompt[1]
				gg.colorAlert(database.PROFILE_ENTER_HEADER_CODE_ERROR, database.PROFILE_ENTER_CODE_ERROR .. database.LINK_TG_ALERT)
				enterPromo()
			else
				local response = removeBytes(ServerConnection('/Script/Profile/Promo.php?data=' .. AES('{"ID":"' .. userInfo['ID'] .. '", "PROMO":"' .. prompt[1] .. '"}', 'enc')), 10, 13)
				if (response == 'YES') then
					Update()
					gg.colorAlert(database.PROFILE_ENTER_HEADER_CODE_SUC, database.PROFILE_ENTER_CODE_SUC .. string.format(database.PROFILE_ENTER_CODE_STATUS, userInfo['BALANCE']) .. database.LINK_TG_ALERT)
					profileManager()
				elseif (response == 'NOT AVAILABLE') then
					historyCode = prompt[1]
					gg.colorAlert(database.PROFILE_ENTER_HEADER_CODE_ERROR, database.PROFILE_ENTER_CODE_WARNING .. database.LINK_TG_ALERT)
					enterPromo()
				elseif (response == 'NOT FOUND') then
					historyCode = prompt[1]
					gg.colorAlert(database.PROFILE_ENTER_HEADER_CODE_ERROR, database.PROFILE_ENTER_CODE_ERROR .. database.LINK_TG_ALERT)
					enterPromo()
				end
			end
		else
			profileManager()
		end
	end

	function andromedaRating()
		local toast = gg.colorAlert(database.RATING_INFO_HEADER, 
			string.format(database.RATING_INFO, userInfo['TOTALREG'], 
				userInfo.EXTRA.RATING['1'].AVATAR, userInfo.EXTRA.RATING['1'].NICK, userInfo.EXTRA.RATING['1'].BALANCE,
				userInfo.EXTRA.RATING['2'].AVATAR, userInfo.EXTRA.RATING['2'].NICK, userInfo.EXTRA.RATING['2'].BALANCE,
				userInfo.EXTRA.RATING['3'].AVATAR, userInfo.EXTRA.RATING['3'].NICK, userInfo.EXTRA.RATING['3'].BALANCE,
				userInfo.EXTRA.RATING['4'].AVATAR, userInfo.EXTRA.RATING['4'].NICK, userInfo.EXTRA.RATING['4'].BALANCE,
				userInfo.EXTRA.RATING['5'].AVATAR, userInfo.EXTRA.RATING['5'].NICK, userInfo.EXTRA.RATING['5'].BALANCE,
				userInfo.BALANCERATING, userInfo['NUMSTARTRATING'], userInfo['ONLINETIMERATING']), database.PROFILE_INFO_BACK, nil, database.RATING_INFO_UPDATE)
		if (toast == 3) then
			Update()
			andromedaRating()
		else
			profileManager()
		end
	end

    function referralInfo()
		local toast = gg.colorAlert(database.REFERRAL_INFO_HEADER, string.format(database.REFERRAL_INFO, userInfo['ID'], userInfo['REFBALANCE'], userInfo['REFCOUNT']), database.PROFILE_INFO_BACK, nil, database.REFERRAL_INFO_COPYID)
		if (toast == 3) then
			gg.copyText(userInfo['ID'], false)
		else
			profileManager()
		end
	end

	function profileInfo()
		local toast = gg.colorAlert(database.PROFILE_INFO_HEADER, string.format(database.PROFILE_INFO, userInfo['AVATAR'], userInfo['NICK'], userInfo['BALANCE'], userInfo['ID'], userInfo['LOCAL'], userInfo['NUMSTART'], userInfo['ONLINETIME'], userInfo['TIMEREG']), database.PROFILE_INFO_BACK, database.PROFILE_INFO_COPYID, database.PROFILE_INFO_COPYAPI)
		if (toast == 2) then
			gg.copyText(userInfo['ID'], false)
		elseif (toast == 3) then
			gg.copyText(userInfo['API'], false)
		else
			profileManager()
		end
	end

	function Update()
		userInfo = table['json'](
			AES(removeBytes(ServerConnection('/Script/Profile/Info.php?data=' .. 
				AES('{"ID":"' .. ID .. '"}', 'enc')
			), 10, 13), 'dec'))
	end
	Update()

	local profileAction = gg.choice({
		'🔑 Profile Info',
		'💵 Referral Info',
		'🖼️ Set Avatar',
		'🎖️ Andromeda Rating',
		'🎟️ Enter Promocode',
		'↩️ Back'
	}, nil, string.format(database.PROFILE_MAIN, userInfo['AVATAR'], userInfo['NICK'], userInfo['BALANCE']))

	if (profileAction == 1) then
		profileInfo()
    elseif (profileAction == 2) then
        referralInfo()
	elseif (profileAction == 3) then
		setAvatar()
	elseif (profileAction == 4) then
		andromedaRating()
    elseif (profileAction == 5) then
		enterPromo()
	elseif (profileAction == 6) then
		mainMenu()
	end
end

function localeSetting()
  	local locale_values, local_choice =  {
    	{'🇺🇲 English', 'en_US'},
    	{'🇷🇺 Russian', 'ru'},
    	{'↩️ Back'}
  	}, {}
	for k, v in ipairs(locale_values) do
	    if (userInfo['LOCAL'] == v[2]) then
	      	locale = k
	    end
	    table.insert(local_choice, v[1])
	end
  	local localeChoice = gg.choice(local_choice, locale or 1, database.SETTINGS_HEADER..database.LINK_TG)
  	if (localeChoice) and (localeChoice ~= #local_choice) then
    	locale = localeChoice
    	locale_str = locale_values[localeChoice][2]
    	userInfo['LOCAL'] = locale_str
    	ServerConnection('/Script/Local/Change.php?data=' .. AES('{"ID":"' .. ID .. '", "LOCAL":"' .. userInfo['LOCAL'] .. '"}', 'enc'))
    	load(ServerConnection('/Script/Localization.php?data=' .. userInfo['LOCAL']))()
    	localeSetting()
  	end
  	mainMenu()
end

function mainMenu()
	gg.setVisible(false)
	local mainChoice = gg.choice({
		'🔸 Function List',
		'🗂 Config-Builder',
		userInfo['AVATAR'] .. ' Profile Manager',
		'⚙️ Language Settings',
		'❌ Exit'
	}, nil, string.format(database.MAIN_HEADER, ANDROMEDA_VERSION, SUPPORT_VERSION) .. database.LINK_TG)
	if (mainChoice == 1) then
		stateFuncMenu = true;
		showMenu()
	elseif (mainChoice == 2) then
		chooseBuilder()
	elseif (mainChoice == 3) then
		profileManager()
	elseif (mainChoice == 4) then
		localeSetting()
	elseif (mainChoice == 5) then
		gg.clearResults()
		AntiBanUpdate(true)
		gg.setVisible(true)
		return os.exit()
	end
end

local function init()
	GGSave()
	StorageConnect()
	ServerSetup()
	if (not ignore) then
		initAntiBan()
	end
	onlineUpdate()
	status(getPackageVersion())
	updateMenu(true)
	SpentTime(nil, true)
	mainMenu()
end

init()

while (true) do
	OnlineManager(40)
	SpentTime(40)

	if (AntiBanStatus) then
		AntiBanUpdate()
	else 
		AntiBanFatal()
	end

	if (gg.isVisible()) then
		gg.setVisible(false)
		OnlineManager(30)
		SpentTime(30)
		if (stateFuncMenu) then
			showMenu()
		else
			mainMenu()
		end
	end
end