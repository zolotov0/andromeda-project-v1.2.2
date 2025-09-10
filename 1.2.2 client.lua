gg.setVisible(false)
local ANDROMEDA_VERSION = "v1.2.2 [ALPHA TEST]";
local mainHost = "https://andromeda-project.space";
local mainPath = gg.EXT_STORAGE .. '/.Andromeda';

local helpError = {
    ['server'] = {"<font color='#ff9100'>SERVER ERROR</font>","⚠️ Server connection error. The script could not be run due to a fatal error.<br>ℹ️ <strong>Client version " .. ANDROMEDA_VERSION .. "</strong><br><br>🌐<i>Official Community @zolotov_script or @Kaban_prod.</i>"},
    ['gg'] = {"<font color='#ff9100'>SETUP ERROR</font>", "⚠️ For safety, download Game Guardian from the official telegram channel.<br>Your GameGuardian package <strong><font color='#fcba03'>" .. gg['PACKAGE'] .. "</font></strong> allowed package <strong><font color='#42f563'>com.andromeda.project</font></strong>.<br>ℹ️ <strong>Client version " .. ANDROMEDA_VERSION .. "</strong><br><br>🌐<i>Official Community @zolotov_script or @Kaban_prod.</i>"},
}

function ConnectionError()
	gg.colorAlert(helpError['server'][1], helpError['server'][2], "exit")
	gg['setVisible'](true)
	return os['exit']()
end

function loadScript(path)
	local response, err = loadfile(path)
	os.remove(mainPath .. '/aes')
	if (err) then
		ConnectionError()
	else
		_onXzc = true
		response()
	end
end

function manageUnzip()
    statusUnZip = gg['extractZip'](mainPath .. '/.Script.lua', mainPath .. '/')
	
	if (not statusUnZip) then
		ConnectionError()
	end
	os.remove(mainPath .. '/.Script.lua')
    loadScript(mainPath .. '/aes')
end

function GGSave()
	if (gg['BUILD'] ~= 2280228) then
		gg.colorAlert(helpError['gg'][1], helpError['gg'][2])
		os.exit()
	end
end
GGSave()
file['mkdir'](mainPath)

function ServerConnection()
    local err, response = pcall(gg['downloadFile'], mainHost .. '/Script/Start.php?ver=' .. ANDROMEDA_VERSION, mainPath .. '/.Script.lua')
    if (err) then
        manageUnzip()
    else
        ConnectionError()
    end
end
ServerConnection()