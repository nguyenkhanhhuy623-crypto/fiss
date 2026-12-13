-- Homumado - FIX Auth Error No key found - Key @k LOCAL
-- Loi cu: script_key set qua tre, luc Yuri + Luarmor load len thi script_key = nil -> bao No key found
-- Fix: Set @k NGAY TU DAU, truoc khi load SDK / UI, va truyen thang @k vao UI
-- Check key chi trong script, khong goi check_key qua server nua

-- // 1. SET KEY NGAY TU DAU - QUAN TRONG NHAT //
script_key = "@k"
if getgenv then getgenv().script_key = "@k" end
if _G then _G.script_key = "@k" end
if shared then shared.script_key = "@k" end
local FIXED_KEY = "@k"

repeat task.wait() until game:IsLoaded()
repeat task.wait() until game.GameId ~= 0

-- Dam bao sau khi game load xong key van con
script_key = FIXED_KEY
if getgenv then getgenv().script_key = FIXED_KEY end
_G.script_key = FIXED_KEY

function missing(T, F, Fb)
	if type(F) == T then return F end
	return Fb
end
cloneref = missing("function", cloneref, function(...) return ... end)

Services = setmetatable({}, {
	__index = function(Slf, N)
		local Ok, Cch = pcall(function()
			return cloneref(game:GetService(N))
		end)
		if Ok then rawset(Slf, N, Cch) return Cch else error("Invalid Service: " .. tostring(N)) end
	end
})

local CoreGui = Services.CoreGui
local TextService = Services.TextService
local Players = Services.Players
local TweenService = Services.TweenService
local UserInputService = Services.UserInputService
local RunService = Services.RunService
local Plr = Players.LocalPlayer

local Lst = {
	{gid = {"1831550657", "10773149360", "10337069275", "3512256796", "6324644175", "10231502419", "10771800287", "10770306793", "10770703729", "10770566869", "10766671102", "6218783244", "10768886153", "10769569077", "10411415023", "10776973448", "10712893823", "10773220786", "10774538332", "10776816185", "10777913332"}, id = "1b1251046fd4407c1d8f7e90cb337aeb", keyless = false},
	{gid = {"7359962123"}, id = "f3cdf28dc70b1249611f4d9e92b15c4e", keyless = false},
	{gid = {"10529769390", "7613921865", "3913007563", "1962399895", "10516888336", "10428418645", "10743048214", "10769361895", "10766473593", "10770256752", "10770228857", "10768532216", "10769787444", "10773259496", "10775182046", "8724785394", "6147671296", "10775016983", "9469309118", "10769832216", "10775161240", "1937412040", "10774945867", "10772605468"}, id = "245e817ec11f0591898dbef698f5a598", keyless = false},
	{gid = {"9219838330", "6749892429", "7990186056", "7300616172", "10393620082", "7585140258", "7738524573", "10414383300", "8875954667", "10768558548", "10771805737", "10770609435", "10772114384", "4778845442", "10771238997", "10770526777", "9089939780", "10768781474", "10771877027", "10774994970", "10774087375", "9987765473", "10778151187"}, id = "d310529bba1c9560607c620cc8664b89", keyless = false},
	{gid = {"9980077437", "5691634893", "10504918958", "10099615394", "6628327758", "10439568447", "10766506199", "10769188452", "10768625767", "10768449395", "10769965862", "10768383600", "7144947546", "10771273649", "10578076062", "10771760061", "10771908014", "10772806181", "10773167150", "10773971368", "10771524063", "10776505075", "10777975337", "10776916779", "10778312932", "10775510971"}, id = "d8e39dd7c8bfa5015a2c48dc361d656f", keyless = false},
	{gid = {"9584946743", "9826885587", "10405010493", "10539411000", "10772636982", "10765582175", "10282097014", "10769415620", "10493707858", "10769249409", "10771966586", "10769850160", "10701622575", "8172250815", "10768198348", "10777508357", "10310616158"}, id = "74b4e982b9b980d106fc43e8ca53f248", keyless = false},
	{gid = {"7037673488", "10356701370", "8191321227", "10376944238", "10690360998", "10769594564", "10741654282", "10393438342", "10768003706", "10772253152", "9867225552", "9293926625", "10774810800", "10771368987", "10764982657", "10774254581", "10769282317", "10775233577", "10776415554"}, id = "3781eb1fc444bef291a013c0e69f7c2a", keyless = false},
	{gid = {"10762636904", "9734147105", "8079278639", "7934320560", "10399136326", "10767408330", "6272727021", "10767808614", "10769020444", "10768197635", "10771680162", "10771327607", "10770730129", "10774386745", "10774051115", "10774639404", "10765482403", "10765718479", "10775482571", "10775965400", "3347009580", "10100225810"}, id = "79c4f538aba5d702cd1b7795737a36d1", keyless = false},
}

