local functionHook
local mode
local hookName
local installed = {}
local executorEnv
local hookFn
local restoreFn
local httpNames = {'httpget', 'httppost', 'http_request'}

local function sanitize(value, depth, seen)
	if depth > 6 then return '<max depth>' end

	local valueType = typeof(value)
	if valueType == 'nil' then return 'nil' end
	if valueType == 'string' or valueType == 'number' or valueType == 'boolean' then return value end
	if valueType == 'Instance' then return value:GetFullName() end

	if valueType == 'table' then
		if seen[value] then return '<cycle>' end
		seen[value] = true

		local result = {}
		for key, item in value do
			result[tostring(key)] = sanitize(item, depth + 1, seen)
		end

		seen[value] = nil
		return result
	end

	return tostring(value)
end

local function encode(value)
	local ok, result = pcall(function()
		return httpService:JSONEncode(value)
	end)

	return ok and result or tostring(value)
end

local function incidentFolder(kind)
	local millis = math.floor((tick() % 1) * 1000)
	local stamp = os.date('%Y%m%d-%H%M%S')..'-'..tostring(millis)
	local jobId = tostring(game.JobId):gsub('[^%w%-]', '')
	return 'InhalerHook/'..kind..'/'..stamp..'-'..jobId
end

local function saveIncident(kind, info, data)
	if typeof(executorEnv.writefile) ~= 'function' or typeof(executorEnv.makefolder) ~= 'function' then return end

	local folder = incidentFolder(kind)
	pcall(executorEnv.makefolder, 'InhalerHook')
	pcall(executorEnv.makefolder, 'InhalerHook/'..kind)
	pcall(executorEnv.makefolder, folder)
	pcall(executorEnv.writefile, folder..'/info.js', encode(info))
	pcall(executorEnv.writefile, folder..'/data', data)
end

local function logHttp(name, args, results)
	local info = {
		hook = name,
		time = os.date('%c'),
		jobId = tostring(game.JobId),
		placeId = game.PlaceId,
		args = sanitize(args, 0, {})
	}

	local response = results[1]
	local data

	if name == 'http_request' and typeof(response) == 'table' then
		info.status = response.StatusCode
		info.success = response.Success
		info.statusMessage = response.StatusMessage
		data = typeof(response.Body) == 'string' and response.Body or encode(sanitize(response, 0, {}))
	else
		data = typeof(response) == 'string' and response or tostring(response)
	end

	saveIncident('HTTP', info, data)
end

local function logCustom(name, args, results)
	local info = {
		hook = 'CustomHook',
		name = name,
		time = os.date('%c'),
		jobId = tostring(game.JobId),
		placeId = game.PlaceId,
		args = sanitize(args, 0, {})
	}

	saveIncident('CustomHook', info, encode(sanitize(results, 0, {})))
end

local function installHook(name, isCustom)
	local original = executorEnv[name]
	if typeof(original) ~= 'function' or installed[name] then return end

	local entry = {
		env = executorEnv,
		name = name,
		original = original
	}

	local hooked
	hooked = function(...)
		local args = table.pack(...)
		local results = table.pack(entry.bypass(table.unpack(args, 1, args.n)))

		if functionHook.Enabled then
			if isCustom then
				pcall(logCustom, name, args, results)
			else
				pcall(logHttp, name, args, results)
			end
		end

		return table.unpack(results, 1, results.n)
	end

	if typeof(hookFn) == 'function' then
		local ok, bypass = pcall(hookFn, original, hooked)
		entry.bypass = ok and typeof(bypass) == 'function' and bypass or original
	else
		entry.bypass = original
	end

	entry.hooked = hooked
	executorEnv[name] = hooked
	installed[name] = entry
end

local function cleanupHooks()
	for name, entry in installed do
		entry.env[name] = entry.original

		if typeof(restoreFn) == 'function' then
			pcall(restoreFn, entry.hooked)
		end

		installed[name] = nil
	end
end

functionHook = vape.Categories.Legit:CreateModule({
	Name = 'FunctionHook',
	Function = function(callback)
		if callback then
			executorEnv = typeof(getgenv) == 'function' and getgenv() or {}
			hookFn = executorEnv.hookfunction or executorEnv.hookfunc
			restoreFn = executorEnv.restorefunction

			if mode.Value == 'HTTP' then
				for _, name in httpNames do
					installHook(name, false)
				end
			else
				local name = hookName.Value
				name = name:gsub('^%s+', ''):gsub('%s+$', '')

				if name ~= '' then
					installHook(name, true)
				end
			end

			functionHook:Clean(cleanupHooks)
		else
			cleanupHooks()
		end
	end,
	Tooltip = 'Log hooked HTTP or custom function calls to InhalerHook.'
})
mode = functionHook:CreateDropdown({
	Name = 'Mode',
	List = {'HTTP', 'CustomHook'},
	Function = function()
		if functionHook.Enabled then
			functionHook:Toggle()
			functionHook:Toggle()
		end
	end
})
hookName = functionHook:CreateTextBox({
	Name = 'Hook Name',
	Placeholder = 'Global function name',
	Function = function()
		if functionHook.Enabled and mode.Value == 'CustomHook' then
			functionHook:Toggle()
			functionHook:Toggle()
		end
	end,
	Visible = false,
	Darker = true
})