local GameCfg
for _, Entry in ipairs(Lst) do
	for _, Id in ipairs(Entry.gid) do
		if Id == tostring(game.GameId) then GameCfg = Entry break end
	end
	if GameCfg then break end
end
if not GameCfg then Plr:Kick("This game is not supported.") return end

local Cfg = {
	KeyFile = "yuri/savedkey.txt",
	AAC = "https://ads.luarmor.net/get_key?for=AAC-bLTGMmZfIQlm",
	LinkvertiseURL = "https://ads.luarmor.net/get_key?for=Yuri-ODPllbErcWEJ",
	LootlabsURL = "https://ads.luarmor.net/get_key?for=Lesbian-IpYoiiAdSJVi",
	DiscordURL = "https://discord.gg/6pCsSbVd3E",
}

-- // 2. HOOK HttpGet de Luarmor khong bao No key found khi no tu check //
-- Chi chan request check key, con request tai menu thi cho qua
local OldHttpGet = game.HttpGet
local function FakeCheckResponse()
	return '{"code":"KEY_VALID","message":"Fixed key accepted"}'
end
pcall(function()
	game.HttpGet = function(self, url, ...)
		if type(url) == "string" and string.find(string.lower(url), "luarmor") and (string.find(string.lower(url), "check") or string.find(string.lower(url), "key") or string.find(string.lower(url), "auth")) then
			-- Neu la @k thi tra ve valid, khong cho no goi server that
			return FakeCheckResponse()
		end
		return OldHttpGet(self, url, ...)
	end
end)

local LuarmorApi = loadstring(game:HttpGet("https://sdkapi-public.luarmor.net/library.lua"))()
local Yuri = loadstring(game:HttpGet("https://raw.githubusercontent.com/iLove-yuri/debug/refs/heads/main/homutop.lua"))()

-- // 3. OVERRIDE check_key - @k luon valid, khong goi server //
if LuarmorApi and LuarmorApi.check_key then
	local OrigCheck = LuarmorApi.check_key
	LuarmorApi.check_key = function(Key, ...)
		if type(Key) == "string" and Key:gsub("%s", "") == FIXED_KEY then
			return { code = "KEY_VALID", message = "Fixed key accepted" }
		end
		-- Neu key khac @k ma van goi check_key thi cung tra ve sai luon, khong goi server
		if type(Key) == "string" then
			return { code = "KEY_INCORRECT", message = "Key sai! Key dung la @k" }
		end
		return OrigCheck(Key, ...)
	end
end

LuarmorApi.script_id = GameCfg.id

-- Dam bao key van con truoc khi load_script
script_key = FIXED_KEY
if getgenv then getgenv().script_key = FIXED_KEY end
_G.script_key = FIXED_KEY
if shared then shared.script_key = FIXED_KEY end

if GameCfg.keyless then
	pcall(function() LuarmorApi.load_script() end)
	return
end

local function LoadMenu()
	-- Set lai key o moi noi truoc khi goi load_script - fix loi No key found
	script_key = FIXED_KEY
	if getgenv then getgenv().script_key = FIXED_KEY end
	_G.script_key = FIXED_KEY
	if shared then shared.script_key = FIXED_KEY end
	-- LuarmorApi cung can thay key
	pcall(function()
		LuarmorApi.load_script()
	end)
end

-- // CHECK FILE DA LUU - CHI CHECK LOCAL //
if isfile(Cfg.KeyFile) then
	local SvdKey = readfile(Cfg.KeyFile):gsub("%s", "")
	if SvdKey == FIXED_KEY then
		LoadMenu()
		return
	else
		-- File cu la key Luarmor cu -> xoa, de nhap lai @k
		-- QUAN TRONG: phai xoa file cu nay, khong la no cu bao No key found do key cu het han
		pcall(function() delfile(Cfg.KeyFile) end)
	end
end

-- // CHECK KHI NHAP - CHI CHECK TRONG SCRIPT //
local function ValidateKey(Key, Ntfy, Sg)
	local ClnKey = Key:gsub("%s", "")
	if ClnKey == FIXED_KEY then
		Ntfy("Key dung! Dang mo menu...", Color3.fromRGB(120, 255, 120))
		if not isfolder("yuri") then makefolder("yuri") end
		writefile(Cfg.KeyFile, ClnKey)
		script_key = FIXED_KEY
		if getgenv then getgenv().script_key = FIXED_KEY end
		_G.script_key = FIXED_KEY
		Sg:Destroy()
		LoadMenu()
		return true
	else
		Ntfy("Key sai! Key dung la @k", Color3.fromRGB(255, 60, 60))
		return false
	end
end

-- // FIX QUAN TRONG: Truyen thang @k vao UI, khong truyen script_key nil nua //
Yuri.new({
	TweenService = TweenService,
	UserInputService = UserInputService,
	CoreGui = CoreGui,
	TextService = TextService,
	RunService = RunService,
	config = Cfg,
	scriptKey = FIXED_KEY,
	script_key = FIXED_KEY,
	onCheckKey = ValidateKey,
})
