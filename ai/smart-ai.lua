-- This is the Smart AI,and it should be loaded and run at the server side

-- "middleclass" is the Lua OOP library written by kikito
-- more information see: https://github.com/kikito/middleclass
local middleclass = require "middleclass"
dofile("lua/ai/mode-ai.lua")
dofile("lua/ai/value-boundary.lua")

-- initialize the random seed for later use
math.randomseed(os.time())

-- SmartAI is the base class for all other specialized AI classes
SmartAI = middleclass.class("SmartAI")

local version = "QSanguosha AI 20141006 (V1.32 Alpha)"

-- checkout https://github.com/haveatry823/QSanguoshaAI for details

--- this function is only function that exposed to the host program
--- and it clones an AI instance by general name
-- @param player The ServerPlayer object that want to create the AI object
-- @return The AI object
function CloneAI(player)
	return SmartAI(player).lua_ai
end

if type(patterns) ~= "function" then
	local cached_ban_packages = {}
	local card_names = {}
	local class_to_name = {}
	equip_patterns = equip_patterns or {}

	function patterns(class)
		if type(class) == "string" then
			return class_to_name[class] or class
		end
		local ban_packages = sgs.Sanguosha:getBanPackages()
		if ban_packages ~= cached_ban_packages then
			cached_ban_packages = ban_packages
			card_names = {}
			equip_patterns = {}
			for id = 0, sgs.Sanguosha:getCardCount() - 1 do
				local card = sgs.Sanguosha:getEngineCard(id)
				if not table.contains(card_names, card:objectName()) then
					class_to_name[card:getClassName()] = card:objectName()
					if string.sub(card:objectName(), 1, 1) ~= "_"
					and not table.contains(ban_packages, card:getPackage()) then
						if card:getTypeId() < 3 then
							table.insert(card_names, card:objectName())
						else
							table.insert(equip_patterns, card:objectName())
						end
					end
				end
			end
		end
		if class == true then
			return class_to_name
		end
		return card_names
	end
end

sgs.ais =				 		{}
sgs.ai_role = 					{}
sgs.roleValue = 				{}
sgs.ai_card_intention =			{}
sgs.ai_playerchosen_intention = {}
sgs.ai_playerschosen_intention = {}
sgs.ai_Yiji_intention =			{}
sgs.ai_retrial_intention =		{}
sgs.ai_keep_value =		 		{}
sgs.ai_use_value =				{}
sgs.ai_use_priority =			{}
sgs.ai_suit_priority =			{}
sgs.ai_chaofeng =				{}
sgs.ai_skill_invoke =			{}
sgs.ai_skill_suit =		 		{}
sgs.ai_skill_cardask =			{}
sgs.ai_skill_choice =			{}
sgs.ai_general_choice =			{}  -- 通用选将策略（按 reason 或武将名索引）
sgs.ai_general_choice_for_lord =	{}  -- 主公开局选将专用策略
sgs.ai_skill_askforag =	 		{}
sgs.ai_skill_askforyiji =		{}
sgs.ai_skill_pindian =			{}
sgs.ai_filterskill_filter = 	{}
sgs.ai_skill_playerchosen = 	{}
sgs.ai_skill_discard =			{}
sgs.ai_cardshow =				{}
sgs.ai_nullification =			{}
sgs.ai_skill_cardchosen =		{}
sgs.ai_skill_use =				{}
sgs.ai_cardneed =				{}
sgs.ai_skill_use_func =	 		{}
sgs.ai_skills =			 		{}
sgs.ai_slash_weaponfilter = 	{}	-- 如果要用武器牌 攻擊範圍內敵方角色有什麼特點 武器會更有利 (空城古錠刀)
sgs.ai_slash_prohibit =	 		{}
sgs.ai_view_as =				{}
sgs.ai_cardsview =				{}
sgs.ai_cardsview_valuable = 	{}
sgs.dynamic_value =			 	{
	damage_card =			{},
	control_usecard =		{},
	control_card =			{},
	lucky_chance =			{},
	benefit =				{}
}
sgs.ai_choicemade_filter =		{
	cardUsed =				{},
	cardResponded =			{},
	skillInvoke =			{},
	skillChoice =			{},
	cardChosen =			{},
	pindian =				{}
}
sgs.ai_need_damaged =			{}
sgs.ai_event_callback =	 		{}
sgs.ai_NeedPeach =				{}
sgs.ai_judgeGood =				{}
sgs.ai_need_retrial_func =		{}
sgs.ai_use_revises =			{}
sgs.ai_guhuo_card =		 		{}
sgs.ai_target_revises =	 		{}
sgs.ai_useto_revises =			{}
sgs.ai_skill_defense = 			{}
sgs.card_value = 				{}
sgs.ai_card_priority =			{}
sgs.ai_poison_card =			{}
sgs.ai_skill_playerschosen =	{}
sgs.ai_used_revises =			{}
sgs.weapon_range = 				{}
sgs.ai_nullification_threat_table = {}	--有成本無效牌列表
sgs.ai_target_recommend =		{}  -- 目標推薦邏輯 全場技能列表，需判斷是否有技能
sgs.ai_target_recommend_global = {}  -- 全局目標推薦邏輯（不依賴技能持有，固定對所有目標執行）元素：{ name = 名稱, eval = 函數 }
sgs.drawSkillsList =			{}  -- 給牌類技能列表，用於checkIsDrawCard判斷
sgs.damageSkillsList =			{}  -- 傷害類技能列表，用於checkIsDamageCard判斷
sgs.buffSkillsList =			{}  -- 增益類技能列表，用於checkIsBuff判斷
sgs.debuffSkillsList =			{}  -- 減益類技能列表，用於checkIsDebuff判斷
sgs.recoverSkillsList =			{}  -- 回復類技能列表，用於checkIsRecover判斷
sgs.decreaseSkillsList =		{}  -- 減少手牌/裝備類技能列表，用於checkIsDecreaseCard判斷
sgs.turnOverSkillsList =		{}  -- 翻面類技能列表，用於checkIsTurnOver判斷
sgs.ai_skill_carduse =			{}
sgs.ai_damage_reason_suppress_intention = {}	--技能牌/技能傷害（不會更新仇恨）
sgs.ai_damage_from_flag_intention = {}	--傷害來源flag（指定更新仇恨）
sgs.ai_voluntary_give_skills =	{}  -- 可自行選擇給牌的技能名白名單（不會更新仇恨）
sgs.ai_card_combo_use = 		{}	-- 用牌摸牌系技能
sgs.ai_dont_hurt_from = {} 			-- 攻擊方免傷觸發註冊表 (涵蓋技能、標記、牌堆)
sgs.ai_dont_hurt_to = {}			-- 防守方免傷觸發註冊表 (涵蓋技能、標記、牌堆)
sgs.ai_hasBuquEffect_skill = {}
sgs.ai_canNiepan_skill = {}
sgs.ai_hasTuntianEffect_skill = {}
sgs.ai_getLeastHandcardNum_skill = {}
sgs.ai_getBestHp_skill = {}
sgs.ai_canliegong_skill = {}


-- AI出牌隨機性配置
-- 設置為0則完全按優先級排序（原始行為）
-- 設置為1則使用默認隨機範圍（推薦）
-- 可以設置更大的值來增加隨機性，但可能影響AI智能
sgs.ai_card_randomness = 1


function dumpGameState(room, card)
    local log_table = {}
    table.insert(log_table, "==================================================")
    table.insert(log_table, "TIME: " .. os.date("%Y-%m-%d %H:%M:%S"))
    
    -- [1] 記錄當前卡牌資訊
    if card then
        table.insert(log_table, ">>> [Target Card Info] <<<")
        table.insert(log_table, string.format("Card: %s [%s %s] (ID: %d)", 
            card:getClassName(), card:getSuitString(), card:getNumberString(), card:getEffectiveId()))
        
        local c_flags = {}
        for _, f in ipairs(card:getFlags()) do table.insert(c_flags, f) end
        table.insert(log_table, "Card Flags: " .. table.concat(c_flags, ", "))
    end

    -- [2] 記錄全場角色資訊
    table.insert(log_table, "\n>>> [Global Players Info] <<<")
    for _, p in sgs.qlist(room:getAlivePlayers()) do
        -- 基礎資訊
        table.insert(log_table, string.format("\n[%s] %s | Real Role: %s | AI Role: %s", 
            p:objectName(), p:getGeneralName(), p:getRole(), sgs.ai_role[p:objectName()] or "unknown"))
        table.insert(log_table, string.format("HP: %d/%d | Handcards: %d (Max: %d) | AtkRange: %d", 
            p:getHp(), p:getMaxHp(), p:getHandcardNum(), p:getMaxCards(), p:getAttackRange()))

        -- 技能
        local skills = {}
        for _, sk in sgs.qlist(p:getVisibleSkillList(true)) do table.insert(skills, sk:objectName()) end
        table.insert(log_table, "Skills: " .. table.concat(skills, ", "))

        -- 標記 (Marks)
        local marks = {}
        for _, m in ipairs(p:getMarkNames()) do
            if p:getMark(m) > 0 then table.insert(marks, m .. ":" .. p:getMark(m)) end
        end
        if #marks > 0 then table.insert(log_table, "Marks: " .. table.concat(marks, ", ")) end

        -- 牌堆 (Piles)
        local piles = {}
        for _, pn in ipairs(p:getPileNames()) do
            local pile = p:getPile(pn)
            if pile:length() > 0 then table.insert(piles, pn .. ":" .. pile:length()) end
        end
        if #piles > 0 then table.insert(log_table, "Piles: " .. table.concat(piles, ", ")) end

        -- 狀態 Flag
        local flags = {}
        for _, f in ipairs(p:getFlags()) do table.insert(flags, f) end
        if #flags > 0 then table.insert(log_table, "Flags: " .. table.concat(flags, ", ")) end

        -- 距離矩陣
        local dists = {}
        for _, other in sgs.qlist(room:getAlivePlayers()) do
            if p:objectName() ~= other:objectName() then
                table.insert(dists, other:getGeneralName() .. ":" .. p:distanceTo(other))
            end
        end
        table.insert(log_table, "DistTo: {" .. table.concat(dists, ", ") .. "}")
    end
    table.insert(log_table, "==================================================\n")

    -- 執行寫入
    local file = io.open("lua/ai/state_dump.log", "a")
    if file then
        file:write(table.concat(log_table, "\n"))
        file:close()
    end
end


for i=sgs.NonTrigger,sgs.EventForDiy do
	sgs.ai_event_callback[i] = {}
end

do
	sgs.playerRoles = {lord=0,loyalist=0,rebel=0,renegade=0}
	sgs.aiData = {drawData={},convertData={},damageData={},throwData={}}
	
	-- Performance optimization: caching
	sgs.qlist_cache = {}
	sgs.qlist_cache_gen = 0
	sgs.defense_cache = {}
	sgs.defense_cache_time = 0

	sgs.ai_type_name = {"SkillCard","BasicCard","TrickCard","EquipCard"}
	
	sgs.lose_equip_skill = "kofxiaoji|xiaoji|xuanfeng|nosxuanfeng|tenyearxuanfeng|mobilexuanfeng"
	
	sgs.need_kongcheng = "lianying|noslianying|kongcheng|sijian|hengzheng"
	
	sgs.masochism_skill = "guixin|yiji|fankui|nosfankui|jieming|xuehen|neoganglie|ganglie|nosganglie|vsganglie|enyuan|"..
						"fangzhu|nosenyuan|langgu|quanji|zhiyu|renjie|tanlan|tongxin|huashen|duodao|chengxiang|benyu"
	
	sgs.wizard_skill = "nosguicai|guicai|guidao|olguidao|jilve|tiandu|luoying|noszhenlie|huanshi|jinshenpin"
	
	sgs.wizard_harm_skill = "nosguicai|guicai|guidao|olguidao|jilve|jinshenpin|midao|zhenyi"
	
	sgs.priority_skill = "dimeng|haoshi|qingnang|nosjizhi|jizhi|guzheng|qixi|jieyin|guose|duanliang|jujian|fanjian|"..
						"neofanjian|lijian|noslijian|manjuan|tuxi|qiaobian|yongsi|zhiheng|luoshen|nosrende|rende|"..
						"mingce|wansha|gongxin|jilve|anxu|qice|yinling|heg_qingcheng|houyuan|zhaoxin|shuangren|zhaxiang|"..
						"xiansi|junxing|bifa|yanyu|shenxian|jgtianyun"
	
	sgs.save_skill = "jijiu|buyi|nosjiefan|chunlao|tenyearchunlao|secondtenyearchunlao|longhun|newlonghun"
	
	sgs.exclusive_skill = "huilei|duanchang|wuhun|buqu|dushi"
	
	sgs.dont_kongcheng_skill = "yuce|tanlan|toudu|qiaobian|jieyuan|anxian|liuli|chongzhen|tianxiang|tenyeartianxiang|"..
						"oltianxiang|guhuo|nosguhuo|olguhuo|leiji|nosleiji|olleiji|qingguo|yajiao|chouhai|tenyearchouhai|"..
						"nosrenxin|taoluan|tenyeartaoluan|huisheng|zhendu|newzhendu|kongsheng|zhuandui|longhun|"..
						"newlonghun|fanghun|olfanghun|mobilefanghun|zhenshan|jijiu|daigong|yinshicai"
	
	sgs.Active_cardneed_skill = "paoxiao|tenyearpaoxiao|olpaoxiao|tianyi|xianzhen|shuangxiong|nosjizhi|jizhi|guose|"..
						"duanliang|qixi|qingnang|luoyi|guhuo|nosguhuo|jieyin|zhiheng|rende|nosrende|nosjujian|luanji|"..
						"qiaobian|lirang|mingce|fuhun|spzhenwei|nosfuhun|nosluoyi|yinbing|jieyue|sanyao|xinzhan"
	
	sgs.notActive_cardneed_skill = "kanpo|guicai|guidao|beige|xiaoguo|liuli|tianxiang|jijiu|leiji|nosleiji"..
						"qingjian|zhuhai|qinxue|jspdanqi|"..sgs.dont_kongcheng_skill
	
	sgs.cardneed_skill = sgs.Active_cardneed_skill.."|"..sgs.notActive_cardneed_skill
	
	sgs.drawpeach_skill = "tuxi|qiaobian"
	
	sgs.recover_hp_skill = "nosrende|rende|tenyearrende|kofkuanggu|kuanggu|tenyearkuanggu|zaiqi|mobilezaiqi|jieyin|"..
						"qingnang|shenzhi|longhun|newlonghun|ytchengxiang|quji|dev_zhiyu|dev_pinghe|dev_qiliao|dev_saodong"
	
	sgs.recover_skill =	"yinghun|hunzi|nosmiji|noszishou|zishou|olzishou|tenyearzishou|ganlu|xueji|shangshi|nosshangshi|"..
						"buqu|miji|"..sgs.recover_hp_skill
	
	sgs.use_lion_skill = "longhun|newlonghun|duanliang|qixi|guidao|noslijian|lijian|jujian|nosjujian|zhiheng|mingce|"..
						"yongsi|fenxun|gongqi|yinling|jilve|heg_qingcheng|neoluoyi|diyyicong"
	
	sgs.need_equip_skill = "shensu|tenyearshensu|mingce|jujian|beige|yuanhu|huyuan|gongqi|nosgongqi|yanzheng|heg_qingcheng|"..
						"neoluoyi|longhun|newlonghun|shuijian|yinbing"
	
	sgs.straight_damage_skill = "qiangxi|nosxuanfeng|duwu|danshou"
	
	sgs.double_slash_skill = "paoxiao|tenyearpaoxiao|olpaoxiao|fuhun|tianyi|xianzhen|zhaxiang|lihuo|jiangchi|shuangxiong|"..
						"qiangwu|luanji"
	
	sgs.need_maxhp_skill = "yingzi|zaiqi|yinghun|hunzi|juejing|ganlu|noszishou|miji|chizhong|xueji|quji|xuehen|shude|"..
						"neojushou|tannang|fangzhu|nosshangshi|nosmiji|yisuan|xuhe"
	
	sgs.bad_skills = "benghuai|wumou|shiyong|yaowu|zaoyao|chanyuan|chouhai|tenyearchouhai|lianhuo|ranshang"
	
	sgs.hit_skill = "wushuang|fuqi|tenyearfuqi|zhuandui|tieji|nostieji|dahe|olqianxi|qianxi|tenyearjianchu|oljianchu|"..
					"wenji|tenyearbenxi|mobileliyong|olwushen|tenyearliegong|liegong|kofliegong|tenyearqingxi|wanglie|"..
					"conqueror|zhaxiang|tenyearyijue|yijue|xiongluan|xiying|"

	-- 翻面类技能列表
	sgs.turnOverSkillsList = {
		"jushou", "nosjushou", "neojushou", "super_jushou",
		"fangzhu", "mobilefangzhu", "mobilemoufangzhu", "jilve_mobilefangzhu",
		"jiushi", "mobilejiushi", "qljiushi", "oljiushi",
		"junxing", "mobilejunxing",
		"olxingwu", "lulve", "caiyi", "daili", "shisuan", "jiusi",
		"mobilexincunsi", "mobilexinguixiu",
		"mobilemoushensu", "mobileshensu",
		"guixin", "newguixin", "shenfen", "szfscliu",
		"olshebian", "olrenxin", "nosrenxin",
		"olfuli", "mobilefuli", "mobilebeige",
		"biejun", "pojun", "cangni",
		"jghuodi", "jgdidong", "jgdixian", "jglingyu", "bossdidong", "boss_xushi",
		"mobilemouqiaomeng", "fuji", "zhanlie"
	}
	
	sgs.Friend_All = 0
	sgs.Friend_Draw = 1
	sgs.Friend_Male = 2
	sgs.Friend_Female = 3
	sgs.Friend_Wounded = 4
	sgs.Friend_MaleWounded = 5
	sgs.Friend_FemaleWounded = 6
	sgs.Friend_Weak = 7
end

function SmartAI:initialize(player)
	self.player = player
	self.room = player:getRoom()
	self.role = player:getRole()
	self.lua_ai = sgs.LuaAI(player)
	self.lua_ai.callback = function(full_method_name,...)
		--[[if self.room:getTag("callback"):toBool() then
			self.room:removeTag("callback")
			sgs.callback_time = os.time()
		elseif sgs.callback_time and os.time()-sgs.callback_time>9 then
		 	self.room:writeToConsole(full_method_name)
			return
		end]]
		local method_name = 1
		while true do
			local found = string.find(full_method_name,"::",method_name)
			if type(found)=="number" then method_name = found+2 else break end
		end
		method_name = string.sub(full_method_name,method_name)
		local method = self[method_name]
		if method then
			current_self = self
			
			local success, result1, result2 = pcall(method, self, ...)
			if success then 
				return result1, result2
			else
                self.room:writeToConsole("[AI_CALLBACK_ERROR] " .. method_name .. ": " .. tostring(result1))
				self.room:writeToConsole(method_name)
				self.room:writeToConsole(result1)
				self.room:outputEventStack()
				for _, w in ipairs({...}) do
					if type(w) == "string" then self.room:writeToConsole(w) end
				end
			end
		end
	end
	
	if self.room:getTag("initialized"):toBool()~=true then
		sgs.defense = {}
		sgs.drawData = {}
		sgs.turncount = 0
		sgs.throwData = {}
		sgs.damageData = {}
		sgs.convertData = {}
		sgs.recoverData = {}
		global_room = self.room
		sgs.sort_time = os.time()
		sgs.getMode = self.room:getMode()
		sgs.AIChat = sgs.GetConfig("AIChat",true)
		global_delay = sgs.GetConfig("OriginAIDelay",0)
		self.room:setTag("initialized",sgs.QVariant(true))
		sgs.ai_humanized = sgs.GetConfig("AIHumanized",true)
	-- 50p soak: humanized random branches add variance without helping headless.
	if sgs.getMode=="50p" then sgs.ai_humanized = false end
		self.room:writeToConsole(version..",Powered by ".._VERSION)
	end
	local modeAI = sgs.modeAIEnabled(self.room, self.player)
	-- Include seated players before special-mode drafts and after mid-game joins.
	-- Only fill missing entries; existing seats keep their learned values.
	for i,ap in sgs.qlist(self.room:getPlayers())do
		local name = ap:objectName()
		if sgs.roleValue[name] == nil then
			sgs.ai_role[name] = "neutral"
			sgs.roleValue[name] = {lord=0,loyalist=0,rebel=0,renegade=0}
			sgs.roleValue[name][ap:getRole()] = 0
			if modeAI then
				-- The legacy shared table may contain public identities, never another viewer's secrets.
				if self.room:isRoleRevealed(ap) then sgs.ai_role[name] = ap:getRole() end
			elseif ap:getRole()=="lord" then
				sgs.roleValue[name]["lord"] = 99999
				sgs.roleValue[name]["loyalist"] = 65535
				sgs.ai_role[name] = "loyalist"
			elseif isRolePredictable() then
				if ap:getRole()=="renegade" then sgs.explicit_renegade = true end
				sgs.roleValue[name][ap:getRole()] = 65535
				sgs.ai_role[name] = ap:getRole()
			end
		end
		if sgs.defense[name] == nil then sgs.defense[name] = i end
		if sgs.ai_NeedPeach[name] == nil then sgs.ai_NeedPeach[name] = 0 end
	end
	self.toUse = {}
	self.keepdata = {}
	self.keepValue = {}
	current_self = self
	self.harsh_retain = true
	self.aiUsing = sgs.IntList()
	self.disabled_ids = sgs.IntList()
	sgs.debugmode = false
	-- sgs.debugmode = true
	sgs.ais[player:objectName()] = self
	self:updatePlayers(false)
end

	
-- Function to invalidate qlist cache
function sgs.invalidate_qlist_cache()
	sgs.qlist_cache = {}
	-- aiConnect／target_recommend 快取跟隨同一個失效點: 裝備、技能、標記都在 event 內變動
	sgs.ai_connect_cache = {}
	sgs.ai_active_recommends_cache = nil
	sgs.ai_crossbow_cache = {}
	sgs.ai_slash_query_cache = {}
	sgs.qlist_cache_gen = (sgs.qlist_cache_gen or 0) + 1
end

function sgs.qlist_cached(qlist_obj, cache_key)
	if not cache_key then
		return sgs.QList2Table(qlist_obj)
	end
	
	-- 失效改由 sgs.invalidate_qlist_cache() 驅動 (每個 trigger event 一次),
	-- 不再用 os.time(): 一秒的粒度在動輒數十秒的單次 AI 決策裡沒有意義。
	if not sgs.qlist_cache[cache_key] then
		sgs.qlist_cache[cache_key] = sgs.QList2Table(qlist_obj)
	end
	return sgs.qlist_cache[cache_key]
end

-- Performance: Helper to get cached alive players for current room
function sgs.getCachedAlivePlayers()
	if not global_room then return {} end
	return sgs.qlist_cached(global_room:getAlivePlayers(), "global_alive_players")
end

-- Performance: Helper to get cached all players for current room
function sgs.getCachedAllPlayers()
	if not global_room then return {} end
	return sgs.qlist_cached(global_room:getPlayers(), "global_all_players")
end

sgs.ai_cache_verify = (os and os.getenv and (os.getenv("QSAN_AI_CACHE_VERIFY") or "") ~= "") or false

function sgs.getPlayerSkillList(player)
	-- 技能清單與主公技判定仍是原生查詢；代理要明講未支援，不回空清單。
	-- 這是每次決策上萬次的熱路徑，原生輸入只付一次 type() 檢查。
	if type(player)=="table" then aiRejectValueView("getPlayerSkillList",player) end
	-- Cache key for skill list
	local cache_key = "skills_" .. player:objectName()

	-- 舊版以 os.time() 為鍵, 但只「讀」sgs.qlist_cache_time 而從不推進它,
	-- 推進只發生在 sgs.qlist_cached() 裡; 於是這份快取幾乎永遠 miss,
	-- 且 miss 時連寫入都會被下面的同一個條件擋掉。20 人局單次決策實測
	-- getSkillList 被呼叫 35257 次。改為與 qlist_cached 共用 generation 失效。
	local cached = sgs.qlist_cache[cache_key]
	if cached and not sgs.ai_cache_verify then
		return cached
	end
	
	local skills = {}
	for _,skill in sgs.qlist(player:getSkillList(true))do
		if skill:isLordSkill() then if player:hasLordSkill(skill) then table.insert(skills,skill) end
		elseif player:hasSkill(skill) then table.insert(skills,skill) end
	end
	if player:hasSkill("weidi") then
		local gl = global_room:getLord()
		if gl and gl~=player then
			for _,skill in sgs.qlist(gl:getSkillList(true))do
				if skill:isLordSkill() then table.insert(skills,skill) end
			end
		end
	end
	
	-- 對拍模式 (QSAN_AI_CACHE_VERIFY=1): 快取命中時仍重算一次並逐項比對,
	-- 用來證明「變快」不是靠「算錯」。回傳值一律沿用快取, 行為與正常模式相同。
	if cached then
		sgs.ai_cache_checked = (sgs.ai_cache_checked or 0) + 1
		local mismatch = (#cached ~= #skills)
		if not mismatch then
			for i = 1, #skills do
				if aiSkillKey(cached[i]) ~= aiSkillKey(skills[i]) then
					mismatch = true
					break
				end
			end
		end
		if mismatch then
			local function names(t)
				local o = {}
				for i = 1, #t do o[i] = t[i]:objectName() end
				return table.concat(o, ",")
			end
			sgs.ai_cache_mismatch = (sgs.ai_cache_mismatch or 0) + 1
			print(string.format("[AI_CACHE_MISMATCH] %s cached=[%s] fresh=[%s]",
				player:objectName(), names(cached), names(skills)))
		end
		if sgs.ai_cache_checked % 2000 == 0 then
			print(string.format("[AI_CACHE_VERIFY] checked=%d mismatch=%d",
				sgs.ai_cache_checked, sgs.ai_cache_mismatch or 0))
		end
		return cached
	end

	-- Cache the result
	sgs.qlist_cache[cache_key] = skills

	return skills
end

-- Performance: Function to get pre-split skill list
function sgs.getSkillList(skill_string_name)
	local cache_name = skill_string_name .. "_list"
	if not sgs[cache_name] then
		local skill_string = sgs[skill_string_name]
		if skill_string then
			sgs[cache_name] = skill_string:split("|")
		end
	end
	return sgs[cache_name] or {}
end

function sgs.getCardNumAtCertainPlace(card,place)
	local num = 0
	if card and card:isVirtualCard() then
		for _,id in sgs.qlist(card:getSubcards())do
			if global_room:getCardPlace(id)==place
			then num = num+1 end
		end
	elseif place==sgs.Player_PlaceHand
	then num = 1 end
	return num
end

function sgs.getValue(player)
	--if type(player)~="userdata" then return 0 end
	return player:getHp()*2+player:getHandcardNum()+player:getHandPile():length()
end

function gdt(di)
	local n = 0
	if #di==0 then return 0 end
	for _,x in ipairs(di)do
		n = n+x
	end
	return n/#di
end

function sgs.getDefense(player,start)--状态值
	--if type(player)~="userdata" then return 0 end
	if start~=true or not sgs.ai_humanized or sgs.turncount<1 then
		return sgs.getValue(player)+sgs.defense[player:objectName()]
	end
	
	-- Performance: Use cache for defense calculation
	local player_name = player:objectName()
	local current_time = os.time()
	local cache_key = player_name .. "_" .. sgs.turncount
	
    if sgs.defense_cache_time ~= current_time then
        sgs.defense_cache = {}
        sgs.defense_cache_time = current_time
    end
	if sgs.defense_cache[cache_key] then
        return sgs.defense_cache[cache_key]
    end
	sgs.defense_cache[cache_key] = sgs.getValue(player) + (sgs.defense[player_name] or 0)

	
	-- Pre-compute aggregated data once per call
	local drawData = {}	
	for t,st in pairs(sgs.aiData.drawData)do
		drawData[t] = gdt(st)
	end
	local damageData = {}
	for t,st in pairs(sgs.aiData.damageData)do
		damageData[t] = gdt(st)
	end
	local throwData = {}
	for t,st in pairs(sgs.aiData.throwData)do
		throwData[t] = gdt(st)
	end
	local convertData = {}
	for t,st in pairs(sgs.aiData.convertData)do
		convertData[t] = gdt(st)
	end
	local dt = aiConnect(player)
	local defense = #dt*0.2
	for _,ac in ipairs(dt)do
		local invoke = sgs.ai_skill_defense[ac]
		if type(invoke)=="function"	then
			invoke = invoke(current_self,player)
			if type(invoke)=="number" then defense = defense+invoke end
		elseif type(invoke)=="number" then defense = defense+invoke end
		invoke = sgs.Sanguosha:getTriggerSkill(ac)
		if invoke and invoke:hasEvent(sgs.Damaged)
		then defense = defense+3 end
		invoke = sgs.Sanguosha:getSkill(ac)
		if invoke and string.find(invoke:getDescription(),"已损失")
		then defense = defense+2 end
		invoke = drawData[ac]
		if type(invoke)=="number"
		then defense = defense-invoke end
		invoke = damageData[ac]
		if type(invoke)=="number"
		then defense = defense-invoke end
		invoke = throwData[ac]
		if type(invoke)=="number"
		then defense = defense-invoke end
		invoke = convertData[ac]
		if type(invoke)=="number"
		then defense = defense-invoke end
	end
	local ai_player_name = sgs.ais[player:objectName()]
	for k,n in pairs(current_self.keepdata)do
		for _,c in ipairs(ai_player_name:getCard(k,true))do
			if c:getTypeId()<1 or c:isVirtualCard() then defense = defense-n break end
		end
	end
	-- Performance: Use pre-split skill lists
	for _,masochism in ipairs(sgs.getSkillList("masochism_skill"))do
		if player:hasSkill(masochism) --and current_self:isGoodHp(player)
		then defense = defense+1 end
	end
	for _,exclusive in ipairs(sgs.getSkillList("exclusive_skill"))do
		if player:hasSkill(exclusive) --and current_self:isWeak(player)
		then defense = defense+3 end
	end
	if player:getMark("@tied")>0 then defense = defense+1 end
	if player:getMark("xhate")>0 and player:hasLordSkill("shichou") then
		for _,p in sgs.qlist(player:getAliveSiblings())do
			if p:getMark("hate_"..player:objectName())>0 and p:getMark("@hate_to")>0
			then defense = defense+p:getHp() break end
		end
	end
	if player:getHp()<=2 then
		defense = defense-0.4
	end
	if player:getHp()>getBestHp(player) then defense = defense+0.8 end
	if isLord(player) then
		defense = defense-0.4
		if sgs.isLordInDanger()
		then defense = defense-0.7 end
	end
	if not player:faceUp() then defense = defense-1 end
	if player:getMark("@skill_invalidity")>0 then defense = defense-5 end
	if player:hasLordSkill("shichou") and player:getMark("xhate")>0 then
		for _,p in sgs.qlist(player:getAliveSiblings())do
			if p:getMark("hate_"..player:objectName())>0 and p:getMark("@hate_to")>0
			then defense = defense+p:getHp() break end
		end
	end

	--add
	for _, p in sgs.qlist(player:getAliveSiblings()) do
		if p:hasSkill("SixZhongyong") and player:getHandcardNum() < p:getHandcardNum() and beFriend(p, player) then
			defense = defense + (p:getHandcardNum() + p:getHp()) * 0.5
			break
		end
	end
	for _, p in sgs.qlist(player:getAliveSiblings()) do
		if p:hasSkill("y_yongjue") and player:getHandcardNum() < player:getHp() and beFriend(p, player) then
			defense = defense + (p:getHandcardNum() + p:getHp()) * 0.5
			break
		end
	end
	for _, p in sgs.qlist(player:getAliveSiblings()) do
		if p:hasSkill("keguiqinwang") and p:getPhase() == sgs.Player_NotActive and beFriend(p, player) then
			defense = defense + (p:getHandcardNum() + p:getHp()) * 0.5
			break
		end
	end
	

	
	drawData = global_room:getCurrent()
	if drawData then
		defense = defense+(player:aliveCount()-(player:getSeat()-drawData:getSeat())%player:aliveCount())/4
	end
	
	sgs.defense_cache[cache_key] = defense
	
	return defense
end

-- Optional aggregate timings for the existing large-room opening trace.
-- No card identities, scores or observer state are recorded.
local keep_profile = os and os.getenv and os.clock and os.getenv("QSAN_OPENING_MOVE_PROFILE")=="1"
	and {calls=0, setup=0, skip=0, health=0, enemies=0, value=0, sort=0, indexed=0, scans=0,
		friend_checks=0, he_reads=0, he_empty=0, he_cards=0, null_reads=0,
		rescue_walks=0, null_walks=0, null_seats=0, null_indexed=0, grouped=0, paired=0,
		friend_seats=0, friend_indexed=0, enemy_seats=0, enemy_indexed=0, plain_seats=0, plain_indexed=0,
		weak_calls=0, weak_lists=0, weak_filtered=0, weak_names=0}
local function keep_elapsed(profile, key, edge)
	local now=os.clock()
	profile[key]=profile[key]+now-edge
	return now
end

function SmartAI:assignKeep(start)
	local profile=keep_profile and (sgs.getMode=="50p" or sgs.getMode=="100p" or sgs.getMode=="1000p") and keep_profile
	local edge=profile and os.clock()
	if start then
		self.keepdata = {}
		for k,v in pairs(sgs.ai_keep_value)do
			self.keepdata[k] = v
		end
		for _,sk in ipairs(sgs.getPlayerSkillList(self.player))do
			local kv = sgs[sk:objectName().."_keep_value"]
			if kv then
				for k,v in pairs(kv)do
					self.keepdata[k] = v
				end
			end
		end
	end
	if sgs.turncount<=1 or #self.enemies<1 then self.keepdata.Jink = 4.2 end
	if self:getOverflow(nil,true)==1 then-- 特殊情况下还是要留闪，待补充...
		self.keepdata.Analeptic = (self.keepdata.Jink or 5.2)+0.1
	end
	if profile then edge=keep_elapsed(profile,"setup",edge) end
	if self:isWeak() then
		if self:hasSkills("buyi",self.friends) then
			self.keepdata.EquipCard = 7.9
			self.keepdata.TrickCard = 8
			self.keepdata.Peach = 10
		end
	else
		if self.player:getHandcardNum()>3 then
			for _,f in ipairs(self.friends_noself)do
				if profile then profile.friend_checks=profile.friend_checks+1 end
				if self:willSkipDrawPhase(f) or self:willSkipPlayPhase(f)
				then self.keepdata.Nullification = 5.5 break end
			end
		end
		if profile then edge=keep_elapsed(profile,"skip",edge) end
		--add
		if self:hasSkills("meizlzhuanchong",self.friends) then
			self.keepdata.Peach = 10
			self.keepdata.EquipCard = 7.9
		end
		if self.player:getHp()>getBestHp(self.player)
		or not self:isGoodTarget(self.player,self.friends)
		or self:needToLoseHp() then
			self.keepdata.Slash = 5
			self.keepdata.FireSlash = 5.1
			self.keepdata.ThunderSlash = 5.2
			self.keepdata.Jink = 4.5
		end
	end
	if profile then edge=keep_elapsed(profile,"health",edge) end
	for _,enemy in ipairs(self.enemies)do
		if enemy:hasSkill("nosqianxi",true)
		and enemy:distanceTo(self.player)==1
		then self.keepdata.Jink = 6 end
	end
	if profile then edge=keep_elapsed(profile,"enemies",edge) end
	self._keep_skill_eval_cache = {}
	self.keepValue = {}
	for _,c in sgs.qlist(self.player:getCards("he"))do
		self.keepValue[c:toString()] = self:getKeepValue(c,true)
	end
	if profile then edge=keep_elapsed(profile,"value",edge) end
	local kept, kept_count = {}, {}
	for i,h in ipairs(self:sortByKeepValue(self.player:getHandcards(),true))do
		if i>20 then break end
		self.keepValue[h:toString()] = self:getKeepValue(h,{list=kept,count=kept_count})
		table.insert(kept,h)
		local owner = self.room:getCardOwner(h:getEffectiveId()) or self.player
		local owner_name = owner:objectName()
		kept_count[owner_name] = kept_count[owner_name] or {}
		kept_count[owner_name][h:getClassName()] = (kept_count[owner_name][h:getClassName()] or 0)+1
		if h:isKindOf("Slash") then
			kept_count[owner_name].Slash = (kept_count[owner_name].Slash or 0)+1
		end
	end
	if profile then
		keep_elapsed(profile,"sort",edge)
		profile.calls=profile.calls+1
		if profile.calls==1 or profile.calls%25==0 then
			io.stdout:write(("OPENING_KEEP calls=%d setup=%.3f skip=%.3f health=%.3f enemies=%.3f value=%.3f sort=%.3f indexed=%d scans=%d\n")
				:format(profile.calls,profile.setup,profile.skip,profile.health,profile.enemies,profile.value,profile.sort,
					profile.indexed,profile.scans))
			-- Like the existing relation counters, he reads include all callers
			-- in this VM up to the sampling point, including observer queries.
			io.stdout:write(("OPENING_AI_QUERIES calls=%d friend_checks=%d he_reads=%d he_empty=%d he_cards=%d null_reads=%d\n")
				:format(profile.calls,profile.friend_checks,profile.he_reads,profile.he_empty,profile.he_cards,profile.null_reads))
			io.stdout:write(("OPENING_AI_LOOKUPS calls=%d rescue_walks=%d null_walks=%d null_seats=%d null_indexed=%d grouped=%d paired=%d\n")
				:format(profile.calls,profile.rescue_walks,profile.null_walks,profile.null_seats,
					profile.null_indexed,profile.grouped,profile.paired))
			io.stdout:write(("OPENING_AI_SEATS calls=%d friend_seats=%d friend_indexed=%d enemy_seats=%d enemy_indexed=%d plain_seats=%d plain_indexed=%d\n")
				:format(profile.calls,profile.friend_seats,profile.friend_indexed,profile.enemy_seats,profile.enemy_indexed,
					profile.plain_seats,profile.plain_indexed))
			io.stdout:write(("OPENING_AI_MARKS calls=%d weak_calls=%d weak_lists=%d weak_filtered=%d weak_names=%d\n")
				:format(profile.calls,profile.weak_calls,profile.weak_lists,profile.weak_filtered,profile.weak_names))
			io.stdout:flush()
		end
	end
end

function SmartAI:getKeepValue(card,kept)
	--if type(card)~="userdata" then return 0 end
	if kept==nil then
		return self.keepValue[card:toString()] or self.keepdata[card:getClassName()] or sgs.ai_keep_value[card:getClassName()] or 0
	end
	local id = card:getEffectiveId()
	local class = card:getClassName()
	local owner = self.room:getCardOwner(id) or self.player
	local x = self.keepdata[class] or sgs.ai_keep_value[class] or 0
	if type(kept)=="table" then
		x = self.keepValue[card:toString()] or x
		if kept.count then
			local owner_count = kept.count[owner:objectName()] or {}
			local dup = card:isKindOf("Slash") and (owner_count.Slash or 0) or (owner_count[class] or 0)
			x = x-1.1*dup
		else
			for _,kc in ipairs(kept)do
				if card:isKindOf("Slash") and isCard("Slash",kc,owner)
				or isCard(class,kc,owner) then x = x-1.1 end
			end
		end
		return x
	end
	for k,v in pairs(self.keepdata)do
		if v>x and isCard(k,card,owner)
		then x = v end
	end
	if self.room:getCardPlace(id)==sgs.Player_PlaceEquip then
		if self:loseEquipEffect(owner) or #self:poisonCards({card},owner)>0 then
			if card:isKindOf("OffensiveHorse") then x = x-9
			elseif card:isKindOf("Weapon") then x = x-8
			else x = x-7 end
		elseif self:needKongcheng() then x = x+5 end
		if card:isKindOf("Armor") then
			x = x+(self:isWeak() and 3.2 or 2.2)
			if self:needToThrowArmor() then x = x-7 end
		elseif card:isKindOf("Weapon") then x = x+(owner:getPhase()<=sgs.Player_Play and self:slashIsAvailable(nil,false) and 1.4 or 1.2)
		elseif card:isKindOf("WoodenOx") then x = x+(owner:getPile("wooden_ox"):length()*2.2)
		elseif card:isKindOf("DefensiveHorse") then x = x+(self:isWeak() and 2.3 or 1.9)
		elseif card:isKindOf("OffensiveHorse") then x = x+1.7
		else x = x+1.8 end
		return x+3
	end
	local owner_name = owner:objectName()
	self._keep_skill_eval_cache = self._keep_skill_eval_cache or {}
	self._keep_skill_eval_cache[owner_name] = self._keep_skill_eval_cache[owner_name] or {}
	local card_key = table.concat({
		card:getSuitString(),
		card:getNumberString(),
		card:getClassName(),
		card:objectName(),
		card:getColorString(),
		tostring(card:getType())
	},"|")
	local eval = self._keep_skill_eval_cache[owner_name][card_key]
	if not eval then
		local si,ni,ci,vs,vn,cvsum = 0,0,0,0,0,0
		for _,sk in sgs.qlist(owner:getVisibleSkillList(true))do
			class = sgs[sk:objectName().."_suit_value"]
			if class then
				class = class[card:getSuitString()]
				if type(class)=="number" then
					vs = vs+class
					si = si+1
				end
			end
			class = sgs[sk:objectName().."_number_value"]
			if class then
				class = class[card:getNumberString()]
				if type(class)=="number" then
					vn = vn+class
					ni = ni+1
				end
			end
			class = sgs.card_value[sk:objectName()]
			if class then
				local cv = class[card:getSuitString()]
				if type(cv)=="number" then cvsum = cvsum+cv end
				cv = class[card:getNumberString()]
				if type(cv)=="number" then cvsum = cvsum+cv end
				cv = class[card:getClassName()]
				if type(cv)=="number" then cvsum = cvsum+cv end
				cv = class[card:objectName()]
				if type(cv)=="number" then cvsum = cvsum+cv end
				cv = class[card:getColorString()]
				if type(cv)=="number" then cvsum = cvsum+cv end
				cv = class[card:getType()]
				if type(cv)=="number" then cvsum = cvsum+cv end
				ci = ci+1
			end
		end
		eval = {
			ci = ci,
			cvsum = cvsum,
			suit_add = si>0 and (vs/si) or 0,
			number_add = ni>0 and (vn/ni) or 0
		}
		self._keep_skill_eval_cache[owner_name][card_key] = eval
	end
	if eval.ci>0 then x = (x+eval.cvsum)/eval.ci end
	x = x+eval.suit_add+eval.number_add

	if card:isKindOf("Slash") then
		if card:isKindOf("NatureSlash") then x = x+0.03 end
		if card:isRed() then
			if owner:hasSkill("jiang") then x = x+0.04 end
			if card:getSuit()==sgs.Card_Heart and owner:hasSkills("wushen|olwushen") then x = x+0.03 end
			x = x+0.02
		end
		if id>=0 and sgs.Sanguosha:getEngineCard(id):isKindOf("Analeptic")
		and owner:hasSkills("jinjiu|mobilejinjiu") then x = x-0.02 end
	end
	class = owner:getPileName(id)
	if class=="wooden_ox" or class:contains("&")
	then x = x-0.1 end
	class = {}
	for i,s in ipairs({"club","spade","diamond","heart","no_suit"})do
		class[s] = i
	end
	x = x+(class[card:getSuitString()] or 6)/100
	return x+card:getNumber()/100
end

function SmartAI:getUseValue(card)
	--if type(card)~="userdata" then return 0 end
	local stack_overflow = false
	if self.player:hasFlag("stack_overflow_UseValue") then--add useless
		stack_overflow = true
		self.room:setPlayerFlag(self.player, "-stack_overflow_UseValue")
		return sgs.ai_use_value[card:getClassName()]
	else
		self.room:setPlayerFlag(self.player, "stack_overflow_UseValue")
	end
	local v = sgs.ai_use_value[card:getClassName()] or 0
	if card:isKindOf("ActiveSkillCard") then
		v = sgs.ai_use_value[card:getSkillName()]
			or sgs.ai_use_value[card:getSourceSkillName()] or v
	elseif card:isKindOf("LuaSkillCard")
	then v = sgs.ai_use_value[card:objectName()] or v
	elseif card:isKindOf("EquipCard") then
		if self.player:hasEquip(card) then
			if #self:poisonCards({card})>0 then v = 0
			elseif card:isKindOf("OffensiveHorse")
			and self.player:getAttackRange()>2 then v = v+2.5
			elseif card:isKindOf("DefensiveHorse")
			and self.player:hasArmorEffect("EightDiagram")
			then v = v+2.5 else v = v+3 end
		else
			if self:loseEquipEffect() then v = v+10
			elseif not self:getSameEquip(card) then v = v+2.7 end
			if card:isKindOf("Weapon")
			and table.contains(self.toUse,card)
			then v = v+2 end
		end
		if card:isKindOf("EightDiagram")
		and self.role=="loyalist" and self.player:getKingdom()=="wei"
		and getLord(self.player) and getLord(self.player):hasLordSkill("hujia")
		and not self.player:hasSkill("bazhen") then v = v+4 end
	elseif card:isKindOf("BasicCard") then
		if card:isKindOf("Slash") then
			if self.player:hasFlag("TianyiSuccess")
			or self.player:hasFlag("JiangchiInvoke")
			then v = 8.7 end
			if self.player:getPhase()==sgs.Player_Play
			and #self.enemies>0 and card:isAvailable(self.player)
			and (not stack_overflow and self:getCardsNum("Slash")==1) --add
			then v = v+5 end
			if self:hasCrossbowEffect()
			then v = v+4 end
		elseif card:isKindOf("Jink") then
			if not stack_overflow and self:getCardsNum("Jink")>1 --add
			then v = v-6 end
		elseif card:isKindOf("Peach")
		and self.player:isWounded()
		then v = v+6 end
	elseif card:isKindOf("TrickCard") then
		if card:isKindOf("Duel") and not stack_overflow then v = v+self:getCardsNum("Slash")*2 --add
		elseif card:isKindOf("Collateral") and self.player:getWeapon()
		and not self:loseEquipEffect() then v = 2 end
	end
	if self.player:isLastHandCard(card)
	and self.player:hasSkills(sgs.need_kongcheng)
	then v = v+9 end
	if self.player:getPhase()<=sgs.Player_Play then
		self.useValue = true
		v = self:adjustUsePriority(card,v)
		self.useValue = false
	end
	self.room:setPlayerFlag(self.player, "-stack_overflow_UseValue")
	return v
end

function SmartAI:getUsePriority(card)
	--if type(card)~="userdata" then return 0 end
	local upv = sgs.ai_use_priority[card:getClassName()] or 0
	if card:isKindOf("EquipCard") then
		if self:getSameEquip(card) then
		elseif card:isKindOf("Weapon") then upv = upv+2
		elseif card:isKindOf("Armor") then upv = upv+2.2
		elseif card:isKindOf("DefensiveHorse") then upv = upv+2.8
		elseif card:isKindOf("OffensiveHorse") then upv = upv+2.5 end
		if self:loseEquipEffect() then upv = upv+6 end
	elseif card:getTypeId()<1 then
		if card:isKindOf("ActiveSkillCard") then
			upv = sgs.ai_use_priority[card:getSkillName()]
				or sgs.ai_use_priority[card:getSourceSkillName()] or upv
		elseif card:isKindOf("LuaSkillCard")
		then upv = sgs.ai_use_priority[card:objectName()] or upv end
		return upv
	end
	return self:adjustUsePriority(card,upv)
end

local function aiCardKey(card)
	local key = card:toString()
	if card:isKindOf("ActiveSkillCard") then
		key = key.."|"..aiSkillKey(card:getSkillName(),card:getSkillInstanceId())
	end
	return key
end

function SmartAI:adjustUsePriority(card,v)
	local suits_value,suits = false,{"club","spade","diamond","heart"}
	for _,s in ipairs(sgs.getPlayerSkillList(self.player))do
		local cb = sgs.ai_card_priority[s:objectName()]
		if type(cb)=="table" then
			cb = cb[card:getSuitString()]
			if type(cb)=="number" then v = v+cb end
			cb = cb[card:getNumberString()]
			if type(cb)=="number" then v = v+cb end
			cb = cb[card:getClassName()]
			if type(cb)=="number" then v = v+cb end
			cb = cb[card:objectName()]
			if type(cb)=="number" then v = v+cb end
			cb = cb[card:getColorString()]
			if type(cb)=="number" then v = v+cb end
			cb = cb[card:getSkillName()]
			if type(cb)=="number" then v = v+cb end
		elseif type(cb)=="function" then
			cb = cb(self,card,v)
			if type(cb)=="number" then v = v+cb end
		end
		if suits_value then continue end
		cb = sgs.ai_suit_priority[s]
		if type(cb)=="function" then
			suits_value = true
			suits = cb(self,card):split("|")
		elseif type(cb)=="string" then
			suits_value = true
			suits = cb:split("|")
		end
	end
	table.insert(suits,"no_suit")
	suits_value = self.player:getPileName(card:getEffectiveId())
	if suits_value=="wooden_ox" or suits_value:startsWith("&") then v = v+0.2 end
	if card:targetFixed() then
		if card:getTypeId()<2 then
			suits_value = sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_Residue,self.player,card,self.player);
			if suits_value~=0 then v = v-math.min(suits_value*0.1,1) end
		end
	elseif card:isDamageCard() then
		for _,p in ipairs(self.enemies)do
			suits_value = sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_Residue,self.player,card,p);
			if suits_value~=0 then v = v-math.min(suits_value*0.1,1) end
		end
	end
	if card:isVirtualCard() then v = v-card:subcardsLength()*0.15 end
	suits_value = {}
	for i,suit in ipairs(suits)do
		suits_value[suit] = -i
	end
	v = v+(suits_value[card:getSuitString()] or 0)/100


	--add
	for _, p in sgs.list(self.room:findPlayersBySkillName("s_newtype")) do
		if self.player:getMark("s_newtype"..p:objectName().."-Clear") > 0 then
			local c = p:property("s_newtype"):toString()
			local patterns = generateAllCardObjectNameTablePatterns()
			local pattern = patterns[p:getMark("s_newtypepos")]
			if card:objectName() == pattern then
				return v+10
			end
		end
	end
	return v+(13-card:getNumber())/100
end

function SmartAI:getDynamicUsePriority(card)
	--if type(card)~="userdata" then return 0 end
	if card:hasFlag("AIGlobal_KillOff") then return 15
	elseif card:isKindOf("DelayedTrick") and #card:getSkillName()>0
	then return (sgs.ai_use_priority[card:getClassName()] or 0.1)-0.1
	end
	local value = self:getUsePriority(card)
	if card:isKindOf("Weapon") and #self.enemies>0
	and self.player:getPhase()<=sgs.Player_Play then
		local vw,inAttackRange = self:evaluateWeapon(card)
		if inAttackRange then value = value+0.5 end
		value = value+vw/10
	elseif card:isKindOf("AmazingGrace") then
		local dv = 10
		for _,p in sgs.qlist(self.room:getOtherPlayers(self.player))do
			dv = dv-1
			if self:isEnemy(p) then dv = dv-((p:getHandcardNum()+p:getHp())/p:getHp())*dv
			else dv = dv+((p:getHandcardNum()+p:getHp())/p:getHp())*dv end
		end
		value = value+dv
	elseif card:isKindOf("Duel") then
		if self.player:getHp() <= 1 and self:getCardsNum("Slash") == 0 then
            value = value - 3.0
        else
			if self:hasCrossbowEffect() and self:getCardsNum("Slash") > 0 then
				value = sgs.ai_use_priority.Slash + 0.5 
			end
		end
	end
	return value
end

function SmartAI:cardNeed(card)
	--if type(card)~="userdata" then return 0 end
	local value = self:getUseValue(card)
	if isCard("Peach",card,self.player) then
		if self:isWeak(self.friends) then value = value+4 end
		if (self.player:getHp()<3 or self.player:getLostHp()>1)
		or self.player:hasSkills("kurou|benghuai") then value = value+6 end
	end
	if card:getTypeId()>1 and self:hasSkills("buyi",self.friends) then
		if (self.player:getHp()<3 or self.player:getLostHp()>1 and self:isWeak())
		or self.player:hasSkills("kurou|benghuai") then value = value+5 end
	end
	if card:isKindOf("EquipCard") and self:hasSkills("meizlzhuanchong",self.friends) then
		if (self.player:getHp()<3 or self.player:getLostHp()>1 and self:isWeak())
		or self.player:hasSkills("kurou|benghuai") then value = value+5 end
	end
	local i = 1
	for _,askill in sgs.qlist(self.player:getVisibleSkillList(true))do
		local v = sgs[askill:objectName().."_keep_value"]
		if type(v)=="table" then
			v = v[card:getClassName()]
			if type(v)=="number" then
				value = value+v/i
				i = i+1
			end
		end
		v = sgs[askill:objectName().."_suit_value"]
		if type(v)=="table" then
			v = v[card:getSuitString()]
			if type(v)=="number" then
				value = value+v/i
				i = i+1
			end
		end
	end
	if card:getTypeId()<3 then
		value = value-(self:getCardsNum(card:getClassName())/4)*value
		if sgs.ai_poison_card[card:objectName()] then value = value-10 end
	end
	if self:isWeak() and isCard("Jink,Analeptic",card,self.player) then value = value+5
	elseif isCard("Slash",card,self.player) and (self:getCardsNum("Crossbow")>0 or self:hasCrossbowEffect()) then value = value+3
	elseif card:isKindOf("Crossbow") then
		if self.player:hasSkills("luoshen|yongsi|kurou|keji|wusheng|tenyearwusheng|wushen|olwushen|chixin")
		then value = value+self:getCardsNum("Slash")*2 end
	elseif card:isKindOf("Axe") then
		if self.player:hasSkills("luoyi|jiushi|jiuchi|pojun")
		then value = value+5 end
	elseif card:isKindOf("Nullification")
	and self:getCardsNum("Nullification")<2 then
		for _,friend in ipairs(self.friends)do
			if self:willSkipPlayPhase(friend)
			or self:willSkipDrawPhase(friend)
			or friend:getJudgingArea():length()>0
			then value = value+5 break end
		end
	end
	return value
end

sgs.ai_compare_funcs = {
	value = function(a,b)
		return sgs.getValue(a)<sgs.getValue(b)
	end,
	chaofeng = function(a,b)
		return sgs.getDefense(a)<sgs.getDefense(b)
	end,
	threat = function(a,b)
		local d1 = a:getHandcardNum()
		for _,p in sgs.qlist(a:getAliveSiblings())do
			if a:canSlash(p) then d1 = d1+10/sgs.getDefense(p) end
		end
		local d2 = b:getHandcardNum()
		for _,p in sgs.qlist(b:getAliveSiblings())do
			if b:canSlash(p) then d2 = d2+10/sgs.getDefense(p) end
		end
		return d1>d2
	end
}

function SmartAI:sort(players,key,anti)
	players = sgs.QList2Table(players)
	if #players<2 then return players end
	if os.time()-sgs.sort_time>1 then
		for _,p in ipairs(players)do
			sgs.defense[p:objectName()] = sgs.getDefense(p,true)
		end
		sgs.sort_time = os.time()
	end
	local func = function(a)
		return self:getDefenseSlash(a)
	end
	if key=="hp" then
		func = function(a)
			return a:getHp()+a:getHujia()
		end
	elseif key=="HP" then
		func = function(a)
			return a:getHp()
		end
	elseif key=="handcard" then
		func = function(a)
			return a:getHandcardNum()
		end
	elseif key=="card" then
		func = function(a)
			return a:getCardCount()
		end
	elseif key=="handcard_defense" then
		func = function(a)
			return a:getHandcardNum()+self:getDefenseSlash(a)
		end
	elseif key=="equip" then
		func = function(a)
			return a:getEquips():length()
		end
	elseif key=="maxhp" then
		func = function(a)
			return a:getMaxHp()
		end
	elseif key=="maxcards" then
		func = function(a)
			return a:getMaxCards()
		end
	elseif key=="skill" then
		func = function(a)
			return a:getVisibleSkillList():length()
		end
	elseif key=="chaofeng" then
		table.sort(players,sgs.ai_compare_funcs.chaofeng)
		if anti then players = sgs.reverse(players) end
		return players
	end
	local bcv = {}
	for _,p in ipairs(players)do
		bcv[p:objectName()] = func(p) or 0
	end
	local function compare_func(a,b)
		local va = bcv[a:objectName()]
		local vb = bcv[b:objectName()]
		if va==vb then
			return sgs.ai_compare_funcs.chaofeng(a,b)
		end
		if anti then return va>vb end
		return va<vb
	end
	table.sort(players,compare_func)
	return players
end

function SmartAI:sortByKeepValue(cards,inverse,flags)
	cards = sgs.QList2Table(cards)
	if flags=="j" then
		for i=#cards,1,-1 do
			if self.player:isJilei(cards[i]) then table.remove(cards,i) end
		end
	end
	if #cards<2 then return cards end
	
	-- 检查是否有依赖明置牌的技能
	local has_display_skills = hasDisplaySkills(self.player)
	local display_cards = getDisplayCards(self.player, self.player)
	local display_ids = {}
	for _, dc in ipairs(display_cards) do
		display_ids[dc:getEffectiveId()] = true
	end
	
	for _,c in ipairs(cards)do
		local v = self:getKeepValue(c)
		if table.contains(self.toUse,c) then v = v+2 end
		if self.player:isLocked(c) then v = v/2 end
		
		-- 明置牌的价值调整
		local card_id = c:getEffectiveId()
		if display_ids[card_id] then
			if has_display_skills then
				-- 有使用明置牌的技能：提高明置牌的保留价值（避免弃置/使用）
				v = v + 1.5
			else
				-- 没有使用明置牌的技能：降低明置牌的保留价值（优先弃置/使用以避免泄露信息）
				v = v - 1.5
			end
		end
		
		self.keepValue[c:toString()] = v
	end
	local function compare_func(a,b)
		if inverse then return self:getKeepValue(a)>self:getKeepValue(b) end
		return self:getKeepValue(a)<self:getKeepValue(b)
	end
	table.sort(cards,compare_func)
	return cards
end

function SmartAI:sortByUseValue(cards,inverse,flags)
	cards = sgs.QList2Table(cards)
	if flags=="j" then
		for i=#cards,1,-1 do
			if self.player:isJilei(cards[i]) then table.remove(cards,i) end
		end
	end
	if #cards<2 then return cards end
	
	-- 检查是否有依赖明置牌的技能
	local has_display_skills = hasDisplaySkills(self.player)
	local display_cards = getDisplayCards(self.player, self.player)
	local display_ids = {}
	for _, dc in ipairs(display_cards) do
		display_ids[dc:getEffectiveId()] = true
	end
	
	local bcv = {}
	for _,c in ipairs(cards)do
		local value = self:getUseValue(c) or 0
		
		-- 明置牌的使用优先级调整
		local card_id = c:getEffectiveId()
		if display_ids[card_id] then
			if has_display_skills then
				-- 有使用明置牌的技能：降低明置牌的使用价值（保留用于技能）
				value = value - 2
			else
				-- 没有使用明置牌的技能：提高明置牌的使用价值（优先使用以避免泄露信息）
				value = value + 2
			end
		end
		
		bcv[aiCardKey(c)] = value
	end
	local function compare_func(a,b)
		if inverse then return bcv[aiCardKey(a)]<bcv[aiCardKey(b)] end
		return bcv[aiCardKey(a)]>bcv[aiCardKey(b)]
	end
	table.sort(cards,compare_func)
	return cards
end

function applyRandomPrioritySort(self, cards, inverse, flags, priority_func_name)
	cards = sgs.QList2Table(cards)
    
    if flags == "j" then
        for i = #cards, 1, -1 do
            if self.player:isJilei(cards[i]) then table.remove(cards, i) end
		end
	end
    
    if #cards < 2 then return cards end
    
	local bcv = {}
    local randomness = sgs.ai_card_randomness or 0
    
    for _, c in ipairs(cards) do
        -- 動態呼叫對應的優先級獲取函數 (getDynamicUsePriority 或 getUsePriority)
        local base_priority = self[priority_func_name](self, c) or 0
		local random_offset = 0
        
		if randomness > 0 then
            -- 使用 EquipCard 涵蓋所有裝備(武器、防具、馬匹、寶物)
            if not (c:isKindOf("Analeptic") or c:isKindOf("EquipCard")) then
                -- 擴大一般卡牌的擾動半徑，確保能跨越優先級差值
                random_offset = (math.random() - 0.5) * 1.2 * randomness
			else
                -- 關鍵卡牌保持極小擾動
				random_offset = (math.random() - 0.5) * 0.2 * randomness
			end
		end
        
		bcv[aiCardKey(c)] = base_priority + random_offset
	end
    
    local function compare_func(a, b)
        if inverse then 
            return bcv[aiCardKey(a)] < bcv[aiCardKey(b)] 
        end
        return bcv[aiCardKey(a)] > bcv[aiCardKey(b)]
	end
    
    table.sort(cards, compare_func)
	return cards
end

function SmartAI:sortByDynamicUsePriority(cards, inverse, flags)
    return applyRandomPrioritySort(self, cards, inverse, flags, "getDynamicUsePriority")
end

function SmartAI:sortByUsePriority(cards, inverse, flags)
    return applyRandomPrioritySort(self, cards, inverse, flags, "getUsePriority")
end

function SmartAI:sortByCardNeed(cards,inverse,flags)
	cards = sgs.QList2Table(cards)
	if flags=="j" then
		for i=#cards,1,-1 do
			if self.player:isJilei(cards[i]) then table.remove(cards,i) end
		end
	end
	if #cards<2 then return cards end
	local bcv = {}
	for _,c in ipairs(cards)do
		bcv[aiCardKey(c)] = self:cardNeed(c) or 0
	end
	local function compare_func(a,b)
		if inverse then return bcv[aiCardKey(a)]>bcv[aiCardKey(b)] end
		return bcv[aiCardKey(a)]<bcv[aiCardKey(b)]
	end
	table.sort(cards,compare_func)
	return cards
end

function SmartAI:getPriorTarget()
	if #self.enemies<1 then return end
	self:sort(self.enemies)
	return self.enemies[1]
end

function SmartAI:compareRoleEvaluation(player,first,second)
	if player:getRole()=="lord" then return "loyalist" end
	if isRolePredictable() then return player:getRole() end
	if (first=="renegade" or second=="renegade") and sgs.ai_role[player:objectName()]=="renegade" then return "renegade" end
	if sgs.ai_role[player:objectName()]==second then return second end
	if sgs.ai_role[player:objectName()]==first then return first end
	return "neutral"
end

function isRolePredictable(classical)
	-- 50p is experimental; hidden-role AI is O(n^2+)/soak-unfinishable.
	-- Use known-role friend/enemy (same path as 1v1 / non-identity modes).
	if sgs.getMode=="50p" then return true end
	local alive = 0
	if sgs.playerRoles then
		alive = (sgs.playerRoles.lord or 0)+(sgs.playerRoles.loyalist or 0)
			+(sgs.playerRoles.rebel or 0)+(sgs.playerRoles.renegade or 0)
	end
	if alive > 16 then return true end
	return sgs.getMode=="02p" or string.sub(sgs.getMode,3,3)~="p"
	or not classical and sgs.GetConfig("RolePredictable",false)
end

function outputRoleValues(p,level)
	global_room:writeToConsole(p:getLogName().." "..level..
	" "..sgs.Sanguosha:translate(sgs.ai_role[p:objectName()])..
	" 忠值:"..sgs.roleValue[p:objectName()].loyalist..
	" 内值:"..sgs.roleValue[p:objectName()].renegade..
	" "..sgs.Sanguosha:translate(sgs.gameProcess())..
	","..string.format("%3.3f",sgs.gameProcess(true)))
end

function sgs.updateIntention(from,to,level,defer_refresh)
	if from==nil or to==nil then return end
	if sgs.ai_doNotUpdateIntenion then level = 0 end
	sgs.ai_doNotUpdateIntenion = nil
	if from:objectName()==to:objectName() then return end
	level = level+to:getMark("Intention"..from:objectName())
	to:setMark("Intention"..from:objectName(),0)
	level = level*math.random(0.3,0.5)
	if from:getRole()=="lord" then
		if level>0 and sgs.ai_role[to:objectName()]~="rebel" and math.random()<0.2
		and AIChat(to) and sgs.roleValue[to:objectName()].loyalist>-level/2 then
			local intention = {
				"。。。。。。",
				"我特么....",
				"<#"..math.random(1,56).."#>",
				"<#"..math.random(1,56).."#>",
				"<#44#>",
				"小心我跳反！"
			}
			if from:getPhase()<=sgs.Player_Play then
				table.insert(intention,"不要乱来啊")
				table.insert(intention,"主公别乱打啊")
				table.insert(intention,"盲狙轻点....")
			end
			if level>22 then
				table.insert(intention,"<#20#>")
				table.insert(intention,"主公你这样就不好了")
				table.insert(intention,"你乱来，就不要怪我乱来了")
				to:setMark("revenge"..from:objectName(),level/3)
			end
			to:speak(intention[math.random(1,#intention)])
		end
	else
		if sgs.ai_role[to:objectName()]=="neutral" then
			if level>0 and AIChat(to) then
				if sgs.ai_role[to:objectName()]==sgs.ai_role[from:objectName()] then
					if math.random()<0.3 then
				local intention = {
					"嗯？",
					"。。。。",
					"<#"..math.random(1,56).."#>",
					"<#"..math.random(1,56).."#>",
					"<#12#>",
					"我记下了"
				}
				if from:getPhase()<=sgs.Player_Play then
					table.insert(intention,"警告你")
					table.insert(intention,"喂喂喂！")
					table.insert(intention,"我特么....")
				end
				if level>22 then
					table.insert(intention,"你等着！")
					table.insert(intention,"乱来是吧")
					table.insert(intention,"找茬是吧")
					table.insert(intention,"<#19#>")
							to:setMark("revenge"..from:objectName(),level/2)
				end
				to:speak(intention[math.random(1,#intention)])
					end
				elseif math.random()<0.2 then
				local intention = {
					"看好身份",
					"<#"..math.random(1,56).."#>",
					"<#"..math.random(1,56).."#>",
					"<#6#>",
					"<#44#>",
					"。。。。"
				}
				if from:getPhase()<=sgs.Player_Play then
					table.insert(intention,"点读机是吧")
					table.insert(intention,"我招你惹你了....")
					table.insert(intention,"我特么....")
				end
				if level>22 then
					table.insert(intention,"你等着！")
					table.insert(intention,"你歌姬吧")
					table.insert(intention,"*****")
					table.insert(intention,"<#7#>")
					table.insert(intention,"<#15#>")
						to:setMark("revenge"..from:objectName(),level/2)
				end
				to:speak(intention[math.random(1,#intention)])
			end
			end
		elseif sgs.ai_role[to:objectName()]=="rebel" then
			sgs.roleValue[from:objectName()].loyalist = sgs.roleValue[from:objectName()].loyalist+level
			if sgs.playerRoles.renegade>0 and (sgs.ai_role[from:objectName()]~="loyalist" and level>0 or sgs.ai_role[from:objectName()]~="rebel" and level<0)
			then sgs.roleValue[from:objectName()].renegade = sgs.roleValue[from:objectName()].renegade+math.abs(level) end
			sgs._intentionNeedsRefresh = true
		else
			if to:getRole()~="lord" and (sgs.UnknownRebel or sgs.roleValue[from:objectName()].renegade>0 and not sgs.explicit_renegade) then
			elseif sgs.playerRoles.rebel+sgs.playerRoles.renegade>0 then sgs.roleValue[from:objectName()].loyalist = sgs.roleValue[from:objectName()].loyalist-level end
			if sgs.playerRoles.renegade>0 then
				if sgs.UnknownRebel and level>0 and sgs.playerRoles.loyalist>0 then --反装忠
				elseif to:getRole()~="lord" and not sgs.explicit_renegade
				and sgs.playerRoles.rebel<1 and sgs.playerRoles.loyalist>0
				then -- 进入主忠内,但此时没人跳过内，则忠臣之间相互攻击，不更新内奸值
				elseif sgs.ai_role[from:objectName()]~="rebel" and level>0 or sgs.ai_role[from:objectName()]~="loyalist" and level<0 then
					sgs.roleValue[from:objectName()].renegade = sgs.roleValue[from:objectName()].renegade+math.abs(level)
				end
			end
			sgs._intentionNeedsRefresh = true
		end
		-- Only rebuild friend/enemy lists when roleValue actually changed.
		-- Neutral-chat path used to pay full O(n^2)/O(n^3) for nothing.
		if not defer_refresh and sgs._intentionNeedsRefresh then
			sgs.refreshAIsAfterIntention(from,level)
		end
	end
end

-- Rebuild friend/enemy lists after roleValue changes.
-- At large n, refreshing every AI is O(n^2) per intention and dominates 50p.
-- Shared ai_role/roleValue are updated once; only the acting AI rebuilds now.
-- Other AIs refresh on their own next updatePlayers (turn / skill activate).
function sgs.refreshAIsAfterIntention(from,level)
	sgs._intentionNeedsRefresh = nil
	if sgs.qlist_cache then
		sgs.qlist_cache["global_alive_players"] = nil
	end
	local alive_players = sgs.getCachedAlivePlayers()
	local n = #alive_players
	if n > 16 then
		evaluateAlivePlayersRole()
		sgs.gameProcess(true,true)
		if from then
			local ai = sgs.ais[from:objectName()]
			if ai then ai:updatePlayers(false) end
		end
	else
		for i,p in ipairs(alive_players)do
			local ai = sgs.ais[p:objectName()]
			if ai then ai:updatePlayers(i==1) end
		end
	end
	-- Role dumps are multi-MB/hour at 50p and call gameProcess for display only.
	if from ~= nil and level ~= nil and (n <= 16
		or (os and os.getenv and (os.getenv("QSAN_AI_ROLE_DEBUG") or "") ~= "")) then
		outputRoleValues(from,level)
	end
end

function sgs.updateIntentions(from,tos,intention)
	-- Batch roleValue deltas, then ONE all-AI refresh (AOE at 50p).
	for _,to in sgs.list(tos)do
		sgs.updateIntention(from,to,intention,true)
	end
	if sgs._intentionNeedsRefresh then
		sgs.refreshAIsAfterIntention(from,intention)
	end
end

function sgs.isLordHealthy()
	-- Performance: Use cached alive players
	local alive_players = sgs.getCachedAlivePlayers()
	for _,p in ipairs(alive_players)do
		if p:getRole()=="lord" then
			local lord_hp = p:getHp()
			if lord_hp>4 and p:hasSkill("benghuai") then lord_hp = 4 end
			return lord_hp>3 or lord_hp>2 and sgs.getDefense(p)>3
end
	end
	return true
end

function sgs.isLordInDanger()
	-- Performance: Use cached alive players
	local alive_players = sgs.getCachedAlivePlayers()
	for _,p in ipairs(alive_players)do
		if p:getRole()=="lord" then
			local lord_hp = p:getHp()
			if lord_hp>4 and p:hasSkill("benghuai")
	then lord_hp = 4 end
	return lord_hp<3
end
	end
	return false
end

function sgs.getLordHealthLevel()
	local alive_players = sgs.getCachedAlivePlayers()
	for _,p in ipairs(alive_players)do
		if p:getRole()=="lord" then
			local lord_hp = p:getHp()
			if lord_hp>4 and p:hasSkill("benghuai") then lord_hp = 4 end
			if lord_hp <= 1 then return 0
			elseif lord_hp == 2 then return 1
			elseif lord_hp == 3 then return 2
			else return 3 end
		end
	end
	return 3
end

function sgs.gameProcess(arg,update)
	if not update then
		if arg then
			if sgs.ai_gameProcess_arg then return sgs.ai_gameProcess_arg end
		elseif sgs.ai_gameProcess then return sgs.ai_gameProcess end
	end
	if sgs.playerRoles.rebel<1 and sgs.playerRoles.loyalist>0 then
		if arg then sgs.ai_gameProcess_arg = 99 return 99
		else sgs.ai_gameProcess = "loyalist" return "loyalist" end
	elseif sgs.playerRoles.loyalist<1 and sgs.playerRoles.rebel>1 then
		if arg then sgs.ai_gameProcess_arg = -99 return -99
		else sgs.ai_gameProcess = "rebel" return "rebel" end
	end
	local diff = (sgs.playerRoles.loyalist+1-sgs.playerRoles.rebel)*3
	-- Performance: Use cached alive players
	local alive_players = sgs.getCachedAlivePlayers()
	for _,ap in ipairs(alive_players)do
		local role = sgs.ai_role[ap:objectName()]--ap:getRole()
		local hp = ap:getHp()
		if hp>4 and ap:hasSkill("benghuai") then hp = 4 end
		if role=="rebel" then
			local lord = global_room:getLord()
			diff = diff-hp+math.max(sgs.getDefense(ap)-hp*2,0)*0.5
			if lord and ap:inMyAttackRange(lord) then diff = diff-0.4 end
		elseif role=="loyalist" or role=="lord" then
			diff = diff+hp+math.max(sgs.getDefense(ap)-hp*2,0)*0.5
		end
	end
	sgs.ai_gameProcess_arg = diff
	local process = "neutral"
	if diff>=4 then
		if sgs.isLordHealthy() then process = "loyalist"
		else process = "dilemma" end
	elseif diff>=2 then
		if sgs.isLordHealthy() then process = "loyalish"
		elseif sgs.isLordInDanger() then process = "dilemma"
		else process = "rebelish" end
	elseif diff<=-4 then process = "rebel"
	elseif diff<=-2 then
		if sgs.isLordHealthy() then process = "rebelish"
		else process = "rebel" end
	elseif not sgs.isLordHealthy() then process = "rebelish" end
	sgs.ai_gameProcess = process
	return arg and diff or process
end

function SmartAI:objectiveLevel(to)
	--if type(to)~="userdata" then return 0 end
	if to:objectName()==self.player:objectName() then return -3 end
	local players = self.room:getAlivePlayers()
	players:removeOne(self.player)
	if players:length()<2 then
		if self.role~="renegade" and sgs.ai_role[to:objectName()]==sgs.ai_role[self.player:objectName()]
		then return -1 else return 5 end
	elseif self.player:getMark("revenge"..to:objectName())>0 then--报复仇恨
		self.player:removeMark("revenge"..to:objectName())
		return 3
	elseif isRolePredictable(true) then--明身份
		to = BeMan(self.room,to)
		if self.lua_ai:isFriend(to) then return -2
		elseif self.lua_ai:isEnemy(to) then return 5
		elseif self.lua_ai:relationTo(to)==sgs.AI_Neutrality
		and self.lua_ai:getEnemies():isEmpty() then return 4 end
	elseif self.player:getMark("roleRobot")>0 then--添加点随机仇恨
		self.player:removeMark("roleRobot")
		if sgs.ai_role[to:objectName()]==sgs.ai_role[self.player:objectName()]
		then return 4-to:getHp() end
	end
	-- Keep the original roster snapshot, but only convert it when the role
	-- evaluation continues past the common predictable-role early returns.
	players = sgs.QList2Table(players)
	-- Use cached gameProcess. Forcing update=true here made every
	-- objectiveLevel recompute defense for all alive players. updateIntention
	-- refreshes all AIs via updatePlayers, so that was O(n^3) per intention
	-- (lethal at 50p: ~10 turns/hour). Callers that need a fresh process
	-- already call sgs.gameProcess(true,true) / updatePlayers(true).
	local process = sgs.gameProcess()
	if self.role=="renegade" then
		if to:getRole()=="lord" and sgs.getMode~="couple" and to:hasFlag("Global_Dying")
		and not sgs.GetConfig("EnableHegemony",false) then return -2  end
		local lord = self.room:getLord()
		local lord_hp = lord and lord:getHp() or 4
		local lord_max_hp = lord and lord:getMaxHp() or 4
		local lord_lost_hp = lord_max_hp - lord_hp
		if sgs.playerRoles.loyalist<1 or sgs.playerRoles.rebel<1 then
			if sgs.playerRoles.rebel>0 then
				if sgs.playerRoles.rebel>1 then
					if to:getRole()=="lord" then return -2
					elseif sgs.ai_role[to:objectName()]=="rebel" then return 5 end
					return 0
				elseif sgs.playerRoles.renegade>1 then
					if to:getRole()=="lord" then return 0
					elseif sgs.ai_role[to:objectName()]=="renegade" then return 3 end
				else
					if process=="loyalist" then
						if to:getRole()=="lord" then
							return sgs.isLordHealthy() and 1 or -1
						elseif sgs.ai_role[to:objectName()]=="rebel" then return 0 end
					elseif process:contains("rebel") then
						if sgs.ai_role[to:objectName()]~="rebel" then return -1 end
					elseif to:getRole()=="lord" then return 0 end
				end
			elseif sgs.playerRoles.loyalist>0 then
				if sgs.explicit_renegade and sgs.playerRoles.renegade>1
				and sgs.ai_role[self.player:objectName()]~="renegade"
				then return sgs.ai_role[to:objectName()]~="loyalist" and 5 or -1 end
				if to:getRole()=="lord" then
					if not sgs.explicit_renegade and sgs.roleValue[self.player:objectName()].renegade<30
					or not sgs.isLordHealthy() then return 0 else return 1 end
				elseif sgs.ai_role[to:objectName()]=="renegade" and sgs.playerRoles.renegade>1
				then return 3 end
			else
				if to:getRole()=="lord" then
					if sgs.isLordInDanger() then return 0
					elseif not sgs.isLordHealthy() then return 3 end
				elseif sgs.isLordHealthy() then return 3 end
				process = sgs.getDefense(to)
				return sgs.getDefense(self.player)<process and process or 0
			end
			return 5
		end
		if to:getRole()=="lord" then
			if lord_hp <= 1 then return -3
			elseif sgs.isLordInDanger() then return -2
			elseif lord_lost_hp >= 2 then
				if process:match("rebel") then return -2 else return -1 end
			elseif lord_lost_hp == 1 then
				if process:match("rebel") then return -1 else return 0 end
			else
				if sgs.isLordHealthy() then
					if process=="loyalist" or process=="loyalish" then return 1 end
				end
				return 0
			end
		end
		if target_role=="renegade" and sgs.playerRoles.renegade>1 then
			return 2
		end
		local rebel_hostility = 3
		local loyalist_hostility = 3
		if process=="rebel" then
			rebel_hostility = 5
			loyalist_hostility = 1
		elseif process=="rebelish" then
			rebel_hostility = 4
			loyalist_hostility = 2
		elseif process=="loyalist" then
			rebel_hostility = 1
			loyalist_hostility = 5
		elseif process=="loyalish" then
			rebel_hostility = 2
			loyalist_hostility = 4
		elseif process=="dilemma" then
			rebel_hostility = 5
			loyalist_hostility = 0
		else
			local power_diff = sgs.playerRoles.loyalist - sgs.playerRoles.rebel
			if power_diff > 0 then
				rebel_hostility = 2
				loyalist_hostility = 3
			elseif power_diff < 0 then
				rebel_hostility = 3
				loyalist_hostility = 2
			else
				rebel_hostility = 3
				loyalist_hostility = 3
			end
		end
		if lord_hp <= 2 then
			rebel_hostility = math.min(rebel_hostility + 2, 5)
			loyalist_hostility = math.max(loyalist_hostility - 1, 0)
		elseif lord_lost_hp >= 2 then
			rebel_hostility = math.min(rebel_hostility + 1, 5)
		end
		if sgs.turncount<2 and sgs.isLordHealthy() then
			rebel_hostility = math.max(rebel_hostility - 1, 1)
			loyalist_hostility = math.max(loyalist_hostility - 1, 1)
		end
		if target_role=="rebel" then
			return rebel_hostility
		elseif target_role=="loyalist" then
			return loyalist_hostility
		else
			if process:match("rebel") then return 2
			elseif process:match("loyal") then return 2
			else return self:getOverflow()>0 and 2 or 0 end
		end
	elseif self.player:getRole()=="lord" or self.role=="loyalist" then
		if to:getRole()=="lord" then return -2 end
		if self.role=="loyalist" and sgs.playerRoles.loyalist<2 and (sgs.playerRoles.renegade<1 or sgs.playerRoles.rebel<1)
		or sgs.playerRoles.loyalist+sgs.playerRoles.renegade<1 then return 5 end
		if sgs.ai_role[to:objectName()]=="neutral" then
			if sgs.playerRoles.rebel>0 then
				local fn,en,rn = 1,0,0
				for _,ap in sgs.qlist(self.player:getAliveSiblings())do
					if sgs.ai_role[ap:objectName()]=="loyalist" then fn = fn+1
					elseif sgs.ai_role[ap:objectName()]=="renegade" then rn = rn+1
					elseif sgs.ai_role[ap:objectName()]=="rebel" then en = en+1 end
				end
				local rebelish = process:contains("rebel")
				local cr = sgs.getMode=="05p" or sgs.getMode=="07p" or sgs.getMode=="09p"
				if fn+((cr or rebelish) and rn or 0)>=sgs.playerRoles.loyalist+((rebelish or cr) and sgs.playerRoles.renegade or 0)+1
				then return self:getOverflow()>-1 and 5 or 3
				elseif en+(cr and rn or rebelish and 0 or rn)>=sgs.playerRoles.rebel+(cr and sgs.playerRoles.renegade or rebelish and 0 or sgs.playerRoles.renegade)
				then return -1
				elseif en<=1 and en/sgs.playerRoles.rebel<0.35
				and fn+((cr or rebelish) and rn or 0)+1==sgs.playerRoles.loyalist+((rebelish or cr) and sgs.playerRoles.renegade or 0)+1
				and self:getOverflow()>-1
				then return 1 end
			elseif sgs.explicit_renegade
			and sgs.playerRoles.renegade==1
			then return -1 end
		end
		self:sort(players,sgs.turncount<1 and "hp" or "chaofeng")
		if sgs.playerRoles.rebel<1 then
			if #players==2 and self.role=="loyalist" and to:getRole()~="lord" then return 5 end
			if self.player:getRole()=="lord" and not self.player:hasFlag("stack_overflow_jijiang")
			and players[1]==to then return 0 end
			if sgs.explicit_renegade then
				if self.player:getRole()=="lord" then
					if sgs.ai_role[to:objectName()]=="loyalist" then return -2
					elseif sgs.ai_role[to:objectName()]=="renegade" and sgs.roleValue[to:objectName()].renegade>50
					then return 5 else return to:getHp()>1 and 4 or 0 end
				else
					if self.role=="loyalist"
					and sgs.ai_role[self.player:objectName()]=="renegade" then
						for _,p in ipairs(players)do
							if sgs.roleValue[p:objectName()].renegade>0
							then return to:objectName()==p:objectName() and 5 or -2 end
						end
					else
						if sgs.ai_role[to:objectName()]=="loyalist"
						then return -2 end
					end
					return 4
				end
			else
				local maxhp = players[#players]:getRole()=="lord" and players[#players-1]:getHp() or players[#players]:getHp()
				if maxhp>2 then return to:getHp()>=maxhp and 5 or 0 end
				if maxhp==2 then return self.player:getRole()=="lord" and 0 or (to:getHp()>=maxhp and 5 or 1) end
				return self.player:getRole()=="lord" and 0 or 5
			end
		end
		if sgs.playerRoles.loyalist<1
		and sgs.ai_role[to:objectName()]=="renegade" then
			if sgs.playerRoles.rebel>2 then return -1
			elseif sgs.playerRoles.rebel>1 then return to:getHp()-1 end
			return sgs.isLordInDanger() and -1 or to:getHp()+1
		end
		local rn = 0
		for _,p in ipairs(players)do
			if sgs.ai_role[p:objectName()]=="rebel"
			then rn = rn+1 end
		end
		sgs.UnknownRebel = rn<sgs.playerRoles.rebel
		if sgs.playerRoles.renegade<1 then
			if sgs.ai_role[to:objectName()]=="loyalist" then return -2 end
			if sgs.playerRoles.rebel>0 and sgs.turncount>1 then
				if not sgs.UnknownRebel then
					rn = players[#players]:getRole()=="lord" and players[#players-1]:getHp() or players[#players]:getHp()
					if rn>2 then return to:getHp()>=rn and 5 or 0 end
					if rn==2 then return self.player:getRole()=="lord" and 0 or (to:getHp()>=rn and 5 or 1) end
					return self.player:getRole()=="lord" and 0 or 5
				end
			end
		end
		if sgs.ai_role[to:objectName()]=="rebel" then return 5
		elseif sgs.ai_role[to:objectName()]=="loyalist" then return -2
		elseif sgs.ai_role[to:objectName()]=="renegade" then
			if process:contains("rebel") then return -2 end
			return sgs.isLordInDanger() and 0 or to:getHp()+1
		end
	elseif self.role=="rebel" then
		if sgs.playerRoles.loyalist+sgs.playerRoles.renegade<1
		then return to:getRole()=="lord" and 5 or -2 end
		if sgs.ai_role[to:objectName()]=="neutral" then
			local fn,en,rn = 1,0,0
			for _,ap in sgs.qlist(self.player:getAliveSiblings())do
				if sgs.ai_role[ap:objectName()]=="rebel" then fn = fn+1
				elseif sgs.ai_role[ap:objectName()]=="renegade" then rn = rn+1
				elseif sgs.ai_role[ap:objectName()]=="loyalist" then en = en+1 end
			end
			local loyalish = process:contains("loyal")
			local cr = sgs.getMode=="05p" or sgs.getMode=="07p" or sgs.getMode=="09p"
			if fn+((cr or loyalish) and rn or 0)>=sgs.playerRoles.rebel+((cr or loyalish) and sgs.playerRoles.renegade or 0)
			then return self:getOverflow()>-1 and 5 or 3
			elseif en+(cr and rn or loyalish and 0 or rn)>=sgs.playerRoles.loyalist+(cr and sgs.playerRoles.renegade or loyalish and 0 or sgs.playerRoles.renegade)+1
			then return -1
			elseif sgs.playerRoles.loyalist+sgs.playerRoles.renegade>0
			and fn+((cr or loyalish) and rn or 0)+1==sgs.playerRoles.rebel+((cr or loyalish) and sgs.playerRoles.renegade or 0)
			and en<=1 and en/(sgs.playerRoles.loyalist+sgs.playerRoles.renegade)<0.35
			and self:getOverflow()>=0
			then return 1 end
		end
		if to:getRole()=="lord" then return 5
		elseif sgs.ai_role[to:objectName()]=="loyalist" then return 4 end
		if sgs.ai_role[to:objectName()]=="rebel" then
			return (sgs.playerRoles.rebel>1 or sgs.playerRoles.renegade>0 and process:contains("loyal")) and -2 or 5
		elseif sgs.ai_role[to:objectName()]=="renegade" then
			if sgs.playerRoles.loyalist<1 then return to:getHp() end
			return process:contains("loyal") and -1 or to:getHp()+1
		end
	end
	return 0
end

local function getCardIntention(card)
	if not card then return end
	local intention = sgs.ai_card_intention[card:getClassName()]
	if card:isKindOf("ActiveSkillCard") then
		intention = sgs.ai_card_intention[card:getSkillName()]
			or sgs.ai_card_intention[card:getSourceSkillName()] or intention
	end
	return intention
end

-- Relationship lists are dense arrays, but package AIs may sort, replace or
-- edit them during a decision. Cache only positive positions and validate the
-- current entry on every hit; never cache an absence or a relationship result.
-- Weak keys release the index when updatePlayers replaces a list.
local ai_player_list_positions = setmetatable({}, {__mode = "k"})
local function aiPlayerInList(players, other)
	if type(players) ~= "table" or not other or #players < 1 then return false end
	local name = other:objectName()
	local positions = ai_player_list_positions[players]
	if not positions then
		positions = {}
		ai_player_list_positions[players] = positions
	end
	local index = positions[name]
	if index and players[index] and players[index]:objectName() == name then
		positions[0] = index
		return true
	end
	-- assignKeep walks friends_noself in roster order. Probe the next
	-- position before rescanning an ever longer prefix of friends. The
	-- cursor is a hint only: validate the live entry even on a direct hit.
	if positions[0] and #players>=16 and not getmetatable(players) then
		local next_index = positions[0] + 1
		local next_player = rawget(players, next_index)
		if type(next_player)=="userdata" and next_player:objectName() == name then
			positions[name], positions[0] = next_index, next_index
			return true
		end
	end
	for i, player in ipairs(players) do
		local player_name = player:objectName()
		positions[player_name] = i
		if player_name == name then positions[0] = i; return true end
	end
	positions[name] = nil
	return false
end

function SmartAI:isFriend(other,another)
	if another then return self:isFriend(other)==self:isFriend(another) end
	return aiPlayerInList(self.friends,other)--self:objectiveLevel(other)<0
end

function SmartAI:isEnemy(other,another)
	if another then return self:isFriend(other)==self:isEnemy(another) end
	return aiPlayerInList(self.enemies,other)--self:objectiveLevel(other)>0
end

function SmartAI:getActualController(player)
	if not player then return nil end
	-- 從未有人被設控制者時，每個角色都控制自己；免得 isFriend 每次走兩條 getTag 鏈
	if sgs.ControllerTagInUse and not sgs.ControllerTagInUse() then return player end

	local visited = {}
	local current = player
	while current do
		local object_name = current:objectName()
		if visited[object_name] then
			current:removeTag("Controller_Name")
			return current
		end

		visited[object_name] = true
		local controller_name = current:getTag("Controller_Name"):toString()
		if controller_name == "" then return current end

		local next_player = self.room:findPlayerByObjectName(controller_name)
		if not next_player then return current end
		current = next_player
	end

	return player
end

function SmartAI:isDualControlLinked(first, second)
	if not first or not second then return false end
	if sgs.ControllerTagInUse and not sgs.ControllerTagInUse() then
		return first:objectName() == second:objectName()
	end

	local first_controller = self:getActualController(first)
	local second_controller = self:getActualController(second)
	if not first_controller or not second_controller then return false end

	if first_controller:objectName() == second:objectName() then return true end
	if second_controller:objectName() == first:objectName() then return true end
	return first_controller:objectName() == second_controller:objectName()
end

local _smartai_objectiveLevel = SmartAI.objectiveLevel
function SmartAI:objectiveLevel(to)
	if to then
		local actual_controller = self:getActualController(self.player)
		if actual_controller and actual_controller:objectName() == to:objectName()
		and to:objectName() ~= self.player:objectName() then
			return -2
		end
	end
	return _smartai_objectiveLevel(self, to)
end

local _smartai_isFriend = SmartAI.isFriend
function SmartAI:isFriend(other,another)
	if another then
		if self:isDualControlLinked(other, another) then return true end
		return self:isFriend(other) == self:isFriend(another)
	end
	if self:isDualControlLinked(self.player, other) then return true end
	return _smartai_isFriend(self, other)
end

local _smartai_isEnemy = SmartAI.isEnemy
function SmartAI:isEnemy(other,another)
	if another then
		if self:isDualControlLinked(other, another) then return false end
		return self:isFriend(other) == self:isEnemy(another)
	end
	if self:isDualControlLinked(self.player, other) then return false end
	return _smartai_isEnemy(self, other)
end

-- A single built-in roster query has no intervening package callbacks.
-- Index the exact arrays it reads, including misses, only for this walk.
-- Overrides, managed modes, controller chains and ad-hoc membership queries
-- continue to use the live checks above. Never index a reordered list twice.
local base_friend, base_enemy, base_link = SmartAI.isFriend, SmartAI.isEnemy, SmartAI.isDualControlLinked
local installed_friend, installed_enemy, installed_mode, installed_controller, installed_friends
local function plainRelations(self, player, include_enemies)
	return self.isFriend==installed_friend and self.isEnemy==installed_enemy and self.isDualControlLinked==base_link
		and type(self.player)=="userdata" and type(player)=="userdata" and installed_mode and sgs.modeAIEnabled==installed_mode
		and installed_controller and sgs.ControllerTagInUse==installed_controller
		and not installed_controller() and not installed_mode(self.room,self.player)
		and type(self.friends)=="table" and getmetatable(self.friends)==nil
		and (not include_enemies or type(self.enemies)=="table" and getmetatable(self.enemies)==nil)
end

-- In the absence of a current seat, isWounded cannot enter the Guiming
-- lord-skill query. Only the built-in, unlinked relation check is read-only.
function SmartAI:isWoundedEnemyOf(player, holder)
	if type(holder)=="userdata" and plainRelations(self, player, true) and not holder:hasTurn() then
		return holder:isWounded() and self:isEnemy(player, holder)
	end
	return self:isEnemy(player, holder) and holder:isWounded()
end

-- A proxy can run arbitrary code in objectName. Leave such lists, and
-- arrays with holes, to the original short-circuiting predicates.
local function relationNames(players)
	local names = {}
	for i=1,#players do
		local p = players[i]
		if type(p)~="userdata" then return end
		names[p:objectName()] = true
	end
	return names
end

local function relationScan(self, player, include_enemies, roster_size)
	if keep_profile then keep_profile.scans=keep_profile.scans+1 end
	if not plainRelations(self, player, include_enemies)
	or ((roster_size or 0)<16 and #self.friends<16 and (not include_enemies or #self.enemies<16)) then return end
	local friends = relationNames(self.friends)
	if not friends then return end
	if keep_profile then keep_profile.indexed=keep_profile.indexed+1 end
	-- With no controller links the built-in single-player queries are
	-- name equality with self, then membership. The two-player form
	-- compares those booleans, with equal names always friendly.
	local own, target = self.player:objectName(), player:objectName()
	friends[own] = true
	return friends, target, own
end

function SmartAI:getFriends(player,no_self)
	player = player or self.player
	local friends = {}
	-- Performance: Use cached alive players
	local alive_players = sgs.qlist_cached(self.room:getAlivePlayers(), "alive_players_friends")
	local names, target
	if not no_self then names, target=relationScan(self,player,false) end
	local other = names and names[target]==true
	for _,p in ipairs(alive_players)do
		if names then
			local id=p:objectName()
			if id==target or (names[id]==true)==other then table.insert(friends,p) end
		elseif not(no_self and p~=player) and self:isFriend(p,player) then
			table.insert(friends,p)
		end
	end
	return friends
end

function SmartAI:getEnemies(player)
	player = player or self.player
	local enemies = {}
	-- Performance: Use cached alive players
	local alive_players = sgs.qlist_cached(self.room:getAlivePlayers(), "alive_players_enemies")
	local names,target,own=relationScan(self,player,true)
	local other = names and own~=target and aiPlayerInList(self.enemies,player)
	for _,p in ipairs(alive_players)do
		if names then
			local id=p:objectName()
			if id~=target and (names[id]==true)==other then table.insert(enemies,p) end
		elseif self:isEnemy(p,player) then
			table.insert(enemies,p)
		end
	end
	return enemies
end

function SmartAI:sortEnemies(players)
	local pvl,pds = {},{}
	for _,p in ipairs(players)do
		pvl[p:objectName()] = self:objectiveLevel(p)
		pds[p:objectName()] = self:getDefenseSlash(p)
	end
	local function comp_func(a,b)
		if pvl[a:objectName()]~=pvl[b:objectName()] then
			return pvl[a:objectName()]>pvl[b:objectName()]
		end
		return pds[a:objectName()]<pds[b:objectName()]
	end
	table.sort(players,comp_func)
end

function updateAlivePlayerRoles()
	-- Performance: Cache player lists
	local all_players = sgs.qlist_cached(global_room:getPlayers(), "all_players")
	local alive_players = sgs.qlist_cached(global_room:getAlivePlayers(), "alive_players")
	
	for _,ap in ipairs(all_players)do
		sgs.playerRoles[ap:getRole()] = 0
	end
	for _,ap in ipairs(alive_players)do
		sgs.playerRoles[ap:getRole()] = sgs.playerRoles[ap:getRole()]+1
	end
end

function SmartAI:updatePlayers(update)	
	if self.role~=self.player:getRole() then
		if self.player:getRole()~="lord" then
			sgs.roleValue[self.player:objectName()]["loyalist"] = 0
			sgs.roleValue[self.player:objectName()]["renegade"] = 0
			sgs.roleValue[self.player:objectName()]["rebel"] = 0
		end
		self.role = self.player:getRole()
	end
	updateAlivePlayerRoles()
	if update~=false then sgs.gameProcess(true,true) end
	local neutrality = {}
	self.enemies = {}
	self.friends = {}
	self.friends_noself = {}
	if isRolePredictable(true) then
		-- Performance: Use cached alive players
		local alive_players = sgs.qlist_cached(self.room:getAlivePlayers(), "alive_players_" .. self.player:objectName())
		for _,p in ipairs(alive_players)do
			if self.lua_ai:isFriend(p) then
				table.insert(self.friends,p)
				if p~=self.player then table.insert(self.friends_noself,p) end
			elseif self.lua_ai:isEnemy(p) then table.insert(self.enemies,p)
			elseif self.lua_ai:relationTo(p)==sgs.AI_Neutrality
			then table.insert(neutrality,p) end
		end
		self.harsh_retain = false
		if #self.enemies<#neutrality then
			table.sort(neutrality,sgs.ai_compare_funcs.chaofeng)
			table.insert(self.enemies,neutrality[1])
		end
	else
		if sgs.GetConfig("RolePredictable",false) then
			if sgs.ai_role[self.player:objectName()]~=self.player:getRole()
			and self.player:getRole()~="lord" then self:adjustAIRole() end
		elseif update~=false then 
			-- Clear player cache before evaluating roles to ensure fresh data
			if sgs.qlist_cache then
				sgs.qlist_cache["alive_players_" .. self.player:objectName()] = nil
			end
			evaluateAlivePlayersRole() 
		end

		local batch_size = 10  -- Define the batch size
		-- Performance: Use cached alive players
		local players = sgs.qlist_cached(self.room:getAlivePlayers(), "alive_players_" .. self.player:objectName())

		-- Performance: Reuse already cached player list
		for _,p in ipairs(players)do
			local n = self:objectiveLevel(p)
			if n<0 then
				table.insert(self.friends,p)
				if p~=self.player then table.insert(self.friends_noself,p) end
			elseif n>0 then table.insert(self.enemies,p)
			else table.insert(neutrality,p) end
		end
		if #self.enemies<#neutrality
		and #self.toUse<3 and self:getOverflow()>0 then
			table.sort(neutrality,sgs.ai_compare_funcs.chaofeng)
			table.insert(self.enemies,neutrality[#neutrality])
		end
	end
end

function evaluateAlivePlayersRole()
	local function cmp(a,b)
		return sgs.roleValue[a:objectName()].loyalist>sgs.roleValue[b:objectName()].loyalist
	end
	sgs.explicit_renegade = false
	local rebel,loyalist,renegade = 0,0,0
	-- Clear cache before getting fresh player list to ensure accurate role evaluation
	if sgs.qlist_cache then
		sgs.qlist_cache["global_alive_players"] = nil
	end
	local aps = sgs.getCachedAlivePlayers()
	table.sort(aps,cmp)
	
	-- First pass: assign roles to players who have shown their role
	local shown_count = 0
	for _,p in ipairs(aps)do
		if p:hasShownRole() then
			sgs.ai_role[p:objectName()] = p:getRole()
			if p:getRole()=="lord" then 
				sgs.ai_role[p:objectName()] = "loyalist" 
			elseif p:getRole()=="loyalist" then
				loyalist = loyalist+1
			elseif p:getRole()=="rebel" then
				rebel = rebel+1
			elseif p:getRole()=="renegade" then
				renegade = renegade+1
			end
			shown_count = shown_count+1
		else
			sgs.ai_role[p:objectName()] = "neutral"
		end
	end
	-- Second pass: assign roles based on roleValue for unknown players
	for _,p in ipairs(aps)do
		if p:hasShownRole() then continue end
		
		local loy_value = sgs.roleValue[p:objectName()].loyalist
		local ren_value = sgs.roleValue[p:objectName()].renegade
		
		if sgs.playerRoles.rebel+sgs.playerRoles.loyalist<1 then
			-- Only renegades left
			sgs.explicit_renegade = true
			sgs.ai_role[p:objectName()] = "renegade"
			renegade = renegade+1
		elseif sgs.playerRoles.renegade+sgs.playerRoles.loyalist<1 then
			-- Only rebels left
			sgs.ai_role[p:objectName()] = "rebel"
			rebel = rebel+1
		elseif loy_value>3 and sgs.playerRoles.loyalist>loyalist then
			-- Clearly loyalist behavior
			sgs.ai_role[p:objectName()] = "loyalist"
			loyalist = loyalist+1
		elseif loy_value<-5 and sgs.playerRoles.rebel>rebel then
			-- Clearly rebel behavior
			sgs.ai_role[p:objectName()] = "rebel"
			rebel = rebel+1
		elseif sgs.playerRoles.renegade>renegade and loy_value>-15 and ren_value>8 then
			-- Likely renegade behavior
			sgs.explicit_renegade = ren_value>(sgs.playerRoles.rebel<1 and 25 or 40)
			sgs.ai_role[p:objectName()] = "renegade"
			renegade = renegade+1
		end
	end
	
	
	-- Third pass: fill remaining slots based on relative values
	for _,p in ipairs(aps)do
		if sgs.ai_role[p:objectName()]~="neutral" or p:hasShownRole() then continue end
		
		local loy_value = sgs.roleValue[p:objectName()].loyalist
		local ren_value = sgs.roleValue[p:objectName()].renegade
		
		if loyalist<sgs.playerRoles.loyalist and loy_value>0 then
			sgs.ai_role[p:objectName()] = "loyalist"
			loyalist = loyalist+1
		elseif rebel<sgs.playerRoles.rebel and loy_value<0 then
			sgs.ai_role[p:objectName()] = "rebel"
			rebel = rebel+1
		elseif renegade<sgs.playerRoles.renegade and ren_value>5 then
			sgs.ai_role[p:objectName()] = "renegade"
			renegade = renegade+1
		end
	end

	if rebel<sgs.playerRoles.rebel then
		for _,p in ipairs(sgs.reverse(aps))do
			if sgs.ai_role[p:objectName()]=="rebel"
			or p:hasShownRole() then continue end
			if sgs.roleValue[p:objectName()].loyalist<-5
			and sgs.roleValue[p:objectName()].renegade>5 then
				sgs.roleValue[p:objectName()].loyalist = math.min(-sgs.roleValue[p:objectName()].renegade,sgs.roleValue[p:objectName()].loyalist)
				sgs.roleValue[p:objectName()].renegade = 0
				sgs.ai_role[p:objectName()] = "rebel"
				outputRoleValues(p,0)
				rebel = rebel+1
				if rebel>=sgs.playerRoles.rebel then break end
			end
		end
	end
end

function getTrickIntention(trick_class,target)
	local intention = sgs.ai_card_intention[trick_class]
	if type(intention)=="number" then return intention
	elseif type(intention)=="function" then
		if trick_class=="IronChain"
		then if target:isChained() then return -60 else return 60 end
		elseif trick_class=="Drowning" then
			if target:getArmor() and target:hasSkills("yizhong|bazhen") then return 0 end
			if target:isChained() then return -60 else return 60 end
		end
	end
	if sgs.dynamic_value.damage_card[trick_class] then return 70 end
	if sgs.dynamic_value.benefit[trick_class] then return -40 end
	if ("Snatch|Dismantlement|Zhujinqiyuan"):match(trick_class) then
		if target:getJudgingArea():isEmpty() then
			if not(target:hasArmorEffect("SilverLion")
			and target:isWounded())
			then return 80 end
		end
	end
	return 0
end

sgs.ai_choicemade_filter.Nullification = function(self,player,promptlist)
	if promptlist[2]=="Nullification" then
		sgs.filter_level = sgs.filter_level+1
		if sgs.filter_level%2==0 then sgs.updateIntention(player,sgs.filter_source,sgs.filter_intention)
		else sgs.updateIntention(player,sgs.filter_source,-sgs.filter_intention) end
	else
		sgs.filter_level = 1
		sgs.filter_source = BeMan(self.room,promptlist[3])
		sgs.filter_intention = getTrickIntention(promptlist[2],sgs.filter_source)
		sgs.updateIntention(player,sgs.filter_source,-sgs.filter_intention)
	end
end

sgs.ai_choicemade_filter.playerChosen = function(self,from,promptlist)
	if string.find(promptlist[3],"+") then
		local reason = string.gsub(promptlist[2],"%-","_")
		local callback = sgs.ai_playerschosen_intention[reason]
		if type(callback)=="function" then callback(self,from,promptlist[3]) end
	else
		if from:objectName()==promptlist[3] then return end
		local reason = string.gsub(promptlist[2],"%-","_")
		local to = BeMan(self.room,promptlist[3])
		local callback = sgs.ai_playerchosen_intention[reason]
		if type(callback)=="number" then sgs.updateIntention(from,to,sgs.ai_playerchosen_intention[reason])
		elseif type(callback)=="function" then callback(self,from,to) end
	end
end

sgs.ai_choicemade_filter.viewCards = function(self,from,promptlist)
	local to = BeMan(self.room,promptlist[2])
	if to then
		for _,h in sgs.qlist(to:getHandcards())do
			self.room:setCardFlag(h,"visible_"..from:objectName().."_"..promptlist[2])
		end
	end
end

sgs.ai_choicemade_filter.Yiji = function(self,from,promptlist)
	local to = BeMan(self.room,promptlist[3])
	if to then
		local cards = {}
		for _,id in sgs.list(promptlist[4]:split("+"))do
			local c = sgs.Sanguosha:getCard(id)
			self.room:setCardFlag(c,"visible_"..from:objectName().."_"..promptlist[3])
			table.insert(cards,c)
		end
		local callback = sgs.ai_Yiji_intention[promptlist[2]]
		if type(callback)=="number" and not hasManjuanEffect(to)
		and not(self:needKongcheng(to,true) and #cards==1) then sgs.updateIntention(from,to,callback)
		elseif type(callback)=="function" then callback(self,from,to,cards)
		elseif not(self:needKongcheng(to,true) and #cards==1 or hasManjuanEffect(to))
		then sgs.updateIntention(from,to,-10) end
	end
end

sgs.filterData = {}
sgs.aiResponse = {Slash = "Jink"}
sgs.cardEffect = nil

sgs.ai_suppress_intention =		{}
function SmartAI:shouldSuppressIntention(struct)
	local to = sgs.QList2Table(struct.to)
	local card = struct.card
	local from = struct.from
	if card:hasFlag("AIGlobal_ComboFallback") then
        return true
    end
	
	-- Check for special skill-based suppression (spjili - 寄籬不更新仇恨值)
	if not card:isKindOf("GlobalEffect") and not card:isKindOf("AOE") then
		for _, p in ipairs(to) do
			if p:hasSkill("spjili") and from:distanceTo(p) == 1 then
				return true
			end
		end
	end
	
	-- Check for lolita skill with Slash
	if card:isKindOf("Slash") then
		for _, p in ipairs(to) do
			if p:hasSkill("lolita") and from:inMyAttackRange(p) then
				return true
			end
		end
	end
	
	-- Check for Zenhui flag on player
	if from:hasFlag("ZenhuiUser_" .. card:toString()) then
		return true
	end
	
	-- Check for skills that suppress intention through table
	local skill_names = card:getSkillNames()
	for _, skill_name in sgs.list(skill_names) do
		if sgs.ai_suppress_intention[skill_name] then
			return true
		end
	end
	
	-- Check for card flags that suppress intention
	if card:hasFlag("meihuomoyan") or 
	   card:hasFlag("sgkgodshunshi") or 
	   card:hasFlag("kenewmieyao") then
		return true
	end
	
	-- Check for target marks
	for _, p in ipairs(to) do
		if p:getMark("geass_target") > 0 then
			return true
		end
	end
	
	-- Check for liuli/lijian effects
	if sgs.ai_liuli_effect then
		sgs.ai_liuli_effect = false
		return true
	end
	
	if sgs.ai_lijian_effect then
		sgs.ai_lijian_effect = false
		return true
	end
	
	return false
end

function SmartAI:calculateDamageIntention(damage)
	if damage.card and damage.card:hasFlag("AIGlobal_ComboFallback") then
        return 0
    end
	local from = damage.from
	local reason = damage.reason or ""
	local intention = damage.damage * 40
	if reason == "" and damage.card then
		for _, name in sgs.list(damage.card:getSkillNames()) do
			if sgs.ai_damage_reason_suppress_intention[name] then
				return 0
			end
		end
	end
	if sgs.ai_damage_reason_suppress_intention[reason] then
		return 0
	end
	if from then
		for flag, value in pairs(sgs.ai_damage_from_flag_intention) do
			if from:hasFlag(flag) then
				if value == 0 then return 0 end
				if type(value) == "number" then
					intention = damage.damage * value
				end
			end
		end
	end
	if sgs.ai_quhu_effect or reason:match("quhu") then
		sgs.ai_quhu_effect = false
		intention = damage.damage * 30
	elseif reason:match("zhendu") then
		intention = damage.damage * 10
	end
	
	if damage.transfer or damage.chain then
		intention = damage.damage * 20
	end
	
	return intention
end

sgs.ai_damage_from_flag_intention["ShenfenUsing"] = 10
sgs.ai_damage_from_flag_intention["FenchengUsing"] = 10

function SmartAI:filterEvent(event,player,data)
	-- 每個 trigger event 結束時 roomthread.cpp 都會呼叫這裡 (roomthread.cpp:1449),
	-- 所以這是 qlist_cache 完整且最緊的失效點: 技能增減/死亡/換將都在 event 內發生,
	-- 而單次 AI 決策期間不會有 event, 快取在決策內恆為有效。
	sgs.invalidate_qlist_cache()
	-- Flush cards that CardFilter cloned in the PREVIOUS filterEvent cycle.
	-- This is the earliest safe point: all callers from last cycle are done.
	sgs.flushDeferredDeleteCards()
	-- Validate input parameters to prevent crashes
	if not event or not player or not data then
		return
	end
	
	-- Wrap the entire function body in pcall for safety
	pcall(function()
        if type(ai_imagine_focus_enter)=="function" then ai_imagine_focus_enter() end
		sgs.filterData[event] = data
		-- Check if event callbacks exist before iterating
		if sgs.ai_event_callback[event] and type(sgs.ai_event_callback[event]) == "table" then
			for _,callback in pairs(sgs.ai_event_callback[event])do
				-- Protected callback execution
				if type(callback) == "function" then
					local selected = type(ai_imagine_focus_callback)=="function"
                        and ai_imagine_focus_callback(callback) or callback
                    local cb_success, cb_error = pcall(selected,self,player,data)
				end
			end
		end
		if sgs.aiHandCardVisible and sgs.turncount>0 then
			local file = io.open("lua/ai/cstringEvent", "w")
			if file then
				file:write("event-"..event.."|"..player:getLogName().."|"..data:toString())
				file:close()
			end
		end
		if event==sgs.Death then
			local de = data:toDeath()
			sgs.ai_role[de.who:objectName()] = de.who:getRole()
			if de.damage and de.damage.from==player and sgs.turncount>1 then
				local intention = 99
				if de.damage.transfer or de.damage.chain then intention = intention/3 end
				sgs.updateIntention(player,de.who,intention)
			end
			-- Invalidate qlist cache when player dies
			sgs.invalidate_qlist_cache()
		elseif event==sgs.BeforeGameOverJudge or event==sgs.Revived then
			for i,p in sgs.qlist(self.room:getAlivePlayers())do
				sgs.ais[p:objectName()]:updatePlayers(i<1)
			end
		--[[elseif event==sgs.AskForPeaches then
			local dying = data:toDying()
			if sgs.DebugMode_Niepan then endlessNiepan(dying.who) end]]
		elseif event==sgs.TargetSpecified then
			local struct = data:toCardUse()
			if struct.card:objectName()~="collateral" then sgs.ai_collateral = false end
			sgs.ai_collateral = struct.card:objectName()=="collateral"
			if sgs.UsedData.card==struct.card and sgs.UsedData.from==player then
				local suppress_intention = self:shouldSuppressIntention(struct)
				
				if not suppress_intention then
					local callback = getCardIntention(struct.card)
					if type(callback)=="function" then 
						callback(self,struct.card,player,sgs.QList2Table(struct.to))
					elseif type(callback)=="number" then 
						sgs.updateIntentions(player,struct.to,callback) 
					end
					if struct.card:objectName()~="collateral" then sgs.ai_collateral = false end
				end
			end
			
			if struct.card:isDamageCard() then
				if sgs.ai_role[player:objectName()]=="rebel"
				and not self:isFriend(player:getNextAlive()) then
					for _,p in sgs.qlist(struct.to)do
						if p:getHp()<2 and p:isKongcheng() and sgs.ai_role[p:objectName()]=="rebel"
						and self:isFriend(p) and self:isGoodTarget(p,nil,struct.card) and getCardsNum("Peach,Analeptic",p,player)<1
						and self:getEnemyNumBySeat(player,p)>0 then p:setFlags("AI_doNotSave") end
					end
				end
				if struct.card:isKindOf("AOE") then
					self.aoeTos = struct.to
					local lord = getLord(player)
					if lord and lord:getHp()<2 and struct.to:contains(lord) and self:aoeIsEffective(struct.card,lord,player)
					then sgs[struct.card:getClassName().."HasLord"] = true end
					self.aoeTos = nil
				end
			end
			-- sgs.ai_collateral = struct.card:objectName()=="collateral"
			-- if struct.to:length()>0 and sgs.UsedData.card==struct.card and sgs.UsedData.from==player then
			-- 	local callback = sgs.ai_card_intention[struct.card:getClassName()]
			-- 	if callback then
			-- 		if type(callback)=="number" then sgs.updateIntentions(player,struct.to,callback)
			-- 		else callback(self,struct.card,player,sgs.QList2Table(struct.to)) end
			-- 	end
			-- end
		elseif event==sgs.ChoiceMade then
			local struct = data:toString()
			if struct=="" then return end
			local list = struct:split(":")
			local call = sgs.ai_choicemade_filter[list[1]]
			if type(call)=="table" then
				local i = 2
				if list[1]=="cardResponded"
				or list[1]=="cardUsed" then i = 3 end
				call = call[list[i]]
				end
			if type(call)=="function" then call(self,player,list) end
			if struct:contains("fenxin:yes") then
				for _,ap in sgs.qlist(self.room:getAlivePlayers())do
					if ap:hasFlag("FenxinTarget") then
						sgs.roleValue[player:objectName()] = sgs.roleValue[ap:objectName()]
						sgs.ai_role[player:objectName()] = sgs.ai_role[ap:objectName()]
						self:updatePlayers(false)
						break
					end
				end
			elseif struct:contains("cardChosen") then
				if list[5]=="visible" then
					call = BeMan(self.room,list[4])
					for _,h in sgs.qlist(call:getHandcards())do
						self.room:setCardFlag(h,"visible_"..player:objectName().."_"..list[4])
					end
				end
			end
		elseif event==sgs.CardEffect then
			local struct = data:toCardEffect()
			if struct.card:isKindOf("AOE") and struct.to:getRole()=="lord"
			then sgs[struct.card:getClassName().."HasLord"] = nil end
			if sgs.cardEffect and sgs.cardEffect.card then sgs.cardEffect.card:deleteLater() end
			struct.card = sgs.Sanguosha:cloneCard(struct.card:objectName(),struct.card:getSuit(),struct.card:getNumber())
			sgs.cardEffect = struct
		elseif event==sgs.DamageInflicted then
			local damage = data:toDamage()
			for _,p in sgs.qlist(self.room:getAlivePlayers())do
				sgs.ai_NeedPeach[p:objectName()] = 0
			end
			if damage.nature~=sgs.DamageStruct_Normal
			and not damage.chain and player:isChained() then
				local n = 0
				for _,p in sgs.qlist(player:getAliveSiblings())do
					if p:isChained() then
						sgs.ai_NeedPeach[p:objectName()] = damage.damage-p:getHp()
						n = n+1
					end
				end
				self.room:setTag("is_chained",ToData(n))
			end
			
			local r = damage.reason
			if damage.card then
				sgs.card_damage_nature[damage.card:getClassName()] = damage.nature
				if getCardIntention(damage.card) then return end
				if r=="" then r = damage.card:getSkillName() end
			end
			
			-- Calculate intention value
			local intention = self:calculateDamageIntention(damage)
			local from = self.room:findPlayerBySkillName(r,true) or damage.from
			
			if r~="" then sgs.damageData[r] = (sgs.damageData[r] or 0)+damage.damage end
			if from and intention ~= 0 then 
				sgs.updateIntention(from,player,intention) 
			end
		elseif event==sgs.PreCardUsed then
			local struct = data:toCardUse()
			local sn = getLord(player)
			if sn and struct.card:isKindOf("Duel") then sn:setFlags("-AIGlobal_NeedToWake") end
			sn = struct.card:getSkillName()
			if sn~="" and struct.card:getTypeId()>0 then sgs.convertData[sn] = (sgs.convertData[sn] or 0)+self:getUseValue(struct.card) end
			if struct.whocard then sgs.aiResponse[struct.whocard:getClassName()] = struct.card:getClassName() end
			if struct.m_reason==sgs.CardUseStruct_CARD_USE_REASON_PLAY then
				if struct.card:isKindOf("Slash") then struct.from:setFlags("hasUsedSlash")
				else struct.from:setFlags("hasUsed"..struct.card:getClassName()) end
			end
			sgs.UsedData = struct
			sn = struct.card:objectName()
			sn = sgs.ai_choicemade_filter[sn=="" and struct.card:getClassName() or sn]
			if type(sn)=="function" then sn(self,player,struct) end
		elseif event==sgs.HpRecover then
			local rec = data:toRecover()
			local aci = getCardIntention(rec.card)
			if type(aci)=="function" or type(aci)=="number" then return end
			if rec.who then sgs.updateIntention(rec.who,player,-66*rec.recover) end
		elseif event==sgs.ShowCards then
			local struct = data:toString()
			local lists = struct:split(":")
			if #lists>1 then
				for _,id in ipairs(lists[1]:split("+"))do
					if player:handCards():contains(tonumber(id)) then
						self.room:setCardFlag(tonumber(id),"visible_"..lists[2].."_"..player:objectName())
					end
				end
			end
		elseif event==sgs.CardsMoveOneTime then
			local move = data:toMoveOneTime()
			-- Callbacks, filterData and cache invalidation above still run for
			-- every seat. For a pile draw only the receiving observer has hand
			-- work. Keep transfers, visibility changes and fenji on the full path.
			if not move.from and move.to and move.to_place==sgs.Player_PlaceHand
			and move.to:objectName()~=player:objectName()
			and move.reason.m_reason==sgs.CardMoveReason_S_REASON_DRAW
			and move.reason.m_skillName~="fenji"
			and not move.from_places:contains(sgs.Player_PlaceHand) then return end
			local mf = BeMan(self.room,move.from)
			if move.reason.m_skillName=="fenji" then sgs.ai_fenji_target = mf end
			for i,id in sgs.qlist(move.card_ids)do
				local mp = move.from_places:at(i)
				local mc = sgs.Sanguosha:getCard(id)
				if mp==sgs.Player_PlaceHand and player==self.room:getCurrent() then
					for _,f in ipairs(mc:getFlags())do
						if f:contains("visible_") then
							self.room:setCardFlag(mc,"-"..f)
						end
					end
				end
				if move.to_place==sgs.Player_PlaceHand and player:objectName()==move.to:objectName() then
					if not mc:hasFlag("visible") then
						if mp==sgs.Player_PlaceHand and player:handCards():contains(id) then
							self.room:setCardFlag(mc,"visible_"..mf:objectName().."_"..player:objectName())
						end
					end
				end
				local give_by_reason = bit32.band(move.reason.m_reason,sgs.CardMoveReason_S_MASK_BASIC_REASON)==sgs.CardMoveReason_S_REASON_GIVE
				local give_by_present = move.to and move.to:getTag("PresentCard"):toString()==mc:toString()
				if move.to and move.to:objectName()==player:objectName()
				and (give_by_reason or give_by_present) then
					local skill_name = move.reason.m_skillName
					local can_update_intention = give_by_present or (give_by_reason and (skill_name=="" or not table.contains(sgs.ai_voluntary_give_skills,skill_name)))
					if can_update_intention then
						local m_player = BeMan(self.room,move.reason.m_playerId)
						if m_player then
							local mpl = -33
							if move.to_place~=sgs.Player_PlaceHand or mc:hasFlag("visible") then
								if #self:poisonCards({mc})>0 then mpl = 33
								else mpl = -self:getUseValue(mc)*2 end
							end
							sgs.updateIntention(m_player,player,mpl)
						end
					end
				end
				if mf==nil then continue end
				if bit32.band(move.reason.m_reason,sgs.CardMoveReason_S_MASK_BASIC_REASON)==sgs.CardMoveReason_S_REASON_DISCARD then
					if move.reason.m_playerId~=player:objectName() then
						if mf==player then
						local m_player = BeMan(self.room,move.reason.m_playerId)
						if m_player then
							if mp==sgs.Player_PlaceEquip and (sgs.ai_poison_card[mc:objectName()] or self:evaluateArmor(mc)<-5)
							or mp==sgs.Player_PlaceDelayedTrick then mc = -55 else mc = 55 end
							sgs.updateIntention(m_player,player,mc)
						end
							end
					elseif move.reason.m_reason==sgs.CardMoveReason_S_REASON_RULEDISCARD
					and mf:getPhase()<=sgs.Player_Discard then
						if sgs.ai_role[mf:objectName()]=="neutral"
						and not mf:isSkipped(sgs.Player_Play) and CanUpdateIntention(mf)
						and not mf:hasSkill("baiyin",true) then
							mp = isCard("DelayedTrick",mc,mf)
							if mp and not mp:targetFixed() then
								local zhanghe = self.room:findPlayerBySkillName("qiaobian")
								for _,p in ipairs(self.enemies)do
									if p==zhanghe or p:containsTrick("YanxiaoCard")
									or zhanghe and self:playerGetRound(zhanghe)<=self:playerGetRound(p) and self:isFriend(zhanghe,p) then continue end
									if mf:canUse(mp,p) then player:addMark("Intention"..mf:objectName(),35) break end
								end
							end
							if mf:hasFlag("JiangchiInvoke")
							or mf:hasFlag("hasUsed"..mc:getClassName())
							or mc:isKindOf("Slash") and mf:hasFlag("hasUsedSlash") then
							elseif mc:isDamageCard() or not mc:targetFixed() then
								for _,p in ipairs(self.enemies)do
									if mf:canUse(mc,p) and self:isGoodTarget(p,nil,mc)
									then player:addMark("Intention"..mf:objectName(),35) break end
								end
								for _,p in ipairs(self.friends)do
									if sgs.ai_role[p:objectName()]~="neutral" and mf:canUse(mc,p) and self:isGoodTarget(p,nil,mc)
									then player:addMark("Intention"..mf:objectName(),-35) break end
								end
							end
						end
					end
				elseif move.reason.m_skillName:contains("qiaobian") and move.to and self.room:getCurrent()==player then
					if #self:poisonCards({mc},mf)>0 then mp = -70 else mp = 70 end
					sgs.updateIntention(player,mf,mp)
					if #self:poisonCards({mc},move.to)>0 then mp = 70 else mp = -70 end
					sgs.updateIntention(player,BeMan(self.room,move.to),mp)
				end
			end
			if move.to_place==sgs.Player_PlaceHand and move.to:objectName()==player:objectName() then
				local cstring = {}
				if sgs.aiHandCardVisible
				and player:getPhase()<=sgs.Player_Play then
					for _,c in sgs.qlist(player:getHandcards())do
						table.insert(cstring,sgs.Sanguosha:translate(c:objectName()).."["..sgs.Sanguosha:translate(c:getSuitString().."_char")..c:getNumberString().."]")
					end
					cstring = player:getLogName()..":HC="..table.concat(cstring,"、")
					--self.room:writeToConsole(cstring)
					-- 快取檔可能不存在/被其他 process 鎖住, 讀寫皆防 nil (失敗跳過不中斷)
					local file = io.open("lua/ai/cstring", "r")
					local _file = ""
					if file then
						_file = file:read("*all")
						file:close()
					end
					file = io.open("lua/ai/cstring", "w")
					if file then
						file:write(_file.."\n"..cstring)
						file:close()
					end
				end
				cstring = move.reason.m_skillName
				if cstring~="" then sgs.drawData[cstring] = (sgs.drawData[cstring] or 0)+move.card_ids:length() end
				self:assignKeep(player:getPhase()<sgs.Player_Play)
			elseif move.to_place==sgs.Player_PlaceEquip and move.to:objectName()==player:objectName() then
				self:assignKeep()
			end
		elseif event==sgs.StartJudge then
			local judge = data:toJudge()
			if judge.reason:contains("beige") then
				local caiwenji = self.room:findPlayerBySkillName(judge.reason)
				sgs.updateIntention(caiwenji,player,-60)
			end
			sgs.ai_judgestring[judge.reason] = {judge.pattern,judge.good}
			sgs.ai_judgeGood[judge.reason] = judge:isGood()
			if judge:isGood() and math.random()<0.4 then
				if self:speak(judge.reason.."IsGood") or judge.pattern=="."
				or math.random()<0.4 then return end
				self:speak("judgeIsGood")
			end
		elseif event==sgs.AskForRetrial then
			local judge = data:toJudge()
			local intention = sgs.ai_retrial_intention[judge.reason]
			if type(intention)=="function" then intention = intention(self,judge,sgs.ai_judgeGood[judge.reason]) end
			if type(intention)~="number" then
				if sgs.ai_judgeGood[judge.reason]
				then if judge:isBad() then intention = 30 end
				elseif judge:isGood() then intention = -30 end
			end
			if type(intention)=="number" then sgs.updateIntention(player,judge.who,intention) end
			sgs.ai_judgeGood[judge.reason] = judge:isGood()
		elseif event==sgs.RoundStart then
			if player==self.room:getCurrent() then
				sgs.turncount = data:toInt()
				if sgs.turncount<=1 then
					local hc = 0
					for _,ap in sgs.qlist(self.room:getPlayers())do
						if ap:getState()~="robot" then hc = hc+1 end
					end
					self.room:setTag("humanCount",ToData(hc))
					if sgs.aiHandCardVisible then
						local file = io.open("lua/ai/cstring", "w")
						if file then
							file:write("humanCount:"..hc)
							file:close()
						end
					end
				end
				sgs.aiData = GetAiData() or sgs.aiData
				saveItemData("drawData")
				saveItemData("convertData")
				saveItemData("damageData")
				saveItemData("throwData")
				if not sgs.aiData["aiResponse"] then sgs.aiData["aiResponse"] = {} end
				for c,r in pairs(sgs.aiResponse)do
					sgs.aiData["aiResponse"][c] = r
				end
				sgs.aiResponse = sgs.aiData["aiResponse"]
				if not sgs.aiData["card_damage_nature"] then sgs.aiData["card_damage_nature"] = {} end
				for c,n in pairs(sgs.card_damage_nature)do
					sgs.aiData["card_damage_nature"][c] = n
				end
				sgs.card_damage_nature = sgs.aiData["card_damage_nature"]
				SetAiData(sgs.aiData)--[[
				if sgs.aiHandCardVisible then
					local allp = sgs.Sanguosha:getSkillNames()--self.room:getTag("AllGenerals"):toStringList()
					local ai_files = sgs.GetFileNames("audio/skill")
					for _,g in sgs.list(ai_files)do
						local has = false
						for _,tg in sgs.list(allp)do
							if g:startsWith(tg) then
								has = true
								break
							end
						end
						if has then continue end
						self.room:writeToConsole("noAudio-"..g)
					end
				end]]
			elseif sgs.ai_humanized and math.random()<0.2-sgs.turncount*0.01
			then player:addMark("roleRobot",math.random(1,11)) end
		elseif event==sgs.GameReady and player:getRole()=="lord" then
			sgs.debugmode = io.open("lua/ai/debug")
		if sgs.debugmode then
			sgs.debugmode:close()
			logmsg("ai.html","<meta charset='utf-8'/>")
		end
	end
	
	end) -- End of pcall wrapper for filterEvent
end
function SetAiData(td)
	-- 多 process 並發時 io.open("w") 可能失敗; 快取可丟, 失敗直接跳過不中斷
	local file = io.open("lua/ai/data/AiData","w")
	if not file then return end
	file:write(json.encode(td))
	file:close()
end

function GetAiData()
	local _file = sgs.Sanguosha:getAiData()
	if _file and _file~="" then
		-- 殘留/半寫的 AiData (taskkill 截斷或並發交錯) 會讓 json.decode 失敗/拋錯,
		-- 快取可丟, 失敗回 nil (呼叫端有 or sgs.aiData fallback)
		local ok, data = pcall(json.decode, _file)
		if ok and type(data)=="table" then return data end
		return nil
	else
		-- 舊格式遷移; 資料檔殘留損壞時整段捨棄, 不影響 AI 啟動
		local ok, td = pcall(function()
			local td = {}
			for _,item in ipairs({"drawData","convertData","damageData","throwData"})do
				td[item] = {}
				local st = io.open("lua/ai/data/"..item,"r")
				if st==nil then continue end
				local _st = st:read("*all"):split("\n")
				st:close()
				for _,tm in ipairs(_st)do
					if tm=="" then continue end
					local t = tm:split(":")
					if not t[2] then continue end
					td[item][t[1]] = {}
					for _,t2 in ipairs(t[2]:split(","))do
						if t2=="" then continue end
						table.insert(td[item][t[1]],t2)
					end
				end
				st = io.open("lua/ai/data/"..item,"w")
				if st then st:write(); st:close() end
			end
			return td
		end)
		if ok and type(td)=="table" then
			local f = io.open("lua/ai/data/AiData","w")
			if f then f:write(json.encode(td)); f:close() end
			return td
		end
		return nil
	end
end

function saveItemData(dataName)
	for s,n in pairs(sgs[dataName])do
		if not sgs.aiData[dataName][s] then sgs.aiData[dataName][s]={} end
		for _,ap in sgs.qlist(global_room:getAlivePlayers())do
			if ap:hasSkill(s,true) then
				table.insert(sgs.aiData[dataName][s],n)
				if #sgs.aiData[dataName][s]>99 then table.remove(sgs.aiData[dataName][s],1) end
				sgs[dataName][s] = 0
				break
			end
		end
	end
end

function SmartAI:askForSuit(reason)
	local callback = sgs.ai_skill_suit[reason]
	if type(callback)=="function" then callback = callback(self) end
	if type(callback)=="number" then return callback end
	return sgs.ai_skill_suit.nosfanjian(self)
end

function SmartAI:askForSkillInvoke(skill_name,data)
	skill_name = string.gsub(skill_name,"%-","_")
	local invoke = sgs.ai_skill_invoke[skill_name]
	if type(invoke)=="function" then
		invoke = invoke(self,data)
	elseif type(invoke)~="boolean" then
		invoke = sgs.Sanguosha:getSkill(skill_name)
		invoke = invoke and invoke:getFrequency()==sgs.Skill_Frequent
	end
	if sgs.jl_bingfen and math.random()>0.8 then
		if jl_bingfen1 and math.random()>0.6
		then self.player:speak(jl_bingfen1[math.random(1,#jl_bingfen1)]) end
		sgs.JLBFto = self.player
		invoke = not invoke
	end
	return invoke 
end

function SmartAI:askForChoice(skill_name,choices,data)
	local choice = sgs.ai_skill_choice[skill_name]
	if type(choice)=="function" then choice = choice(self,choices,data) end
	if type(choice)=="string" then return choice end
	choice = choices:split("+")
	table.removeOne(choice,"benghuai")
	return choice[math.random(1,#choice)]
end

function SmartAI:askForGeneral(generals, default_choice, reason)
	local selectable_generals = {}
	for _, general in ipairs(generals) do
		if not string.match(general, "^~") then
			table.insert(selectable_generals, general)
		end
	end

	if #selectable_generals == 0 then
		return default_choice or "caocao"
	end

	if reason == "for_lord" then
		return self:askforgeneralforlord(selectable_generals, default_choice)
	end

	local choice = sgs.ai_general_choice[reason]
	if type(choice) == "function" then
		choice = choice(self, selectable_generals, default_choice)
	end
	if type(choice) == "string" and choice ~= "" and table.contains(selectable_generals, choice) then
		return choice
	end

	if default_choice and default_choice ~= "" and table.contains(selectable_generals, default_choice) then
		return default_choice
	end

	return selectable_generals[math.random(1, #selectable_generals)]
end

function SmartAI:askforgeneralforlord(generals, default_choice)
	local lord = self.room:getLord()
	if not lord then
		if #generals > 0 then
			return generals[math.random(1, #generals)]
		end
		return default_choice or "caocao"
	end

	local lord_name = lord:getGeneralName()
	if lord_name and sgs.ai_general_choice_for_lord and sgs.ai_general_choice_for_lord[lord_name] then
		local choice = sgs.ai_general_choice_for_lord[lord_name]
		if type(choice) == "function" then
			choice = choice(self, generals, default_choice, lord)
		end
		if type(choice) == "string" and choice ~= "" and table.contains(generals, choice) then
			return choice
		end
	end

	local role = self.player:getRole()
	local lord_kingdom = lord:getGeneral() and lord:getGeneral():getKingdom() or ""
	local best_general, best_score = nil, -10000

	for _, general_name in ipairs(generals) do
		local score = 0
		local general = sgs.Sanguosha:getGeneral(general_name)

		if general then
			local kingdom = general:getKingdom()
			if role == "loyalist" and lord_kingdom ~= "" and (kingdom == lord_kingdom or kingdom == "god") then
				score = score + 5
			end

			local strategy_func = sgs.ai_general_choice[general_name]
			if type(strategy_func) == "function" then
				local recommend = strategy_func(self, lord, role)
				if recommend == 1 then
					score = score + 10
				elseif recommend == -1 then
					score = score - 10
				end
			end
		end

		if score > best_score then
			best_score = score
			best_general = general_name
		end
	end

	if best_general then
		return best_general
	end

	if default_choice and default_choice ~= "" and table.contains(generals, default_choice) then
		return default_choice
	end

	if #generals > 0 then
		return generals[math.random(1, #generals)]
	end

	return "caocao"
end

-- 通用卖血主公策略评分（供各包的主公选将策略复用）
function hp_loss_lord_strategy_scores(ai, generals, lord, prefer_same_kingdom)
	local role = ai.player:getRole()
	local lord_kingdom = lord and lord:getGeneral() and lord:getGeneral():getKingdom() or ""
	local general_scores = {}

	for _, general_name in ipairs(generals) do
		local score = 0
		local general = sgs.Sanguosha:getGeneral(general_name)

		if general then
			local kingdom = general:getKingdom()
			local desc = general:getSkillDescription(true) or ""

			if role == "rebel" then
				if string.find(desc, "体力流失") then score = score + 8 end
				if string.find(desc, "失去") and string.find(desc, "体力") then score = score + 6 end
			elseif role == "loyalist" then
				if string.find(desc, "回复") and string.find(desc, "体力") then score = score + 8 end
				if string.find(desc, "造成过") then score = score + 5 end
				if string.find(desc, "桃") then score = score + 4 end
				if string.find(desc, "受到伤害") then score = score - 6 end
			end

			if prefer_same_kingdom and (kingdom == lord_kingdom or kingdom == "god") and role == "loyalist" then
				score = score + 5
			end

			local strategy_func = sgs.ai_general_choice[general_name]
			if type(strategy_func) == "function" then
				local recommend = strategy_func(ai, lord, role)
				if recommend == 1 then
					score = score + 12
				elseif recommend == -1 then
					score = score - 12
				end
			end
		end

		table.insert(general_scores, {name = general_name, score = score})
	end

	return general_scores
end

-- 从评分表中选择分数最高的武将（同分随机）
function select_best_general(general_scores, default_choice)
	if not general_scores or #general_scores == 0 then
		return default_choice
	end

	table.sort(general_scores, function(a, b) return a.score > b.score end)

	local best_score = general_scores[1] and general_scores[1].score or 0
	local best_generals = {}
	for _, gs in ipairs(general_scores) do
		if gs.score == best_score then
			table.insert(best_generals, gs.name)
		else
			break
		end
	end

	if #best_generals > 0 then
		return best_generals[math.random(1, #best_generals)]
	end

	return default_choice
end

function getChoice(choices,choice_name,n)
	if type(choices)~="table" then
		choices = choices:split("+")
	end
	n = n or 1
	for _,choice in sgs.list(choices)do
		local new_choices = choice:split("=")
		if #new_choices<n then continue end
		if new_choices[n]==choice_name
		then return choice end
	end
end

function SmartAI:askForDiscard(reason,max_num,min_num,optional,equiped,pattern)
	local exchange = self.player:hasFlag("Global_AIDiscardExchanging")
	if not(optional or exchange) then sgs.throwData[reason] = (sgs.throwData[reason] or 0)+min_num end
	if type(pattern)=="string" then self:assignKeep() else pattern = "." end
	local callback = sgs.ai_skill_discard[reason]
	if type(callback)=="function" then
		callback = callback(self,max_num,min_num,optional,equiped,pattern)
		end
	local to_discard = {}
	if type(callback)=="number" then 
		if exchange or self.player:canDiscard(self.player,callback)
		then to_discard = {callback} end
	elseif type(callback)=="table" then
		for _,id in ipairs(callback)do
			if type(id)~="number" then id = id:getId() end
			if exchange or self.player:canDiscard(self.player,id)
			then table.insert(to_discard,id) end
		end
	elseif optional and equiped then
		for _,c in ipairs(self:poisonCards("e"))do
			if (exchange or self.player:canDiscard(self.player,c:getId()))
			and sgs.Sanguosha:matchExpPattern(pattern,self.player,c)
			then table.insert(to_discard,c:getId()) end
			if #to_discard>=max_num then break end
		end
	end
	if #to_discard<min_num then
		if optional then return {} end
		callback = self.player:getCards(equiped and "he" or "h")
		if exchange then
			for _,c in ipairs(self:poisonCards(callback))do
				if #to_discard>=min_num or table.contains(to_discard,c:getId()) then continue end
				table.insert(to_discard,c:getId())
			end
		end
		local temp = {}
		local sorted_cards = self:sortByKeepValue(callback,nil,not exchange and "j")
		-- 正常弃牌逻辑
		for _,c in ipairs(sorted_cards)do
			if #to_discard>=min_num or table.contains(to_discard,c:getId()) then continue end
			if sgs.Sanguosha:matchExpPattern(pattern,self.player,c) then
				if self.player:hasEquip(c) and self:loseEquipEffect() or self:getUseValue(c)<6
				then table.insert(to_discard,c:getId()) else table.insert(temp,c:getId()) end
			end
		end
		for _,id in ipairs(temp)do
			if #to_discard>=min_num or table.contains(to_discard,id) then continue end
			table.insert(to_discard,id)
		end
	end
	return to_discard
end

sgs.ai_skill_discard.gamerule = function(self,x,n)
	local discard = {}
	for _,c in ipairs(self:sortByKeepValue(self.player:getHandcards()))do
		if self.player:isCardLimited(c,sgs.Card_MethodDiscard,true) then continue end
		table.insert(discard,c:getEffectiveId())
		if #discard>=n then break end
	end
	return discard
end

function sgs.aiEffectiveEquipCards(player, kind, source)
    local cards = {}
    for _, row in ipairs(player:getEffectiveEquips()) do
        local card = sgs.Sanguosha:getCard(row.card_id)
        if card and (not kind or card:isKindOf(kind)) then
            local name = card:objectName()
            if card:isKindOf("Armor") and player:hasArmorEffect(name, source)
                or card:isKindOf("Weapon") and player:hasWeapon(name, source)
                or card:isKindOf("DefensiveHorse") and player:hasDefensiveHorse(name)
                or card:isKindOf("OffensiveHorse") and player:hasOffensiveHorse(name)
                or card:isKindOf("Treasure") and player:hasTreasure(name) then
                cards[#cards + 1] = card
            end
        end
    end
    return cards
end

function sgs.aiEquipBeneficiary(room, area_owner, id)
    for _, row in ipairs(area_owner:getEffectiveEquips()) do
        if row.card_id == id and row.area_owner == area_owner:objectName() then return area_owner end
    end
    for _, player in sgs.qlist(room:getAlivePlayers()) do
        if player:objectName() ~= area_owner:objectName() then
            for _, row in ipairs(player:getEffectiveEquips()) do
                if row.card_id == id and row.area_owner == area_owner:objectName() then return player end
            end
        end
    end
end

function sgs.aiRemainingWeaponRange(player, excluded_id)
    if not excluded_id or player:hasFlag("InfinityAttackRange") or player:hasSkill("benshi") then
        return player:getAttackRange()
    end
    local range, excluded = player:getAttackRange(false), false
    for _, row in ipairs(player:getEffectiveEquips()) do
        local card = sgs.Sanguosha:getCard(row.card_id)
        local weapon = card and card:getRealCard():toWeapon()
        if weapon then
            if row.card_id == excluded_id then excluded = true
            else range = math.max(range, weapon:getRange(player)) end
        end
    end
    return excluded and range or player:getAttackRange()
end

function SmartAI:weaponRangeAfterEquip(card)
    local owner = self.player
    local current = self:getSameEquip(card, owner)
    local equipment = owner:getEquips()
    local marker = current or (not equipment:isEmpty() and equipment:first())
    if marker then
        local beneficiary = sgs.aiEquipBeneficiary(self.room, owner, marker:getEffectiveId())
        if beneficiary and beneficiary:objectName() ~= owner:objectName() then
            return nil
        end
    end
    local remaining = sgs.aiRemainingWeaponRange(owner, current and current:getEffectiveId())
    local weapon = card:getRealCard():toWeapon()
    if not weapon or owner:hasSkill("benshi") then return remaining end
    return math.max(remaining, weapon:getRange(owner))
end

function sgs.aiCanLiuliAfterPayment(owner, target)
    local distance = owner:distanceTo(target)
    if owner:getHandcardNum()>0 and distance<=owner:getAttackRange() then return true end
    local horses = sgs.aiEffectiveEquipCards(owner, "OffensiveHorse")
    for _, equip in sgs.qlist(owner:getEquips()) do
        if not owner:isJilei(equip) then
            local id = equip:getEffectiveId()
            local range = equip:isKindOf("Weapon") and sgs.aiRemainingWeaponRange(owner, id)
                or owner:getAttackRange()
            local fixed = distance
            if #horses == 1 and horses[1]:getEffectiveId() == id then
                fixed = owner:distanceTo(target, -horses[1]:getRealCard():toHorse():getCorrect())
            end
            if fixed<=range then return true end
        end
    end
    return false
end

function aiConnect(owner)
    local equipment = sgs.aiEffectiveEquipCards(owner)
    local equipment_ids = {}
    for _, card in ipairs(equipment) do equipment_ids[#equipment_ids + 1] = card:getEffectiveId() end
    local equipment_key = table.concat(equipment_ids, "+")
    local player_name = owner:objectName()
    local cache = current_self and sgs.ai_connect_cache
    local entry = cache and cache[player_name]
    if entry and entry.equipment_key == equipment_key then return entry.connections end

    local connections, seen = {}, {}
    local function append(name)
        if not seen[name] then
            connections[#connections + 1] = name
            seen[name] = true
        end
    end
    for _, skill in sgs.qlist(owner:getVisibleSkillList(true)) do
        local name = skill:objectName()
        append(name)
        if skill:inherits("ViewAsEquipSkill") then
            local view_as = sgs.Sanguosha:getViewAsEquipSkill(name)
            local names = view_as and view_as:viewAsEquip(owner)
            for equip in (names or ""):gmatch("[^,]+") do append(equip) end
        end
    end
    local granted = owner:property("View_As_Equips_List"):toString()
    for name in (granted or ""):gmatch("[^+]+") do append(name) end
    for _, mark in ipairs(owner:getMarkNames()) do
        if owner:getMark(mark) > 0 and (mark:find("&", 1, true) or mark:find("@", 1, true)) then
            local plus = mark:find("+", 1, true)
            append(plus and mark:sub(1, plus - 1) or mark)
        end
    end
    for _, pile in ipairs(owner:getPileNames()) do
        if pile:sub(1, 1) ~= "#" and not owner:getPile(pile):isEmpty() then append(pile) end
    end
    for _, card in ipairs(equipment) do append(card:objectName()) end

    if cache then cache[player_name] = {connections = connections, equipment_key = equipment_key} end
    return connections
end

function dummy(is_dummy,et,ct)
	return {isDummy = is_dummy~=false, extra_target = et or 0, current_targets = ct or {}, to = sgs.SPlayerList()}
end


---询问无懈可击--
function SmartAI:askForNullification(trick,from,to,positive)
	if from and from:isDead() or to:isDead() or to:hasFlag("AIGlobal_NeedToWake")
	or ("snatch|dismantlement|zhujinqiyuan"):match(trick:objectName()) and to:isAllNude() then return end
	self.null_num = self:getCard("Nullification",true)
	if #self.null_num<1 or from and not self:isFriend(from) and from:hasSkill("funan")
	or self.player:getHp()<2 and self:hasSkills("jgjingmiao",self.enemies) then return end
	local null_card = self.null_num[1]
	self.null_num = #self.null_num
	if trick:isDamageCard() and positive then
		if self:needToLoseHp(to,from,trick)
		or self:canDamageHp(from,trick,to) then
			if math.random()>=1/self.null_num
			and from~=self.player and self:isEnemy(to)
			and not self:isWeak(to) then
				self:speak("null_card")
				return null_card
			end
			return nil
		elseif from and self:isFriend(to) then
			local adn = math.abs(self:ajustDamage(from,to,1,trick))
			if adn>1 or adn>=to:getHp() then return null_card end
		end
	end
	self.to = to
	self.from = from
	self.trick = trick
	self.positive = positive
	for _,ac in ipairs(aiConnect(to))do
		local can = sgs.ai_nullification[ac]
		if type(can)=="function" then
			can = can(self,trick,from,to,positive,self.null_num)
			if can then return null_card elseif can~=nil then return end
		end
	end
	local callback = sgs.ai_nullification[trick:getClassName()]
	if type(callback)=="function" then
		callback = callback(self,trick,from,to,positive,self.null_num)
		if callback then return null_card elseif callback~=nil then return end
	end
	if positive then
		if from and trick:isDamageCard() and self:isFriend(from)
		and (self:needDeath(to) or self:cantbeHurt(to,from)) then return null_card
		elseif ("snatch|dismantlement|zhujinqiyuan"):match(trick:objectName())
		and self:isEnemy(from) and sgs.ai_role[from:objectName()]~="neutral" then
			if self:isFriend(to) then--敌方拆友方威胁牌、价值牌、最后一张手牌->命中
				if to==self.player or to:containsTrick("YanxiaoCard")
				or self:getDangerousCard(to) or self:getValuableCard(to) then return null_card end
				if to:getHandcardNum()==1 and not self:needKongcheng(to) then
					if getKnownCard(to,self.player,"TrickCard,EquipCard,Slash")==1
					then return else return null_card end
				end
			elseif self:isEnemy(to) then--敌方顺手牵羊、过河拆桥敌方判定区延时性锦囊->命中
				if to:getJudgingArea():length()>0 then return null_card end
			end
		end
		if trick:isKindOf("AOE") and self:isFriend(to) then--多目标攻击性锦囊
			local lord,current = getLord(self.player),self.room:getCurrent()
			if lord and self:isFriend(lord) and self:isWeak(lord) and self:aoeIsEffective(trick,lord)
			and (lord:getSeat()-current:getSeat())%to:aliveCount()>(to:getSeat()-current:getSeat())%to:aliveCount()
			and not(self.player==to and self.player:getHp()<2 and not self:canAvoidAOE(trick)) then return end--主公
			if self.player==to and not self:canAvoidAOE(trick) then return null_card end--自己
			if self:isWeak(to) and self:aoeIsEffective(trick,to) then--队友
				if self.null_num>1 or self.player:getHp()>1 or isLord(to) and self.role=="loyalist" or self:canAvoidAOE(trick)
				or (to:getSeat()-current:getSeat())%to:aliveCount()>(self.player:getSeat()-current:getSeat())%to:aliveCount()
				then return null_card end
			end
		end
	else
		if from then
			if trick:isDamageCard() and self:isEnemy(from) and (self:needDeath(to) or self:cantbeHurt(to,from))
			or trick:targetFixed() and trick:isKindOf("SingleTargetTrick") and self:isFriend(to) then return null_card end
			if trick:isKindOf("SingleTargetTrick") and self:isFriend(from) and not self:isFriend(to) then
				if ("snatch|dismantlement|zhujinqiyuan"):match(trick:objectName()) and to:isNude()
				then else return null_card end
			end
		elseif self:isEnemy(to)
		and math.random()>1/(self.null_num+1)
		then return null_card end
	end
end

function SmartAI:getCardRandomly(who,flags,no_dis)
	if who==self.player then
		for _,c in sgs.list(self:sortByKeepValue(who:getCards(flags)))do
			local id = c:getEffectiveId()
			if not self.disabled_ids:contains(id)
			and (no_dis~=false or self.player:canDiscard(who,id))
			then return id end
		end
		return -1
	end
	local ids = {}
	for _,c in sgs.qlist(who:getCards(flags))do
		local id = c:getEffectiveId()
		if not self.disabled_ids:contains(id)
		and (no_dis~=false or self.player:canDiscard(who,id))
		then table.insert(ids,id) end
	end
	if #ids<1 then return -1 end
	local mr = math.random(1,#ids)
	local id = ids[mr]
	if sgs.Sanguosha:getCard(id):isKindOf("SilverLion")
	and who:isWounded() and self:isEnemy(who) and who:hasArmorEffect("SilverLion") then
		if mr~=#ids then id = ids[mr+1] elseif mr>1 then id = ids[mr-1] end
	end
	return id
end

function SmartAI:askForCardChosen(who,flags,reason,method)
	self.disabled_ids = self.player:getTag("cardChosenForAI"):toIntList()
	local no_dis,cid = false,-1
	if method~=sgs.Card_MethodDiscard then no_dis = true
	else sgs.throwData[reason] = (sgs.throwData[reason] or 0)+1 end
	for _,s in sgs.list(sgs.getPlayerSkillList(who))do
		cid = sgs.ai_skill_cardchosen["#"..s:objectName()]
		if type(cid)=="function" then
			cid = cid(self,who,flags,method)
			if cid then
				if type(cid)~="number" then cid = cid:getEffectiveId() end
				if not self.disabled_ids:contains(cid) then return cid end
				return cid
			end
		end
	end
	cid = sgs.ai_skill_cardchosen[string.gsub(reason,"%-","_")]
	if type(cid)=="function" then
		cid = cid(self,who,flags,method)
		if cid then
			if type(cid)~="number" then cid = cid:getEffectiveId() end
			if not self.disabled_ids:contains(cid) then return cid end
		end
	elseif type(cid)=="number" then
		sgs.ai_skill_cardchosen[string.gsub(reason,"%-","_")] = nil
		if not self.disabled_ids:contains(cid) then return cid end
	end
	if reason=="dismantlement" and sgs.getMode=="02_1v1"
	and sgs.GetConfig("1v1/Rule","Classical")=="2013" then
		local cards,jink = who:getHandcards(),nil
		for _,c in sgs.qlist(cards)do
			if self.disabled_ids:contains(c:getId()) then continue end
			if isCard("Peach",c,who) then return c:getId() end
			if isCard("Jink",c,who) then jink = c:getId() end
		end
		if jink then return jink end
		for _,c in sgs.list(self:sortByKeepValue(cards,true))do
			jink = c:getEffectiveId()
			if self.disabled_ids:contains(jink)
			then continue end
			return jink
		end
	end
	if self:isFriend(who) then
		if flags:contains("e") and (reason=="snatch" or reason=="dismantlement") then
			local id = self:getDangerousCard(who)
			if id and self:doDisCard(who,id,no_dis) then return id end
		end
		if flags:contains("j") and not(who:hasSkill("qiaobian") and who:getHandcardNum()>0) then
			local lightning,indulgence,supply_shortage
			for _,trick in sgs.list(who:getJudgingArea())do
				local id = trick:getEffectiveId()
				if self:doDisCard(who,id,no_dis) then
					if trick:isDamageCard() then lightning = id
					elseif trick:isKindOf("Indulgence") then indulgence = id
					elseif not trick:isKindOf("Disaster") then supply_shortage = id end
				end
			end
			if lightning and self:hasWizard(self.enemies) then return lightning
			elseif supply_shortage and who:getHp()>=who:getHandcardNum() then return supply_shortage
			elseif indulgence then return indulgence
			elseif supply_shortage then return supply_shortage end
		end
		if flags:contains("e") then
			cid = who:getEquips()
			cid = sgs.ais[who:objectName()]:sortByKeepValue(cid)
			for _,e in sgs.list(cid)do
				if self:doDisCard(who,e:getId(),no_dis)
				then return e:getId() end
			end
			if #cid>0 and self:loseEquipEffect(who) and self:isWeak(who)
			and self:doDisCard(who,cid[1]:getId(),no_dis)
			then return cid[1]:getId() end
		end
		if flags:contains("j") then
			for _,id in sgs.list(who:getJudgingAreaID())do
				if self:doDisCard(who,id,no_dis)
				then return id end
			end
		end
		if flags:contains("h") and who:getHandcardNum()>0 then
			-- 如果是帮友方，检查明置牌，避免拿走valuable的牌（如果是获得的话）
			if no_dis and flags:contains("h") then
				local display_cards = getDisplayCards(who, self.player)
				local display_count = #display_cards
				local unknown_count = who:getHandcardNum() - display_count
				
				-- 如果有未知牌（暗牌），优先选择未知牌
				if unknown_count > 0 then
					return self:getCardRandomly(who, "h", no_dis)
				end
				
				-- 如果都是明置牌，选择价值最低的（使用getKeepValue评估）
				if display_count > 0 then
					local low_value_cards = {}
					for _, dc in ipairs(display_cards) do
						local card_id = dc:getEffectiveId()
						if not self.disabled_ids:contains(card_id) then
							local value = sgs.ais[who:objectName()]:getKeepValue(dc)
							table.insert(low_value_cards, {card_id = card_id, value = value})
						end
					end
					
					if #low_value_cards > 0 then
						table.sort(low_value_cards, function(a, b) return a.value < b.value end)
						return low_value_cards[1].card_id
					end
				end
			end
			
			return self:getCardRandomly(who,"h",no_dis)
		end
	else
		if flags:contains("e") then
			cid = self:getDangerousCard(who)
			if cid and self:doDisCard(who,cid,no_dis)
			then return cid end
			cid = self:getValuableCard(who)
			if cid and self:doDisCard(who,cid,no_dis)
			then return cid end
			cid = who:getEquips()
			for _,e in sgs.list(sgs.ais[who:objectName()]:sortByKeepValue(cid,true))do
				if self:doDisCard(who,e:getId(),no_dis) then return e:getId() end
			end
		end
		if flags:contains("h")
		and who:getHandcardNum()<=2
		and self:doDisCard(who,"h",no_dis) then
			if who:hasSkills("jijiu|qingnang|qiaobian|jieyin|beige|buyi|manjuan")
			then return self:getCardRandomly(who,"h",no_dis) end
			
			-- 敌方手牌少，优先选择明置牌中价值高的（顺拆/过河时优先拆重要牌）
			local display_cards = getDisplayCards(who, self.player)
			if #display_cards > 0 then
				local valuable_cards = {}
				for _, dc in ipairs(display_cards) do
					local card_id = dc:getEffectiveId()
					if not self.disabled_ids:contains(card_id) then
						local value = sgs.ais[who:objectName()]:getKeepValue(dc)
						table.insert(valuable_cards, {card_id = card_id, value = value})
					end
				end
				
				if #valuable_cards > 0 then
					-- 选择价值最高的明置牌
					table.sort(valuable_cards, function(a, b) return a.value > b.value end)
					return valuable_cards[1].card_id
				end
			end
		end
		if flags:contains("j") then
			local lightning,yanxiao
			for _,trick in sgs.qlist(who:getJudgingArea())do
				local id = trick:getEffectiveId()
				if trick:isDamageCard() and self:doDisCard(who,id,no_dis) then lightning = id
				elseif trick:isKindOf("YanxiaoCard") and self:doDisCard(who,id,no_dis) then yanxiao = id end
			end
			if lightning and self:getFinalRetrial(who)>1 then return lightning
			elseif yanxiao then return yanxiao end
		end
		if flags:contains("h") and self:doDisCard(who,"h",no_dis) then
			-- 检查明置牌：如果是获得牌的情况(no_dis=true)，优先选择valuable的明置牌
			-- 如果是弃牌的情况(no_dis=false)，优先弃掉valuable的明置牌
			local display_cards = getDisplayCards(who, self.player)
			if #display_cards > 0 then
				local valuable_cards = {}
				for _, dc in ipairs(display_cards) do
					local card_id = dc:getEffectiveId()
					if not self.disabled_ids:contains(card_id) then
						-- 使用getKeepValue评估卡牌价值
						local value = sgs.ais[who:objectName()]:getKeepValue(dc)
						table.insert(valuable_cards, {card_id = card_id, value = value})
					end
				end
				
				if #valuable_cards > 0 then
					-- 如果是获得牌(顺手牵羊)，选择最valuable的
					if no_dis then
						table.sort(valuable_cards, function(a, b) return a.value > b.value end)
						return valuable_cards[1].card_id
					-- 如果是弃牌(过河拆桥)，也优先拆valuable的
					else
						table.sort(valuable_cards, function(a, b) return a.value > b.value end)
						return valuable_cards[1].card_id
					end
				end
			end
			
			-- 原有逻辑
			if who:getHandcardNum()<=2 or who:hasSkills(sgs.cardneed_skill)
			or (who:getHandcardNum()==1 and who:getHp()<=2 and self:getDefenseSlash(who)<3)
			then return self:getCardRandomly(who,"h",no_dis) end
		end
	end
	return self:getCardRandomly(who,flags,no_dis)
end

function SmartAI:doDisCard(to,flags,obtain,n)
	flags = flags or "hej"
	if not(obtain or self.player:canDiscard(to,flags)) then return end
	if type(flags)=="number" then
		if not obtain and to:hasSkill("xixiu") and to:getEquips():length()<2 and to:getEquipsId():contains(flags)
		or self.disabled_ids:contains(flags) then return end
		if self:isFriend(to) then
			if to:getEquipsId():contains(flags) then
				local beneficiary = sgs.aiEquipBeneficiary(self.room,to,flags)
				if beneficiary and self:isEnemy(beneficiary) and self:getDangerousCard(to)==flags
					and (not obtain or self.player:canGet(to,flags)) then return true end
			end
			if to:getJudgingAreaID():contains(flags) then
				flags = sgs.Sanguosha:getCard(flags)
				if flags:isKindOf("Xumou") or to:containsTrick("YanxiaoCard") or to:containsTrick("shuugakulyukou")
				or flags:isDamageCard() and self:getFinalRetrial(to)==1 then return end
				return true
			end
			return #self:poisonCards({flags},to)>0
		else
			--add
			if to:getEquipsId():contains(flags) then
				local c = sgs.Sanguosha:getCard(flags)
				if self.player:hasSkill("undershouli") or
				self.player:hasSkill("tyshouli") or
				self.player:hasSkill("shouli")

				then
					if c:isKindOf("Horse") then
						return
					end
				end
			end

			if to:getJudgingAreaID():contains(flags) then
				flags = sgs.Sanguosha:getCard(flags)
				if flags:isKindOf("Xumou") then return end
				if flags:isDamageCard() and self:getFinalRetrial(to)>1
				or flags:isKindOf("YanxiaoCard") then return true end
			elseif to:getEquipsId():contains(flags)
			and (self:loseEquipEffect(to) or to:getMark("&dev_die")>0)
			then return end
			if #self.enemies>1 and not to:hasFlag("CurrentPlayer")
			and to:hasSkill("zaoxian",true) then return end

			return #self:poisonCards({flags},to)<1
		end
	else
		n = n or 1
		local is_friend = self:isFriend(to)
		if not is_friend and #self.enemies>1 and not to:hasFlag("CurrentPlayer")
		and to:hasSkill("zaoxian",true) then return end
		if flags:contains("e") then
			if not obtain and to:hasSkill("xixiu") and to:getCards(flags):length()<2 and to:getEquips():length()==1 then return end
			if is_friend then
				if #self:poisonCards("e",to)>=n/2
				then return true end
			else
				if flags=="he" then
					if to:hasEquip() then
						if to:getHandcardNum()<=n/2 and (self:loseEquipEffect(to) or to:getMark("&dev_die")>0)
						then return end
					else
						if to:getHandcardNum()<=n and self:needKongcheng(to)
						or self:getLeastHandcardNum(to)>=n then return end
					end
					return to:getCardCount()>n/2
				end
				if not obtain and #self.enemies>1 and to:hasSkill("lirang") then return end
				if #self:poisonCards("e",to)<to:getEquips():length()
				and not(self:loseEquipEffect(to) or to:getMark("&dev_die")>0)
				then return true end
			end
		end
		if flags:contains("h") and to:getHandcardNum()>0 then
			if is_friend then
				if to:getHandcardNum()<=n and self:needKongcheng(to)
				or not obtain and to:hasSkill("lirang") and #self:getFriends(to,true)>0
				or self:getLeastHandcardNum(to)>=n then return true end
			else
				if not self:needKongcheng(to)
				or self:getLeastHandcardNum(to)<n
				then return true end
			end
		end
		if flags:contains("j") then
			if is_friend then
				return #self:poisonCards("j",to)>0
			else
				for _,j in sgs.qlist(to:getJudgingAreaID())do
					if self:doDisCard(to,j,obtain)
					then return true end
				end
			end
		end
	end
end

function sgs.ai_skill_cardask.nullfilter(self,data,pattern,target)
	if self.player:getHp()>2 and self:needBear() then return "." end
	local effect = type(data)=="userdata" and data:toCardEffect()
	if effect and effect.card then
		if effect.card:hasFlag("nosjiefan-slash")
		and self:isFriend(self.room:getTag("NosJiefanTarget"):toPlayer())
		and not self:isEnemy(self.room:findPlayerBySkillName("nosjiefan"))
		then return "." end
	end
	if target then
		if self.player:getRole()=="lord" and target:hasSkill("guagu")
		or self:ajustDamage(target,nil,1,effect and effect.card)==0 or self:needDeath()
	or sgs.ai_role[target:objectName()]=="rebel" and self.role=="rebel" and self.player:hasFlag("AI_doNotSave")
		or self:needToLoseHp(self.player,target,effect and effect.card)
	then return "." end
end
end


function SmartAI:askForCard(pattern,prompt,data,method)
	local request_pattern = pattern
	local compulsive,parsed = pattern:endsWith("!"),prompt:split(":")
	if compulsive then pattern = string.sub(pattern,1,-2) end
	local cardsview_context = {
		reason = method==sgs.Card_MethodResponse
			and sgs.CardUseStruct_CARD_USE_REASON_RESPONSE
			or sgs.CardUseStruct_CARD_USE_REASON_RESPONSE_USE,
		pattern = request_pattern,
		prompt = prompt,
		method = method
	}
	local callback = type(data)=="userdata" and data:toCardEffect()
	if callback and callback.from and not compulsive and callback.card:isDamageCard()
	and self:canDamageHp(callback.from,callback.card) then return "." end
	if callback and callback.from and not compulsive and callback.card:isDamageCard()
	and self:needToLoseHp(self.player,callback.from,callback.card) then return "." end
	if #parsed>=2 then
		for _,p in sgs.qlist(self.room:getPlayers())do
			if p:getGeneralName()==parsed[2] or p:objectName()==parsed[2]
			then self.target = p break end
		end
		if #parsed>=3 then
			for _,p in sgs.qlist(self.room:getPlayers())do
				if p:getGeneralName()==parsed[3] or p:objectName()==parsed[3]
				then self.target2 = p break end
			end
		end
	end
	callback = sgs.ai_skill_cardask[parsed[1]]
	if type(callback)=="function" then
		callback = callback(self,data,pattern,self.target,self.target2,parsed[4],parsed[5])
		--add
		if type(callback)=="number" or type(callback)=="string" then
			if not(compulsive and callback==".") then
				local should_discard = false
				if type(callback)=="number" then
					if self.player:isCardLimited(sgs.Sanguosha:getCard(callback),method) then 
						if compulsive then 
							should_discard = true 
						else 
							return "." 
						end
					end
				elseif type(callback)=="string" then
					if callback=="." then
						return callback
					end
					local checklist = sgs.Card_Parse(callback)
					if not checklist then
						if compulsive then 
							should_discard = true 
						else 
							return "." 
						end
					end
					if(checklist:isKindOf("DummyCard") and checklist:subcardsLength()==1) then
						checklist = sgs.Sanguosha:getCard(checklist:getEffectiveId())
					end
					if (checklist:isVirtualCard()) then
						for _, id in sgs.qlist(checklist:getSubcards()) do
							if self.player:isCardLimited(sgs.Sanguosha:getCard(id),method) then 
								if compulsive then 
									should_discard = true 
								else 
									return "." 
								end
							end
						end
					else
						if self.player:isCardLimited(sgs.Sanguosha:getCard(checklist:getId()),method) then 
							if compulsive then 
								should_discard = true 
							else 
								return "." 
							end
						end
					end
				end
				if not should_discard then
					return callback
				end
			end
		elseif type(callback)=="boolean" then
			if callback then compulsive = true
			elseif not compulsive and callback==false
			then return "." end
		end
	end
	if (method==sgs.Card_MethodUse or method==sgs.Card_MethodResponse)
	and sgs.ai_skill_cardask.nullfilter(self,data,pattern,self.target)~="." then
		local place_pattern = pattern:split("|")
		local card_source = "he"
		if #place_pattern >= 4 and place_pattern[4] then
			local places = place_pattern[4]:split(",")
			if #places == 1 then
				if places[1] == "hand" then
					card_source = "h"
				elseif places[1] == "equipped" then
					card_source = "e"
				end
			end
		end
		parsed = {}
		for _,c in ipairs(self:addHandPile(card_source))do
			callback = c:isKindOf("Slash") and "Slash" or c:getClassName()
			if table.contains(parsed,callback) then continue end
			if pattern:contains(c:objectName()) or sgs.Sanguosha:matchPattern(pattern,self.player,c)
			then table.insert(parsed,callback) end
		end
		for cn,pn in pairs(patterns(true))do
			if table.contains(parsed,cn) then continue end
			callback = dummyCard(pn)
			if callback then
				if pattern:contains(pn) or sgs.Sanguosha:matchPattern(pattern,self.player,callback)
				then table.insert(parsed,cn) end
			end
		end
		for _,cn in ipairs(parsed)do
			for _,c in ipairs(self:getCard(cn,true,cardsview_context))do
				callback = c
				if c:getTypeId()<1 then
					callback = dummyCard(cn)
					if callback then
						callback:setSkillName(c:getSkillName())
						if not c:willThrow() then callback:addSubcards(c:getSubcards()) end
						if self.player:isCardLimited(callback,method) then continue end
					else continue end
					end
				if sgs.Sanguosha:matchPattern(pattern,self.player,callback) then
					local request = self.cardsview_requests and self.cardsview_requests[c]
					return c:toString(),request
				end
			end
		end
	end
	if compulsive then
		local place_pattern = pattern:split("|")
		local card_source = "he"
		if #place_pattern >= 4 and place_pattern[4] then
			local places = place_pattern[4]:split(",")
			if #places == 1 then
				if places[1] == "hand" then
					card_source = "h"
				elseif places[1] == "equipped" then
					card_source = "e"
				end
			end
		end
		for _,c in ipairs(self:sortByKeepValue(self:addHandPile(card_source)))do
			if sgs.Sanguosha:matchPattern(pattern,self.player,c)
			and not self.player:isCardLimited(c,method)
			then return c:toString() end
		end
	end
	return "."
end

for cn,name in pairs(patterns(true))do
	sgs.ai_skill_use[name] = function(self,prompt,method)
		for _,c in ipairs(self:getCard(cn,true))do
			local dc = c
			if c:getTypeId()<1 then
				dc = c:toString():split(":")
				dc = dummyCard(dc[#dc])
				if dc then
					if not c:willThrow() then dc:addSubcards(c:getSubcards()) end
					if self.player:isLocked(dc) then continue end
				end
			end
			if dc then
				local d = self:aiUseCard(dc)
				if d.card then
					if dc:canRecast() and d.to:length()<1
					and method~=sgs.Card_MethodRecast
					then continue end
					dc = {}
					for _,p in sgs.list(d.to)do
						table.insert(dc,p:objectName())
					end
					return c:toString().."->"..table.concat(dc,"+")
				end
			end
		end
	end
	sgs.ai_skill_use[cn] = function(self,prompt,method)
		for _,c in ipairs(self:getCard(cn,true))do
			local dc = c
			if c:getTypeId()<1 then
				dc = c:toString():split(":")
				dc = dummyCard(dc[#dc])
				if dc then
					if not c:willThrow() then dc:addSubcards(c:getSubcards()) end
					if self.player:isLocked(dc) then continue end
				end
			end
			if dc then
				local d = self:aiUseCard(dc)
				if d.card then
					if dc:canRecast() and d.to:length()<1
					and method~=sgs.Card_MethodRecast
					then continue end
					dc = {}
					for _,p in sgs.list(d.to)do
						table.insert(dc,p:objectName())
					end
					return c:toString().."->"..table.concat(dc,"+")
				end
			end
		end
	end
end

sgs.armorName = {}

for id=0,sgs.Sanguosha:getCardCount()-1 do
	local c = sgs.Sanguosha:getEngineCard(id)
	if c:isDamageCard() then sgs.dynamic_value.damage_card[c:getClassName()] = true
	elseif c:targetFixed() then sgs.dynamic_value.benefit[c:getClassName()] = true end
	if c:isKindOf("Weapon") then sgs.weapon_range[c:getClassName()] = c:toWeapon():getRange()
	elseif c:isKindOf("Armor") then sgs.armorName[c:objectName()] = true end
	sgs.ai_skill_use[c:toString()] = function(self,prompt,method,pattern)
		local dc = sgs.Sanguosha:getCard(id)
		if self.player:isLocked(dc) then return "." end
		local d = self:aiUseCard(dc)
		if d.card then
			if dc:canRecast() and d.to:length()<1
			and method~=sgs.Card_MethodRecast
			then return "." end
			local c_tos = {}
			for _,p in sgs.list(d.to)do
				table.insert(c_tos,p:objectName())
			end
			return dc:toString().."->"..table.concat(c_tos,"+")
		end
	end
end

function SmartAI:askForUseCard(pattern,prompt,method,request)
	if request and not request:isValid() then return end
	local func = sgs.ai_skill_use[pattern]
	local compulsive = pattern:endsWith("!")
	if compulsive then pattern = string.sub(pattern,1,-2) end
	if type(func)=="function" then
		local tofunc = func(self,prompt,method,pattern,request)
		if request and type(tofunc)=="table"
		or type(tofunc)=="string" and not(compulsive and tofunc==".")
		then return tofunc end
	end
	if sgs.cardEffect and not(compulsive or pattern:startsWith("@")) then
		local effect = sgs.cardEffect
		if effect.card and string.find(prompt,effect.card:objectName()) and effect.card:isDamageCard()
		and effect.from and effect.to==self.player and self:canDamageHp(effect.from,effect.card)
		then return "." end
	end
	func = sgs.ai_skill_use[prompt:split(":")[1]]
	if type(func)=="function" then
		local tofunc = func(self,prompt,method,pattern,request)
		if request and type(tofunc)=="table"
		or type(tofunc)=="string" and not(compulsive and tofunc==".")
		then return tofunc end
	end
	if request then return end
	if pattern:startsWith("@") or method~=sgs.Card_MethodUse then return "." end
	local cns = {}
	for _,c in ipairs(self:addHandPile("he"))do
		local cn = c:isKindOf("Slash") and "Slash" or c:getClassName()
		if table.contains(cns,cn) then continue end
		if pattern:contains(c:objectName()) or sgs.Sanguosha:matchExpPattern(pattern,self.player,c)
		then table.insert(cns,cn) end
	end
	for cn,pn in pairs(patterns(true))do
		if table.contains(cns,cn) then continue end
		local dc = dummyCard(pn)
		if dc then
			if pattern:contains(pn) or sgs.Sanguosha:matchExpPattern(pattern,self.player,dc)
			then table.insert(cns,cn) end
		end
	end
	for _,pn in ipairs(cns)do
		for _,c in ipairs(self:getCard(pn,true))do
			if c:getTypeId()<1 then
				func = dummyCard(pn)
				if func then
					func:setSkillName(c:getSkillName())
					if not c:willThrow() then func:addSubcards(c:getSubcards()) end
					if self.player:isLocked(func) then continue end
				else continue end
			else func = c end
			if sgs.Sanguosha:matchExpPattern(pattern,self.player,func) then
				local d = self:aiUseCard(func)
				if d.card then
					if func:canRecast() and d.to:length()<1
					and method~=sgs.Card_MethodResponse
					then continue end
					local tos = {}
					for _,p in sgs.qlist(d.to)do
						table.insert(tos,p:objectName())
					end
					return c:toString().."->"..table.concat(tos,"+")
				end
			end
		end
	end
	return "."
end

function SmartAI:askForAG(card_ids,refusable,reason)
	if #card_ids<1 then return -1 end
	local cardchosen = sgs.ai_skill_askforag[string.gsub(reason,"%-","_")]
	if type(cardchosen)=="function" then cardchosen = cardchosen(self,card_ids) end
	if type(cardchosen)=="number" then
		if table.contains(card_ids,cardchosen) then return cardchosen
		elseif refusable then return -1 end
	end
	if refusable and reason=="xinzhan" then
		cardchosen = self.player:getNextAlive()
		if self:isFriend(cardchosen) and cardchosen:containsTrick("indulgence")
		and not cardchosen:containsTrick("YanxiaoCard")
		then if #card_ids==1 then return -1 end end
		for _,id in sgs.list(card_ids)do
			if sgs.Sanguosha:getCard(id):isKindOf("Shit")
			then else return id end
		end
		return -1
	end
	for _,id in sgs.list(card_ids)do
		if isCard("Peach",id,self.player)
		then return id end
	end
	for _,id in sgs.list(card_ids)do
		if isCard("Indulgence",id,self.player)
		and not(self:isWeak() and self:getCardsNum("Jink")<1)
		then return id end
		if isCard("AOE",id,self.player)
		and not(self:isWeak() and self:getCardsNum("Jink")<1)
		then return id end
	end
	return sgs.ai_skill_askforag.amazing_grace(self,card_ids)
end

sgs.ai_skill_askforag.AgCardsToName = function(self,card_ids)
	for _,id in sgs.list(card_ids)do
		if self.ACTN==sgs.Sanguosha:getCard(id):objectName()
		then return id end
	end
end

function SmartAI:askForCardShow(requestor,reason)
	local func = sgs.ai_cardshow[reason]
	if func then
		func = func(self,requestor)
		if func then return func end
	end
	return self.player:getRandomHandCard()
end

function sgs.ai_cardneed.bignumber(to,card,self)
	if not self:willSkipPlayPhase(to) and self:getUseValue(card)<6
	then return card:getNumber()>10 end
end

function sgs.ai_cardneed.equip(to,card,self)
	if not self:willSkipPlayPhase(to) then
		return card:isKindOf("EquipCard")
	end
end

function sgs.ai_cardneed.weapon(to,card,self)
	if not self:willSkipPlayPhase(to) then
		return card:isKindOf("Weapon")
	end
end
function sgs.ai_cardneed.slash(to,card,self)
	if not self:willSkipPlayPhase(to) then
		return (isCard("Slash", card, to) and getKnownCard(to, self.player,"Slash", true) == 0)
	end
end

-- Only the built-in iterators over native seats can be replaced by a
-- single read. A package's relation predicate may even change the seats.
local seatList, seatQList, seatTable, seatInsert = sgs.list, sgs.qlist, sgs.QList2Table, table.insert
local baseIPairs, seatFloor = ipairs, math.floor
local function nativeSeats(room, from, to)
	return type(room)=="userdata" and type(from)=="userdata" and type(to)=="userdata"
		and sgs.qlist==seatQList and sgs.list==seatList and sgs.QList2Table==seatTable
		and ipairs==baseIPairs and table.insert==seatInsert
end

local function intervalNames(room, players, origin, destination, count)
	if room.aliveNamesBetweenSeats then return room:aliveNamesBetweenSeats(origin,destination) end
	local names, span = {}, (destination-origin)%count
	for _,p in sgs.qlist(players or room:getAlivePlayers())do
		if (p:getSeat()-origin)%count<span then names[#names+1] = p:objectName() end
	end
	return names
end

function SmartAI:getEnemyNumBySeat(from,to,target,include_neutral)
	if keep_profile then keep_profile.enemy_seats=keep_profile.enemy_seats+1 end
	local players = self.room:getAlivePlayers()
	local destination, origin, count = to:getSeat(), from:getSeat(), players:length()
	local to_seat,enemynum = (destination-origin)%count,0
	target = target or from
	if count>=16 and type(players)=="userdata" and nativeSeats(self.room,from,to) then
		if to_seat==0 then return enemynum end
		local friends, key, own = relationScan(self, target, true, count)
		local enemies = friends and relationNames(self.enemies)
		if enemies then
			if keep_profile then keep_profile.enemy_indexed=keep_profile.enemy_indexed+1 end
			-- Here the fixed target is the FIRST argument of isEnemy.
			-- Equality compares its friendship to the other seat's hostility.
			local friendly = friends[key]==true
			enemies[own] = nil
			for _,id in ipairs(intervalNames(self.room,players,origin,destination,count))do
				if id~=key and (friendly==(enemies[id]==true)
				or include_neutral and friendly~=(friends[id]==true)) then
					enemynum = enemynum+1
				end
			end
			return enemynum
		end
	end
	for _,p in sgs.qlist(players)do
		if (p:getSeat()-from:getSeat())%players:length()<to_seat
		and (self:isEnemy(target,p) or include_neutral and not self:isFriend(target,p))
		then enemynum = enemynum+1 end
	end
	return enemynum
end

function SmartAI:getFriendNumBySeat(from,to)
	if keep_profile then keep_profile.friend_seats=keep_profile.friend_seats+1 end
	local friendnum = 0
	local count = nativeSeats(self.room,from,to) and self.room:alivePlayerCount()
	if count and count>=16 then
		local friends, key = relationScan(self, from, false, count)
		if friends then
			if keep_profile then keep_profile.friend_indexed=keep_profile.friend_indexed+1 end
			-- isFriend(from,p) compares two booleans, including false == false
			-- for two non-friends. This is not an enemy lookup.
			local friendly = friends[key]==true
			for _,id in ipairs(intervalNames(self.room,nil,from:getSeat(),to:getSeat(),count))do
				if friendly==(friends[id]==true) then friendnum = friendnum+1 end
			end
			return friendnum
		end
	end
	local players = sgs.QList2Table(self.room:getAlivePlayers())
	for _,p in sgs.list(players)do
		if self:isFriend(from,p) and (p:getSeat()-from:getSeat())%#players<(to:getSeat()-from:getSeat())%#players
		then friendnum = friendnum+1 end
	end
	return friendnum
end

function SmartAI:getNumBySeat(from,to)
	if keep_profile then keep_profile.plain_seats=keep_profile.plain_seats+1 end
	if nativeSeats(self.room,from,to) and math.floor==seatFloor and self.room.aliveSeatCountBetween then
		if keep_profile then keep_profile.plain_indexed=keep_profile.plain_indexed+1 end
		-- The old Lua counter is integral; SWIG exposes C++ int as lua_Number.
		local num = math.floor(self.room:aliveSeatCountBetween(from:getSeat(),to:getSeat()))
		return num
	end
	local players,num = sgs.QList2Table(self.room:getAlivePlayers()),0
	for _,p in sgs.list(players)do
		if (p:getSeat()-from:getSeat())%#players<(to:getSeat()-from:getSeat())%#players
		then num = num+1 end
	end
	return num
end

function SmartAI:needKongcheng(player,keep)
	player = player or self.player
	if keep then
		return player:getHandcardNum()<1
		and (player:hasSkill("kongcheng") or player:hasSkill("zhiji") and player:getMark("zhiji")<1
		or player:hasSkill("mobilezhiji") and player:getMark("mobilezhiji")<1 or player:hasSkill("olzhiji") and player:getMark("olzhiji")<1)
	end
	if not player:hasFlag("stack_overflow_xiangle")
	and player:getHandcardNum()>0 and player:hasSkill("beifa")
	and sgs.ais[player:objectName()]:aiUseCard(dummyCard()).card
	then return true end
	if player:getHandcardNum()>0 and not self:hasLoseHandcardEffective(player) then return true end
	if player:getMark("zhiji")<1 and player:hasSkill("zhiji") then return true end
	if player:getMark("mobilezhiji")<1 and player:hasSkill("mobilezhiji") then return true end
	if player:getMark("olzhiji")<1 and player:hasSkill("olzhiji") then return true end
	if player:getPhase()==sgs.Player_Play and player:hasSkill("shude") then return true end
	--add
	if player:hasSkill("LuaJuejing") and player:getMark("LuaJuejing") < 1 then return true end
	if player:hasSkill("meizlsecanhui") and player:getMark("@meizlsejidu") > 0 then return true end
	if player:hasSkill("meizlsebaonu") and player:getMark("@meizlsebaonu") == 0 then return true end
	if player:hasSkill("y_kongzhen") then return true end
	if player:hasSkill("kezhuanmanjuan") then return true end
	if player:hasSkill("sr_ruya") and player:getPhase() == sgs.Player_Play then return true end
	if player:hasSkill("kezhiji") and player:getMark("kezhiji") == 0 and player:getHandcardNum()<=1 then return true end
	if player:hasSkill("s_w_longnu") and player:getMark("s_w_longnu") == 0 and player:getHandcardNum()<=1 then return true end
	if player:hasSkill("s3_xiaohu") and player:getMark("s3_xiaohu") == 0 and player:getHandcardNum()<=1 then return true end
	
	return player:hasSkills(sgs.need_kongcheng)
end

function SmartAI:needToThrowLastHandcard(player,handnum)
	handnum = handnum or 1
	player = player or self.player
	if player:getHandcardNum()>handnum then return false end
	return player:hasSkill("kongcheng")
	or player:hasSkill("zhiji") and player:getMark("zhiji")<1
	or player:hasSkill("mobilezhiji") and player:getMark("mobilezhiji")<1
	or player:hasSkill("olzhiji") and player:getMark("olzhiji")<1
end



function SmartAI:getLeastHandcardNum(player)
	local least = 0
	player = player or self.player
	
	-- Core leastHandcard skills (before --add)
	if player:hasSkills("lianying|noslianying|kezhuanmanjuan") then least = 1 end
	if least<1 and self:hasSkills("shoucheng",self:getFriends(player)) then least = 1 end
	if least<math.min(2,player:getLostHp()) and player:hasSkill("shangshi") then least = math.min(2,player:getLostHp()) end
	if least<player:getLostHp() and player:hasSkill("nosshangshi") then least = player:getLostHp() end

	-- Check extended getLeastHandcardNum skills through table
	for _, s in ipairs(aiConnect(player)) do
		local skill_func = sgs.ai_getLeastHandcardNum_skill[s]
		if type(skill_func) == "function" then
			local result = skill_func(self, player, least)
			if type(result) == "number" and result > least then
				least = result
			end
		end
	end
	
	return least
end


function SmartAI:hasLoseHandcardEffective(player,num)
	player = player or self.player
	num = num or player:getHandcardNum()
	return num>self:getLeastHandcardNum(player)
end

-- 出殺無次數限制（任何技能，不靠技能名單）；國戰只計明置來源，連弩的大額次數不算
function SmartAI:hasUnlimitedSlash(player)
	return sgs.Sanguosha:hasResidueUnlimited(player or self.player, dummyCard())
end

function SmartAI:hasCrossbowEffect(player)
	player = player or self.player
	if self:hasUnlimitedSlash(player)
	or player:hasWeapon("crossbow") then return true end
	-- 下面是 已知殺數 × 敵人數 次 correctCardTarget, 每次都要跑全部 TargetMod 技能的 Lua 回呼;
	-- getUseValue 對每張殺都會問一次, 手牌多時成為平方級熱點。結果在同一個 event 內不變, 故快取。
	local cache = sgs.ai_crossbow_cache
	local key = self.player:objectName().."|"..player:objectName()
	if cache and cache[key]~=nil then return cache[key] end
	local num,tps,list = 0,self:getEnemies(player),{}
	for _,kc in ipairs(getKnownCards(player,self.player,"&he"))do
		local s = isCard("Slash",kc,player)
		if s then table.insert(list,s) end
	end
	local slashs = #list
	-- 手牌多時降級為近似: 超過 6 張已知殺只抽 6 張 (先每種 類別/花色/轉化技能 各取一張, 再依序補足),
	-- 敵人仍全數計算。只對點數、個別卡牌或未抽到的組合生效的出殺次數技能, 結果可能與逐張計算不同。
	local limit = 6
	if slashs>limit then
		local picked,seen,sample = {},{},{}
		for i,s in ipairs(list)do
			local g = s:getClassName().."|"..s:getSuitString().."|"..s:getSkillName()
			if not seen[g] and #sample<limit then
				seen[g] = true
				picked[i] = true
				table.insert(sample,s)
			end
		end
		for i,s in ipairs(list)do
			if #sample>=limit then break end
			if not picked[i] then table.insert(sample,s) end
		end
		list = sample
	end
	for _,s in ipairs(list)do
		for _,p in ipairs(tps)do
			num = num+sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_Residue,player,s,p)
		end
	end
	local result = num>#list/2
	if cache then cache[key] = result end
	return result
end

function SmartAI:getCardNeedPlayer(cards,include_self,tos)
	cards = cards or self.player:getHandcards()
	tos = tos or include_self and self.room:getAlivePlayers() or self.room:getOtherPlayers(self.player)
	tos = sgs.QList2Table(tos)	
	if #tos<1 then return end
	
	local pcs = self:poisonCards(cards)
	
	local friends = {}
	for _,p in sgs.list(tos)do
		local exclude = self:needKongcheng(p) or self:willSkipPlayPhase(p)
		if	p:getHp()-p:getHandcardNum()>=3 or p:hasSkills("keji|qiaobian|shensu")
		or p:getRole()=="lord" and self:isWeak(p) and self:getEnemyNumBySeat(self.player,p)>=1
		then exclude = false end
		local pl = self:objectiveLevel(p)
		if pl<=-2 and not hasManjuanEffect(p) and not exclude
		then table.insert(friends,p)
		elseif pl>=0 then
			for _,c in sgs.list(pcs)do
				if c:getTypeId()<3 then return c,p end
			end
		end
	end

	local AssistTarget = self:AssistTarget()
	if AssistTarget and (self:needKongcheng(AssistTarget,true) or self:willSkipPlayPhase(AssistTarget) or AssistTarget:hasSkill("manjuan"))
	then AssistTarget = nil end

	if self.role~="renegade" then
		local R_num = sgs.playerRoles.renegade
		if R_num>0 and #friends>R_num then
			local k,temp_friends,new_friends = 0,{},{}
			for _,p in sgs.list(friends)do
				if k<R_num and sgs.explicit_renegade and sgs.ai_role[p:objectName()]=="renegade" then
					k = k+1
					if AssistTarget and p:objectName()==AssistTarget:objectName() then AssistTarget = nil end
				else table.insert(temp_friends,p) end
			end
			if k==R_num then
				friends = temp_friends
			else
				local cmp = function(a,b)
					local ar_value,br_value = sgs.roleValue[a:objectName()]["renegade"],sgs.roleValue[b:objectName()]["renegade"]
					local al_value,bl_value = sgs.roleValue[a:objectName()]["loyalist"],sgs.roleValue[b:objectName()]["loyalist"]
					return ar_value>br_value or ar_value==br_value and al_value>bl_value
				end
				table.sort(temp_friends,cmp)
				for _,p in sgs.list(temp_friends)do
					if k<R_num and sgs.roleValue[p:objectName()]["renegade"]>0 then
						if AssistTarget and p:objectName()==AssistTarget:objectName()
						then AssistTarget = nil end
						k = k+1
					else table.insert(new_friends,p) end
				end
				friends = new_friends
			end
		end
	end
	local specialnum = 0
	-- special move between liubei and xunyu and huatuo
	for _,p in sgs.list(friends)do
		if p:hasSkill("jieming") or p:hasSkill("jijiu")
		then specialnum = specialnum+1 end
		for _,c in sgs.list(pcs)do
			if c:getTypeId()>2 then return c,p end
		end
	end
	if specialnum>1 and self.player:getPhase()==sgs.Player_Play
	and self.player:hasSkill("nosrende") then
		local xunyu = self.room:findPlayerBySkillName("jieming")
		local keptslash,cardtogivespecial = 0,{}
		for _,c in sgs.list(cards)do
			if isCard("Slash",c,self.player) then
				if xunyu and self.player:canSlash(xunyu)
				and self:slashIsEffective(c,xunyu) then keptslash = keptslash+1 end
				if keptslash>0 then table.insert(cardtogivespecial,c) end
			elseif isCard("Duel",c,self.player)
			then table.insert(cardtogivespecial,c) end
		end
		local redcardnum = 0
		for _,c in sgs.list(cardtogivespecial)do
			if c:isRed() then redcardnum = redcardnum+1 end
		end
		local huatuo = self.room:findPlayerBySkillName("jijiu")
		if redcardnum>0 and xunyu and huatuo
		and self.player:getHandcardNum()>#cardtogivespecial then
			for _,c in sgs.list(cardtogivespecial)do
				if c:isRed() then return c,huatuo end
				return c,xunyu
			end
		end
	end

	self:sort(friends)
	local cardtogive,keptjink = {},0
	for _,acard in sgs.list(cards)do
		if isCard("Jink",acard,self.player)
		and keptjink<1 then keptjink = keptjink+1
		else table.insert(cardtogive,acard) end
		for _,friend in sgs.list(friends)do
			if friend:getHandcardNum()<3 and self:isWeak(friend) then
				if acard:isKindOf("Shit") then
				elseif isCard("Peach,Analeptic",acard,friend)
				or isCard("Jink",acard,friend) and self:getEnemyNumBySeat(self.player,friend)>0
				then return acard,friend end
			end
		end
	end

	if self.player:isWounded() and self:getNosRendeGiven()<2 and self.player:hasSkill("nosrende") then
		if self.player:getHandcardNum()<2 and self:getNosRendeGiven()<1 then return end
	end
	if self.player:isWounded() and self.player:getMark("rende")<2
	and self.player:hasSkill("rende") and not self.player:hasUsed("RendeCard") then
		if self.player:getHandcardNum()<2 and self.player:getMark("rende")<1 then return end

		if (self.player:getHandcardNum()==2 and self.player:getMark("rende")==0
		or self.player:getHandcardNum()==1 and self.player:getMark("rende")==1)
		and self:getOverflow()<=0 then
			for _,enemy in sgs.list(self.enemies)do
				if enemy:hasWeapon("GudingDlade")
				and (enemy:canSlash(self.player) or enemy:hasSkill("shensu") or enemy:hasSkills("wushen|olwushen") or enemy:hasSkill("jiangchi")) then return end
				if enemy:canSlash(self.player,nil,true) and enemy:hasSkill("nosqianxi") and enemy:distanceTo(self.player)==1 then return end
			end
		end
	end

	-- Armor,DefensiveHorse
	for _,friend in sgs.list(friends)do
		if friend:getHp()<=2 and friend:faceUp() then
			for _,hcard in sgs.list(cards)do
				if hcard:isKindOf("Armor") and not friend:getArmor() and not friend:hasSkills("yizhong|bazhen")
				or hcard:isKindOf("DefensiveHorse") and not friend:getDefensiveHorse()
				then return hcard,friend end
			end
		end
	end

	-- jijiu,jieyin
	cards = self:sortByUseValue(cards,true)
	for _,friend in sgs.list(friends)do
		if friend:getHandcardNum()<4 and friend:hasSkills("jijiu|jieyin") then
			for _,h in sgs.list(cards)do
				if h:isRed() and friend:hasSkill("jijiu")
				or friend:hasSkill("jieyin")
				then return h,friend end
			end
		end
	end

	--Crossbow
	for _,friend in sgs.list(friends)do
		if friend:getHandcardNum()>=2 and friend:hasSkills("longdan|ollongdan|wusheng|tenyearwusheng|keji|chixin")
		and not self:hasCrossbowEffect(friend) then
			for _,hcard in sgs.list(cards)do
				if hcard:isKindOf("Crossbow")
				then return hcard,friend end
			end
		end
	end

	for _,friend in sgs.list(friends)do
		if getKnownCard(friend,self.player,"Crossbow")>0 then
			for _,p in sgs.list(self.enemies)do
				if friend:distanceTo(p)<=1
				and self:isGoodTarget(p,self.enemies,dummyCard()) then
					for _,hcard in sgs.list(cards)do
						if isCard("Slash",hcard,friend)
						then return hcard,friend end
					end
				end
			end
		end
	end
	local cmpByAction = function(a,b)
		return a:objectName()~=b:objectName() and a:getRoom():getFront(a,b)==a
	end
	table.sort(friends,cmpByAction)
	-- This section can only return a weapon or offensive horse from cardtogive.
	-- Without one, the friend/enemy damage and range scans cannot select a card.
	local has_range_gift = false
	for _,hcard in sgs.list(cardtogive)do
		if hcard:isKindOf("Weapon") or hcard:isKindOf("OffensiveHorse") then
			has_range_gift = true
			break
		end
	end
	for _,friend in sgs.list(friends)do
		if has_range_gift and friend:faceUp() then
			local can_slash = false
			for _,p in sgs.list(self.enemies)do
				if friend:distanceTo(p)<=friend:getAttackRange() and self:isGoodTarget(p,self.enemies,dummyCard())
				then can_slash = true break end
			end
			if not can_slash then
				local flag = string.format("weapon_done_%s_%s",self.player:objectName(),friend:objectName())
				for _,p in sgs.list(self.enemies)do
					if friend:distanceTo(p)>friend:getAttackRange()
					and self:isGoodTarget(p,self.enemies,dummyCard()) then
						for _,hcard in sgs.list(cardtogive)do
							if hcard:isKindOf("Weapon") and friend:distanceTo(p)<=friend:getAttackRange()+(sgs.weapon_range[hcard:getClassName()] or 0)
							and not friend:getWeapon() and not friend:hasFlag(flag) then
								friend:setFlags(flag)
								return hcard,friend
							end
							if hcard:isKindOf("OffensiveHorse") and friend:distanceTo(p)<=friend:getAttackRange()+1
							and not friend:getOffensiveHorse() and not friend:hasFlag(flag) then
								friend:setFlags(flag)
								return hcard,friend
							end
						end
					end
				end
			end
		end
	end

	local cmpByNumber = function(a,b)
		return a:getNumber()>b:getNumber()
	end
	table.sort(cardtogive,cmpByNumber)

	for _,friend in sgs.list(friends)do
		if friend:faceUp() and not self:needKongcheng(friend,true) then
			for _,askill in sgs.list(friend:getVisibleSkillList(true))do
				local callback = sgs.ai_cardneed[askill:objectName()]
				if type(callback)=="function" then
					for _,hcard in sgs.list(cardtogive)do
						if callback(friend,hcard,self)
						then return hcard,friend end
					end
				end
			end
		end
	end

	-- shit
	for _,shit in sgs.list(cardtogive)do
		if shit:isKindOf("Shit") then
			for _,friend in sgs.list(friends)do
				if self:isWeak(friend) then
				elseif shit:getSuit()==sgs.Card_Spade
				or friend:hasSkill("jueqing") then
					if hasZhaxiangEffect(friend) then return shit,friend end
				elseif friend:hasSkills("guixin|jieming|yiji|nosyiji|chengxiang|noschengxiang|jianxiong")
				then return shit,friend end
			end
		end
	end

	-- slash
	if self.role=="lord" and self.player:hasLordSkill("jijiang") then
		for _,friend in sgs.list(friends)do
			if friend:getKingdom()=="shu" and friend:getHandcardNum()<3 then
				for _,hcard in sgs.list(cardtogive)do
					if isCard("Slash",hcard,friend)
					then return hcard,friend end
				end
			end
		end
	end

	-- kongcheng
	self:sort(self.enemies)
	if #self.enemies>0 and self.enemies[1]:isKongcheng() and self.enemies[1]:hasSkill("kongcheng")
	and not hasManjuanEffect(self.enemies[1]) then
		for _,acard in sgs.list(cardtogive)do
			if acard:isKindOf("Lightning") or acard:isKindOf("Collateral") or (acard:isKindOf("Slash") and self.player:getPhase()==sgs.Player_Play)
			or acard:isKindOf("OffensiveHorse") or acard:isKindOf("Weapon") or acard:isKindOf("AmazingGrace")
			then return acard,self.enemies[1] end
		end
	end

	if AssistTarget and table.contains(tos,AssistTarget) then
		for _,hcard in sgs.list(cardtogive)do
			return hcard,AssistTarget
		end
	end

	self:sort(friends)
	for _,friend in sgs.list(friends)do
		if #cardtogive<1 then break end
		if not self:needKongcheng(friend,true) and not friend:hasSkill("manjuan")
		and not self:willSkipPlayPhase(friend) and self:hasSkills(sgs.priority_skill,friend)
		and (self:getOverflow()>0 or self.player:getHandcardNum()>3) and friend:getHandcardNum()<=3
		then return cardtogive[1],friend end
	end

	local shoulduse = self.player:isWounded() and (self.player:hasSkill("rende") and not self.player:hasUsed("RendeCard") and self.player:getMark("rende")<2)
	or (self.player:hasSkill("nosrende") and self:getNosRendeGiven()<2)

	if #cardtogive<1 and shoulduse then cardtogive = cards end

	self:sort(friends,"handcard")
	for _,friend in sgs.list(friends)do
		if #cardtogive<1 then break end
		if not self:needKongcheng(friend,true) and not friend:hasSkill("manjuan") then
			if friend:getHandcardNum()<=3 and (self:getOverflow()>0 or self.player:getHandcardNum()>3 or shoulduse)
			then return hcard,friend end
		end
	end

	for _,friend in sgs.list(friends)do
		if #cardtogive<1 then break end
		if (not self:needKongcheng(friend,true) or #friends==1) and not friend:hasSkill("manjuan") then
			if shoulduse or self.player:getHandcardNum()>3 or self:getOverflow()>0
			then return hcard,friend end
		end
	end

	for _,friend in sgs.list(tos)do
		if #cardtogive<1 then break end
		if sgs.turncount>1 and (not self:needKongcheng(friend,true) or #tos==1)
		and not self:isEnemy(friend) and not hasManjuanEffect(friend) then
			if self:getOverflow()>0 or shoulduse
			then return hcard,friend end
		end
	end

	if #cardtogive>0 then cards = cardtogive end

	if #cards>0 and shoulduse then
		if sgs.playerRoles.rebel<1 and sgs.playerRoles.loyalist>0 and self.player:isWounded()
		or sgs.playerRoles.rebel>0 and sgs.playerRoles.renegade>0 and sgs.playerRoles.loyalist<1 and self:isWeak() then
			self:sort(tos)
			return cards[1],tos[1]
		end
	end
end

function SmartAI:askForYiji(card_ids,reason)
		local targets = sgs.SPlayerList()
	local pns = self.player:getTag("yijiForAI"):toStringList()
		for _,p in sgs.qlist(self.room:getPlayers())do
		if table.contains(pns,p:objectName())
			then targets:append(p) end
		end
		local callback = sgs.ai_skill_askforyiji[string.gsub(reason,"%-","_")]
		if type(callback)=="function" then
		local p,cid = callback(self,card_ids,targets)
		if p and table.contains(card_ids,cid)
		then return p,cid end
		end
	pns = {}
		for _,id in sgs.list(card_ids)do
		table.insert(pns,sgs.Sanguosha:getCard(id))
		end
	local c,p = self:getCardNeedPlayer(pns,true,targets)
	if c and p then return p,c:getEffectiveId() end
	return nil,-1
end

function SmartAI:askForPindian(requestor,reason)
	local passive = "mizhao|lieren"
	if self.player==requestor
	and not passive:match(reason) then
		passive = self[reason.."_card"]
		if passive then
			if type(passive)=="number" then passive = sgs.Sanguosha:getCard(passive) end
			return passive
		end
		self.room:writeToConsole("Pindian card for "..reason.." not found!!")
		return self:getMaxCard()
	end
	local cards = self.player:getHandcards()
	cards = self:sortByUseValue(cards)
	local maxcard,mincard = cards[1],cards[1]
	function compare_func(a,b)
		return a:getNumber()<b:getNumber()
	end
	table.sort(cards,compare_func)
	for _,c in sgs.list(cards)do
		if self:getUseValue(c)<6
		then mincard = c break end
	end
	for _,c in sgs.list(sgs.reverse(cards))do
		if self:getUseValue(c)<6 then maxcard = c break end
	end
	self:sortByUseValue(cards)
	passive = sgs.ai_skill_pindian[reason]
	if type(passive)=="function" then
		passive = passive(cards[1],self,requestor,maxcard,mincard)
		if passive then return passive end
	end
	passive = cards[1]
	local sameclass = true
	for _,c in sgs.list(cards)do
		if passive:getClassName()~=c:getClassName()
		then sameclass = false break end
	end
	if sameclass then
		if self:isFriend(requestor) then return self:getMinCard()
		else return self:getMaxCard() end
	end
	if self:isFriend(requestor) then return mincard
	else return maxcard end
end

sgs.ai_skill_playerchosen.damage = function(self,targets)
	local targetlist = self:sort(targets,"hp")
	return self:findPlayerToDamage(1,self.player,"N",targets,0,nil)[1]
end

function SmartAI:askForPlayerChosen(targets,reason)
	local chosen = sgs.ai_skill_playerchosen[string.gsub(reason,"%-","_")]
	if sgs.jl_bingfen and math.random()>0.67 then chosen = nil end
	if type(chosen)=="function" then
		chosen = chosen(self,targets)
	end
	if type(chosen)=="userdata" and targets:contains(chosen)
	then return chosen end
end

function SmartAI:askForPlayersChosen(targets,reason,max_num,min_num)
	local chosen = sgs.ai_skill_playerschosen[reason]
	local tos = {}
	if type(chosen)=="function" then
		chosen = chosen(self,targets,max_num,min_num)
		if type(chosen)==type(targets)
		or type(chosen)=="table" then
			for _,p in sgs.list(chosen)do
				if targets:contains(p)
				then table.insert(tos,p) end
			end
			if sgs.jl_bingfen and math.random()>0.67 then tos = {} end
			if #tos>=min_num then return tos end
		end
	end
	for _,p in sgs.list(RandomList(targets))do
		if #tos>=min_num or table.contains(tos,p)
		then continue end
		table.insert(tos,p)
	end
	return tos
end

function SmartAI:ableToSave(saver,dying)
	local current = self.room:getCurrent()
	if current and current~=saver and current~=dying and current:hasSkill("wansha")
	and not saver:hasSkills("jiuzhu|chunlao|tenyearchunlao|secondtenyearchunlao|nosjiefan|renxin")
	then return false end
	if not saver:hasSkills("jiuzhu|chunlao|tenyearchunlao|secondtenyearchunlao|nosjiefan|renxin")
	and saver:isCardLimited(dummyCard("peach"),sgs.Card_MethodUse)
	then return false end
	--add
	if dying.who and dying.who:getMark("@zhou") > 0 then
		return false
	end
	if dying.who and dying.who:getMark("@fatebimie") > 0 then
		return false
	end
	if dying.who and dying.who:getMark("@TH_HeartBreak") > 0 then
		return false
	end
	if current and current~=saver and current~=dying and current:hasSkill("sfofl_longmu")
	and not saver:hasSkills("jiuzhu|chunlao|tenyearchunlao|secondtenyearchunlao|nosjiefan|renxin")
	then return false end
	return true
end

function SmartAI:askForSinglePeach(dying)
	if self:needDeath(dying) then return "." end

	local lord = getLord(self.player)
 
	-- 忠臣為主公留桃的核心戰略審計
	if self.role == "loyalist" and lord and dying:objectName() ~= lord:objectName() then
		-- 當主公處於虛弱狀態（血量 <= 2）時
		if self:isWeak(lord) then
			local peach_num = self:getCardsNum("Peach")
			
			-- 如果桃子數量稀少（只有 1 張）
			if peach_num <= 1 then
				-- 判定瀕死者是否為「重要隊友」：
				-- 1. 也是忠臣 2. 且該隊友擁有關鍵技能（如：救援、改判、給牌）
				local is_important_friend = self:isFriend(dying) and 
										(dying:getRole() == "loyalist" or self:hasSkills(sgs.priority_skill, dying)) and self.player == dying.who
				
				-- 判定「資源富餘」：自己手上有無懈可擊，可以防止主公被錦囊斬殺
				local resource_rich = self:getCardsNum("Nullification") > 0
				
				-- 核心邏輯補全：
				-- 除非瀕死者極其重要且我有無懈保主，否則拒絕出桃，留給主公
				if not (is_important_friend and resource_rich) then
					return "." 
				end
			end
		end
	end

	local peach_str
	function usePeachTo(str)
		if peach_str then return peach_str end
		for _,c in ipairs(self:getCard(str or "Peach",true))do
			if self.player:isProhibited(dying,c) then continue end
			return c:toString()
		end
	end
	if self.player==dying then
		peach_str = usePeachTo("Peach,Analeptic")
		if peach_str and dying:getState()=="robot" and sgs.ai_humanized and math.random()<sgs.turncount*0.1
			and #self.friends<dying:aliveCount()/2 and #self:getCard("Analeptic,Peach",true)<2 then
				self.room:getThread():delay(global_delay*2)
			self:speak("no_peach",dying:isFemale())
			peach_str = "."
		end
		return peach_str or "."
	elseif sgs.ai_humanized then
		self.room:getThread():delay(global_delay*math.random(1.5,2.5))
	end
	local lord = getLord(self.player)
	local process = sgs.gameProcess()
	local cp = self.room:getCurrent()
	if lord==self.player and self:isWeak() and self:getEnemyNumBySeat(cp,self.player,self.player)>0
	or self.role=="renegade" and dying~=lord and (cp==self.player or process=="neutral" or sgs.playerRoles.loyalist>=sgs.playerRoles.rebel)
	or hasBuquEffect(dying) then return "." end
	if sgs.ai_role[dying:objectName()]=="renegade" then
		if self.role=="loyalist" or self.role=="renegade" or self.role=="lord" then
			if sgs.playerRoles.loyalist+sgs.playerRoles.renegade>=sgs.playerRoles.rebel
			or process=="loyalist" or process=="loyalish" or process=="dilemma" then return "." end
		end
		if self.role=="rebel" or self.role=="renegade" then
			if sgs.playerRoles.rebel+sgs.playerRoles.renegade-1>=sgs.playerRoles.loyalist+1
			or process=="rebelish" or process=="dilemma" or process=="rebel" then return "." end
		end
	end
	if self:isFriend(dying) then
		if dying==lord then peach_str = usePeachTo()
		elseif lord then
			local pn = self:getCardsNum("Peach")
			if (self.role=="loyalist" or self.role=="renegade" and dying:aliveCount()>2)
			and pn<=sgs.ai_NeedPeach[lord:objectName()]
			or (pn<2 and (sgs.SavageAssaultHasLord and getCardsNum("Slash",lord,self.player)<1
			or sgs.ArcheryAttackHasLord and getCardsNum("Jink",lord,self.player)<1))
			then return "." end
			for _,friend in sgs.list(self.friends_noself)do
				if self:playerGetRound(friend)<self:playerGetRound(self.player)
				or not self:ableToSave(friend,dying) then continue end
				pn = pn+getCardsNum("Peach",friend,self.player)
			end
			if pn+dying:getHp()<1 then return "." end
			if dying~=lord and lord:getHp()<2 and self:isFriend(lord)
			and self:isEnemy(cp) and cp:canSlash(lord)
			and getCardsNum("Peach,Analeptic",lord,self.player)<1
			and #self.friends_noself<=2 and self:slashIsAvailable(cp)
			and pn<=self:getEnemyNumBySeat(cp,lord,self.player)+1
			and self:damageIsEffective(cp,nil,lord)
			then return "." end
			if lord:getHp()<2 and not hasBuquEffect(lord)
			and (self:isFriend(lord) or self.role=="renegade")
			or self:getAllPeachNum()+dying:getHp()>0
			then peach_str = usePeachTo() end
		elseif dying:hasFlag("Kurou_toDie") and getCardsNum("Crossbow",dying,self.player)<1
		or dying:faceUp() and dying:getHp()>=0 and dying:hasSkill("jiushi")
		or self:doNotSave(dying)
		then return "." end
	else --救对方的情形
		if (dying:hasSkill("wuhun") or  dying:hasSkill("spwuhun")) --濒死者有技能“武魂”
		and self.role~=sgs.ai_role[dying:objectName()] then --可能有救的必要
			if lord and self.player:aliveCount()>2
			or sgs.playerRoles.rebel+sgs.playerRoles.renegade>1 then
				for _,target in ipairs(self:getWuhunRevengeTargets(dying))do --武魂复仇目标
					if target:getRole()=="lord" then--主公会被武魂带走，真的有必要……
						local finalRetrial,wizard = self:getFinalRetrial(nil,"wuhun")
						if finalRetrial==0 --没有判官，需要考虑观星、心战、攻心的结果（已忽略）
						or finalRetrial==2 --对方后判，这个一定要救了……
						then peach_str = usePeachTo()
						elseif finalRetrial==1 then --己方后判，需要考虑最后的判官是否有桃或桃园结义改判
							local flag = wizard:hasSkill("huanshi") and "he" or "h"
							if getKnownCard(wizard,self.player,"Peach,GodSalvation",false,flag)>0
							then return "." else peach_str = usePeachTo() end
						end
					end
				end
				--add
				for _,target in ipairs(self:getSpWuhunRevengeTargets())do --武魂复仇目标
					if target:getRole()=="lord" then--主公会被武魂带走，真的有必要……
						local finalRetrial,wizard = self:getFinalRetrial(nil,"wuhun")
						if finalRetrial==0 --没有判官，需要考虑观星、心战、攻心的结果（已忽略）
						or finalRetrial==2 --对方后判，这个一定要救了……
						then peach_str = usePeachTo()
						elseif finalRetrial==1 then --己方后判，需要考虑最后的判官是否有桃或桃园结义改判
							local flag = wizard:hasSkill("huanshi") and "he" or "h"
							if getKnownCard(wizard,self.player,"Peach,GodSalvation",false,flag)>0
							then return "." else peach_str = usePeachTo() end
						end
					end
				end
			end
			if sgs.jl_bingfen
			and math.random()<0.30 then
				peach_str = usePeachTo()
				if peach_str and jl_bingfen3 then
					sgs.JLBFto = self.player
					self.room:getThread():delay(global_delay*2)
					self.player:speak(jl_bingfen3[math.random(1,#jl_bingfen3)])
				end
			end
		end
		--add
		if self.player:hasSkill("KaiyuanShengshi") and not dying:isLord() then
			if math.random()<0.5 then
				peach_str = usePeachTo()
			end
		end
	end
	return peach_str or "."
end

function SmartAI:addHandPile(cards,player)
	player = player or self.player
	cards = sgs.QList2Table(type(cards)=="string" and player:getCards(cards) or cards or player:getHandcards())
	for _,id in sgs.qlist(player:getHandPile())do
		table.insert(cards,sgs.Sanguosha:getCard(id))
	end
	return cards
end

-- 殺的 isAvailable／ExtraTarget 每次都要跑全部 TargetMod 技能的 Lua 回呼, 而 getTurnUse、
-- useCardAnaleptic、useCardSlash 會對同一張殺在同一個 event 內反覆詢問 (手牌多時數千次)。
-- 快取隨 sgs.invalidate_qlist_cache() 失效; key 帶上暫加的 history 次數與當前使用原因。
local function slashQueryKey(kind, player, card, n)
	return kind.."|"..player:objectName().."|"..card:toString().."|"..(n or 0).."|"
		..sgs.Sanguosha:getCurrentCardUseReason().."|"..sgs.Sanguosha:getCurrentCardUsePattern()
end

function sgs.aiSlashAvailable(player, card, n)
	local cache = sgs.ai_slash_query_cache
	if not cache then
		player:addHistory("Slash", n)
		local can = card:isAvailable(player)
		player:addHistory("Slash", -n)
		return can
	end
	local key = slashQueryKey("A", player, card, n)
	local can = cache[key]
	if can == nil then
		player:addHistory("Slash", n)
		can = card:isAvailable(player)
		player:addHistory("Slash", -n)
		cache[key] = can
	end
	return can
end

function sgs.aiSlashExtraTarget(player, card)
	local cache = sgs.ai_slash_query_cache
	if not cache then
		return sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget, player, card)
	end
	local key = slashQueryKey("E", player, card)
	local v = cache[key]
	if v == nil then
		v = sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget, player, card)
		cache[key] = v
	end
	return v
end

function canMethodUse(ai_instance, c, turnUseList)
	if c:getTypeId()~=1 or c:hasFlag("AIGlobal_KillOff") then return c:isAvailable(ai_instance.player) end
	local cn = c:isKindOf("Slash") and "Slash" or c:getClassName()
	local n = 0
	for _,tc in ipairs(turnUseList)do
		if tc:isKindOf(cn) then n = n+1 end
	end
	if cn=="Slash" then return sgs.aiSlashAvailable(ai_instance.player, c, n) end
	ai_instance.player:addHistory(cn,n)
	local canA = c:isAvailable(ai_instance.player)
	ai_instance.player:addHistory(cn,-n)
	return canA
end

function SmartAI:getTurnUse()
	local turnUse = {}

	self.use_to = {}
	self.active_skill_requests = {}

	-- =========================================================
    -- Step 1: 狀態預判 (O(1) - 只做一次)
    -- =========================================================
    local limit_left, has_penalty = self:getUsageState()
    
    -- 判斷是否進入「限制模式」
    local restricted_mode = (limit_left <= 1) or has_penalty
    
    -- 設定價值閾值
    -- 正常模式：0 (所有有用牌)
    -- 限制模式：5.5 (過濾掉大部分裝備和普通錦囊，保留 殺(>5)、桃(>6)、無中(>7))
    local value_threshold = restricted_mode and 5.5 or -10 
    
    -- 特殊處理止息棄牌代價
    local zhixi_cost = self.player:hasSkill("zhixi")
    local hand_num = self.player:getHandcardNum()
	-- =========================================================
    -- Step 3: 技能卡轉換與排序 (O(N log N))
    -- =========================================================
	-- Step 1: Get and sort cards
	local fillSuccess, skillCards = pcall(function()
		return self:fillSkillCards(self:addHandPile())
	end)
	
	if not fillSuccess then
		self.toUse = {}
		return {}
	end
	
	local sortSuccess, sortedCards = pcall(function()
		return self:sortByDynamicUsePriority(skillCards)
	end)
	
	if not sortSuccess then
		self.toUse = {}
		return {}
	end
    -- =========================================================
    -- Step 4: 循環處理 (優化後)
    -- =========================================================
	-- Validate sorted cards
	if not sortedCards then
		self.toUse = {}
		return {}
	end
	
	if type(sortedCards) ~= "table" then
		self.toUse = {}
		return {}
	end
	
	-- Step 2: Process each card
	
	for idx, c in ipairs(sortedCards) do
		-- Additional safety check
		if c then
			if restricted_mode and (self:getUseValue(c) < value_threshold and not c:isDamageCard()) then
                continue
			else
				local canUseSuccess, canUse = pcall(canMethodUse, self, c, turnUse)
				if canUseSuccess and canUse then
					
					-- Try to use card
					local useSuccess, d = pcall(function()
						return self:aiUseCard(c, dummy(false))
					end)
					
					if useSuccess then
						if d and d.card then
							-- Check if card is limited
							local isLimited = false
							local limitCheckSuccess, limitResult = pcall(function()
								if d.card ~= c then
									local handlingMethod = d.card:getHandlingMethod()
									return self.player:isCardLimited(d.card, handlingMethod)
								end
								return false
							end)
							
							if limitCheckSuccess then
								isLimited = limitResult
							else
								-- Assume limited on error to be safe
								isLimited = true
							end
							
							if not isLimited then
 								local worthwhile = true
                    			if has_penalty then
									worthwhile = d.card:isDamageCard() or d.card:isKindOf("Peach") or math.random() < 0.5 -- 50%機率保留一些其他牌，增加多樣性
								end
								if worthwhile then
									local addSuccess, addErr = pcall(function()
										local cardKey = aiCardKey(d.card)
										-- 不保存 SWIG userdata（d.to 指向 C++ QList，跨回合懸垂會 AV）；
										-- 改存純 Lua 字串表（玩家 objectName），activate 回寫時重建
										local saved = {}
										if d.to then
											for _, p in sgs.qlist(d.to) do
												saved[#saved + 1] = p:objectName()
											end
										end
										self.use_to[cardKey] = saved
										
										table.insert(turnUse, d.card)
										
										-- Debug file writing: 只在真正添加到使用列表時才寫入日誌
										if sgs.aiHandCardVisible then
											local fileSuccess, fileErr = pcall(function()
												local file = io.open("lua/ai/cstring", "r")
												local _file = file:read("*all")
												file:close()
												file = io.open("lua/ai/cstring", "w")
												if d.card:isVirtualCard() then 
													file:write(_file.."\n"..d.card:toString())
												else 
													file:write(_file.."\n"..d.card:getFullName(true)) 
												end
												file:close()
											end)
											
										end
									end)
								end
								
							end
						end
					elseif c:canRecast() and c:getTypeId()>0 then
						table.insert(turnUse,c)
						
						-- Debug file writing: 重鑄卡牌也記錄日誌
						if sgs.aiHandCardVisible then
							local fileSuccess, fileErr = pcall(function()
								local file = io.open("lua/ai/cstring", "r")
								local _file = file:read("*all")
								file:close()
								file = io.open("lua/ai/cstring", "w")
								if c:isVirtualCard() then 
									file:write(_file.."\n"..c:toString())
								else 
									file:write(_file.."\n"..c:getFullName(true)) 
								end
								file:close()
							end)
							
						end
					end
				end
				
				if #turnUse>3 then 
					break 
				end
			end
		end
	end
	
	self.toUse = turnUse
	
	return turnUse
end

sgs.ai_card_usage_limit = {}
sgs.ai_card_usage_penalty = {}
function SmartAI:getUsageState()
    local min_limit = 999
    local has_penalty = false
    local self_player = self.player

    for _, p in sgs.qlist(sgs.getCachedAlivePlayers()) do

        for _, ac in ipairs(aiConnect(p)) do
            
            -- 1. 檢查硬限制規則 (Limit)
            local limit_func = sgs.ai_card_usage_limit[ac]
            if limit_func then
                -- 參數: (AI實例, 技能來源 p, 當前行動者 self.player)
                local limit = limit_func(self, p, self_player)
                if type(limit) == "number" and limit < min_limit then
                    min_limit = limit
                end
            end

            -- 2. 檢查軟限制/懲罰規則 (Penalty)
            -- 如果尚未發現懲罰，則繼續檢查
            if not has_penalty then
                local penalty_func = sgs.ai_card_usage_penalty[ac]
                if penalty_func then
                    if penalty_func(self, p, self_player) then
                        has_penalty = true
                    end
                end
            end
        end
    end
    
    return min_limit, has_penalty
end

-- 通用刷牌/墊牌邏輯：尋找「合法但低收益/無收益」的目標，只為消耗卡牌
function SmartAI:useCardForCombo(card, use)
    if not card then return false end
    
    local class_name = card:getClassName()
    local is_combo_used = false
    
    local strategy = sgs.ai_card_combo_use[class_name]
    if type(strategy) == "function" then
        is_combo_used = strategy(self, card, use)
    elseif card:isKindOf("EquipCard") then
        use.card = card
        is_combo_used = true
    end

    -- 「免除仇恨」
    if is_combo_used and use.card then
        use.card:setFlags("AIGlobal_ComboFallback")
        return true
    end

    return false
end

function SmartAI:activate(use)
	-- Large rooms skip all-AI intention refresh; rebuild here once per play decision.
	self:updatePlayers(false)
	-- Step 1: Handle debug file writing
	if sgs.aiHandCardVisible then
		pcall(function()
			local file = io.open("lua/ai/cstring", "r")
			local _file = file:read("*all")
			file:close()
			file = io.open("lua/ai/cstring", "w")
			file:write(_file.."\nTurnUse：")
			file:close()
		end)
		--self.room:writeToConsole("TurnUse：")
	end
	
	-- Step 2: Get turn use cards (once). A second getTurnUse() here
	-- previously doubled getUsageState O(alive x skills) cost every play.
	local success = pcall(function()
		self:getTurnUse()
	end)
	if not success then
		return
	end
	local turnUse = self.toUse
	
	for i, c in ipairs(turnUse) do
		pcall(function()
			-- use_to 存的是 objectName 字串表（見 getTurnUse），回寫時重建全新 SPlayerList，
			-- 避免把跨回合保存的 SWIG userdata 直接賦值（懸垂 → QList copy assign AV）
			local saved = self.use_to[aiCardKey(c)]
			local toList = sgs.SPlayerList()
			if saved then
				for _, name in ipairs(saved) do
					local p = self.room:findPlayerByObjectName(name)
					if p then toList:append(p) end
				end
			end
			use.to = toList
						
			use.card = c
		end)
		
		--[[if c:isAvailable(self.player) then
			if self:aiUseCard(c,use).card then break
			elseif c:canRecast() then use.card = c break end
		end--]]
		break
	end
end

function SmartAI:getOverflow(player,isMax)
	player = player or self.player
	local m = player:getMaxCards()
	if player:hasSkill("qiaobian") then m = math.max(self.player:getHandcardNum()-1,m) end
	if player:hasSkill("keji") and not player:hasFlag("KejiSlashInPlayPhase")
	or player:hasSkill("zaoyao") then m = self.player:getHandcardNum() end
	if isMax and m>0 then return m end
	if player:getPhase()<sgs.Player_Finish and player:hasSkill("yongsi")
	and not(player:hasSkill("keji") and not player:hasFlag("KejiSlashInPlayPhase"))
	and not player:hasSkill("conghui") then
		local kingdom_num = {}
		for _,ap in sgs.qlist(self.room:getAlivePlayers())do
			if table.contains(kingdom_num,ap:getKingdom()) then continue end
			table.insert(kingdom_num,ap:getKingdom())
		end
		kingdom_num = #kingdom_num
		if kingdom_num>0 then
			if player:getCardCount()>kingdom_num
			then m = math.min(m,player:getCardCount()-kingdom_num)
			else m = 0 end
		end
	end
	--add
	if player:hasSkill("heg_keji") and player:getMark("heg_keji-Clear") == 0 then m = self.player:getHandcardNum() end


	if isMax then return m end
	for _,c in ipairs(getKnownCards(player,self.player))do
		if player:isCardLimited(c,sgs.Card_MethodIgnore)
		then m = m+1 end
	end
	return player:getHandcardNum()-m
end

local weakContains, markFind, markStartsWith = string.contains, string.find, string.startsWith
local function matchingMarkNames(player, part)
	-- Filter names only. Skill callbacks above this point can add or remove
	-- marks, and each value is still read in the original QMap order.
	if type(player)=="userdata" and player.getMarkNamesContaining and string.find==markFind
	and string.contains==weakContains and string.startsWith==markStartsWith
	and ipairs==baseIPairs and sgs.list==seatList then
		if keep_profile and part=="ai_hp" then keep_profile.weak_filtered=keep_profile.weak_filtered+1 end
		return player:getMarkNamesContaining(part)
	end
	return player:getMarkNames()
end

sgs.aiMarkNamesContaining = matchingMarkNames

local function noMarkPrefix(player, prefix)
	return type(player)=="userdata" and player.hasMarkWithPrefix and string.startsWith==markStartsWith
		and string.find==markFind and ipairs==baseIPairs and sgs.list==seatList and not player:hasMarkWithPrefix(prefix)
end

function SmartAI:isWeak(player,getAP)
	if type(player)=="table" then
		for _,p in ipairs(player)do
			if self:isWeak(p,getAP)
			then return true end
		end
		return false
	end
	player = player or self.player
	if keep_profile then keep_profile.weak_calls=keep_profile.weak_calls+1 end
	if hasBuquEffect(player) or player:inYinniState() or player:hasSkill("dev_shanbi")
	or player:getCardCount()>2 and player:hasSkills("longhun|newlonghun")
	or player:getHandcardNum()>1 and player:hasSkills("yingba+pinghe")
	then return false end
	local hp = player:getHp()
	if player:getMark("hunzi")<1 and hp>1 and player:hasSkill("hunzi")
	or player:getMark("mobilehunzi")<1 and hp>2 and player:hasSkill("mobilehunzi")
	then return false end
	if keep_profile then keep_profile.weak_lists=keep_profile.weak_lists+1 end
	for _,m in ipairs(matchingMarkNames(player,"ai_hp"))do
		if keep_profile then keep_profile.weak_names=keep_profile.weak_names+1 end
		if m:contains("ai_hp") then hp = hp+player:getMark(m) end
	end
	-- if self:hasSkills("dev_nvshen",self:getEnemies(player))
	-- then else hp = hp+player:getHujia() end
	hp = hp+player:getHujia()
	if hp>2 then return false end
	-- if getAP~=false then
	-- 	if player==self.player then hp = hp+self:getCardsNum("Analeptic,Peach")
	-- 	else hp = hp+getCardsNum("Analeptic,Peach",player,self.player) end
	-- end
	return hp<=1 or hp<=2 and player:getHandcardNum()+player:getHandPile():length()<=2
end

function SmartAI:hasWizard(players,onlyharm)
	local skill = onlyharm and sgs.wizard_harm_skill or sgs.wizard_skill
	for _,player in sgs.list(players)do
		if player:hasSkills(skill)
		then return true end
	end
end

function SmartAI:canRetrial(player,reason)
	player = player or self.player
	if player:hasSkill("guidao") and reason~="wuhun" then
		local blacknum = #self:addHandPile(nil,player)
		for _,e in sgs.qlist(player:getEquips())do
			if e:isBlack() then blacknum = blacknum+1 end
		end
		if blacknum>0 then return true end
	end
	if player:hasSkill("nosguicai") and #self:addHandPile(nil,player)>0
	or player:hasSkill("jilve") and player:getCardCount()>0 and player:getMark("&bear")>0
	or player:hasSkill("midao") and player:getPile("rice"):length()>0
	or player:hasSkill("zhenyi") and player:getMark("@flziwei")>0
	then return true end
	for _,sk in ipairs(sgs.getPlayerSkillList(player))do
		sk = sgs.Sanguosha:getTriggerSkill(sk:objectName())
		if sk and sk:hasEvent(sgs.AskForRetrial)
		and player:getCardCount()>0
		then return true end
	end
end

function SmartAI:getFinalRetrial(owner,reason)
	local maxenemyseat,wizardf,players = 0,nil,{}
	owner = owner or self.room:getCurrent()
	table.insert(players,owner)
	local na = owner:getNextAlive()
	while na:objectName()~=owner:objectName()do
		table.insert(players,na)
		na = na:getNextAlive()
	end
	for _,ap in sgs.list(players)do
		if self:canRetrial(ap,reason) then
			maxenemyseat = self:isFriend(ap) and 1 or 2
			wizardf = ap
		end
	end
	return maxenemyseat,wizardf
end

--- Determine that the current judge is worthy retrial
-- @param judge The JudgeStruct that contains the judge information
-- @return True if it is needed to retrial
function SmartAI:needRetrial(judge)
	local lord = getLord(self.player)
	self.isWeak_judge = false
	if judge.reason=="lightning" then
		if lord and (judge.who:getRole()=="lord" or judge.who:isChained() and lord:isChained())
		and self:objectiveLevel(lord)<=3 then
			if lord:hasArmorEffect("SilverLion") and lord:getHp()>=2
			and self:isGoodChainTarget(lord,"T") then return false end
			return judge:isBad() and self:damageIsEffective(lord,"T")
		end
		if judge.who:getHp()>1
		and judge.who:hasArmorEffect("SilverLion")
		then return false end
		if self:isFriend(judge.who) then
			if judge.who:isChained()
			and self:isGoodChainTarget(judge.who,"T",nil,3)
			then return false end
		else
			if judge.who:isChained()
			and not self:isGoodChainTarget(judge.who,"T",nil,3)
			then return judge:isGood() end
		end
	elseif judge.reason=="indulgence" then
		if judge.who:isKongcheng() and judge.who:isSkipped(sgs.Player_Draw) then
			if judge.who:hasSkill("shenfen") and judge.who:getMark("&wrath")>=6
			or judge.who:hasSkill("jixi") and judge.who:getPile("field"):length()>2
			or judge.who:hasSkill("lihun") and self:isLihunTarget(self:getEnemies(judge.who),0)
			or judge.who:hasSkill("xiongyi") and judge.who:getMark("@arise")>0
			or judge.who:hasSkill("kurou") and judge.who:getHp()>=3 then
				if self:isFriend(judge.who) then return judge:isBad()
				else return judge:isGood() end
			end
		end
		if self:isFriend(judge.who) then
			if judge.who:getHp()-judge.who:getHandcardNum()>=self:ImitateResult_DrawNCards(judge.who,judge.who:getVisibleSkillList(true))
			and self:getOverflow()<0 then return false end
			if judge.who:hasSkill("tuxi") and judge.who:getHp()>2
			and self:getOverflow()<0 then return false end
			return judge:isBad()
		else return judge:isGood() end
	elseif judge.reason=="supply_shortage" then
		if self:isFriend(judge.who) then
			if self:hasSkills("guidao|tiandu",judge.who)
			then return false end
			return judge:isBad()
		else return judge:isGood() end
	elseif judge.reason:contains("luoshen") then
		if self:isFriend(judge.who) then
			if judge.who:getHandcardNum()>30
			then return false end
			if self:hasCrossbowEffect(judge.who)
			or getKnownCard(judge.who,self.player,"Crossbow",false)>0
			then return judge:isBad() end
			if self:getOverflow(judge.who)>1
			and self.player:getHandcardNum()<3
			then return false end
			return judge:isBad()
		else return judge:isGood() end
	elseif judge.reason:contains("tuntian") then
		if not judge.who:hasSkill("zaoxian")
		and judge.who:getMark("zaoxian")<1
		then return false end
	elseif judge.reason:contains("beige")
	then return true end
	local callback = sgs.ai_need_retrial_func[judge.reason]
	if type(callback)=="function" then
		callback = callback(self,judge,judge:isGood(),judge.who,self:isFriend(judge.who),lord)
	end
		if type(callback)=="boolean" then return callback end
	if self:isFriend(judge.who) then return judge:isBad()
	elseif self:isEnemy(judge.who) then return judge:isGood()
	else
		self.isWeak_judge = true
		if self:isWeak(judge.who) then return judge:isBad()
		else return judge:isGood() end
	end
end

--- Get the retrial cards with the lowest keep value
-- @param cards the table that contains all cards can use in retrial skill
-- @param judge the JudgeStruct that contains the judge information
-- @return the retrial card id or -1 if not found
function SmartAI:getRetrialCardId(cards,judge,self_card,exchange)
	local can_use,other_suit,hasSpade = {},{},false
	for _,c in sgs.list(cards)do
		local x = CardFilter(c,judge.who)
		if judge.reason:contains("beige") and not isCard("Peach",c,self.player) then
			local damage = self.room:getTag("CurrentDamageStruct"):toDamage()
			if damage.from then
				if self:isFriend(damage.from) then
					if not self:toTurnOver(damage.from,0)
					and judge.card:getSuit()~=0
					and x:getSuit()==0 then
						hasSpade = true
						table.insert(can_use,c)
					elseif (self_card==false or self:getOverflow()>0)
					and judge.card:getSuit()~=x:getSuit() then
						if judge.card:getSuit()==2 and judge.who:isWounded() and self:isFriend(judge.who)
						or judge.card:getSuit()==3 and self:isEnemy(judge.who) and hasManjuanEffect(judge.who)
						or judge.card:getSuit()==1 and self:needToThrowArmor(damage.from) then 
						elseif (self:isFriend(judge.who) and x:getSuit()==2 and judge.who:isWounded()
						or x:getSuit()==3 and self:isEnemy(judge.who) and hasManjuanEffect(judge.who)
						or x:getSuit()==3 and self:isFriend(judge.who) and not hasManjuanEffect(judge.who)
						or x:getSuit()==1 and (self:needToThrowArmor(damage.from) or damage.from:isNude()))
						or judge.card:getSuit()==1 and self:toTurnOver(damage.from,0)
						then table.insert(other_suit,c) end
					end
				else
					if not self:toTurnOver(damage.from,0)
					and x:getSuit()~=0 and judge.card:getSuit()==0
					then table.insert(can_use,c) end
				end
			end
		elseif (self:isFriend(judge.who) and judge:isGood(x) or self:isEnemy(judge.who) and not judge:isGood(x))
		and not(self_card~=false and isCard("Peach",c,self.player) and (self:getFinalRetrial(nil,judge.reason)>1 or self:dontRespondPeachInJudge(judge)) and not self:isWeak(self.friends))
		then table.insert(can_use,c) end
	end
	if not hasSpade and #other_suit>0
	then InsertList(can_use,other_suit) end
	if judge.reason~="lightning" then
		for _,ap in sgs.qlist(self.room:getAllPlayers())do
			if ap:containsTrick("lightning") then
				for i=#can_use,1,-1 do
					local dc = CardFilter(can_use[i],ap)
					if dc:getSuit()==sgs.Card_Spade
					and dc:getNumber()>=2 and dc:getNumber()<=9
					then table.remove(can_use,i) break end
				end
			end
		end
	end
	if #can_use<1 and exchange then
		for _,c in sgs.list(cards)do
			if judge:isGood(CardFilter(c,judge.who))
			then if judge:isGood() then table.insert(can_use,c) end
			elseif judge:isBad() then table.insert(can_use,c) end
			if judge.pattern=="." then table.insert(can_use,c) end
		end
	end
	for _,c in sgs.list(can_use)do
		local id = c:getEffectiveId()
		if self:doDisCard(self.player,id)
		then return id end
	end
	if #can_use>0 then
		self:sortByKeepValue(can_use)
		return can_use[1]:getEffectiveId()
	end
	return -1
end

-- Cards cloned by CardFilter must not be deleted while callers still hold
-- references.  We collect them here and call deleteLater() only at the
-- START of the next filterEvent cycle, which is the first safe boundary.
sgs._deferred_delete_cards = sgs._deferred_delete_cards or {}

function sgs.flushDeferredDeleteCards()
	for _,card in ipairs(sgs._deferred_delete_cards) do
		pcall(function() card:deleteLater() end)
	end
	sgs._deferred_delete_cards = {}
end

function CardFilter(cid,owner,place)
	-- 過濾／轉牌會暫改 Room card mapping，隔離代理不能走這條原生路徑。
	if type(cid)=="table" or type(owner)=="table" then
		aiRejectValueView("CardFilter",cid)
		aiRejectValueView("CardFilter",owner)
	end
	local gc,tc = cid,nil
	if type(cid)=="userdata" then cid = cid:getEffectiveId()
	else gc = sgs.Sanguosha:getCard(aiCardId(cid)) end
	for _,s in ipairs(sgs.getPlayerSkillList(owner))do
		if s:inherits("FilterSkill") then
			local cp = global_room:getCardPlace(cid)
			if cp==sgs.Player_PlaceEquip then break end
			owner = BeMan(global_room,owner)
			local co,cl = global_room:getCardOwner(cid),sgs.CardList()
			global_room:setCardMapping(cid,owner,place or sgs.Player_PlaceJudge)
			local vas = sgs.Sanguosha:getViewAsSkill(s:objectName())
			-- vas must be non-nil; FilterSkill always has a ViewAsSkill supertype,
			-- but guard defensively in case of unexpected skill configurations.
			if vas and vas:viewFilter(cl,gc) then
				cl:append(gc)
				tc = vas:viewAs(cl)
				if tc then
					tc = sgs.Sanguosha:cloneCard(tc)
					tc:setId(-1)
					-- Defer deletion: calling deleteLater() here is unsafe because
					-- (1) the caller still uses tc, and (2) Qt may process the
					-- deferred-delete event before we return, corrupting the Lua heap.
					table.insert(sgs._deferred_delete_cards, tc)
				end
			end
			global_room:setCardMapping(cid,co,cp)
			if cl:length()>0 then global_room:filterCards(co or owner,cl,true) end
		end
	end
	return tc or gc
end

function SmartAI:damageIsEffective(to,card_nature,from)
	local struct = {}
	struct.to = to or self.player
	struct.from = from or self.room:getCurrent() or self.player
	if type(card_nature)=="userdata" then struct.card = card_nature
	else struct.nature = card_nature end
	return self:damageStruct(struct)
end

sgs.card_damage_nature = {}

function SmartAI:damageStruct(struct)
	if type(struct)~="table" and type(struct)~="userdata"
	or type(struct.to)~="userdata" then self.room:writeToConsole(debug.traceback())
	elseif self:ajustDamage(struct.from,struct.to,struct.damage,struct.card,struct.nature)>0
	then return not sgs.ai_humanized or math.random()<0.95 end
end

function prohibitUseDirectly(card,player)
	return player:isCardLimited(card,card:getHandlingMethod())
end

local function getCardsViewAIRequest(self,skill_name,card_name,cardsview_context)
	local reason = cardsview_context and cardsview_context.reason
		or sgs.Sanguosha:getCurrentCardUseReason()
	local pattern = cardsview_context and cardsview_context.pattern
		or sgs.Sanguosha:getCurrentCardUsePattern()
	local prompt = cardsview_context and cardsview_context.prompt or ""
	local contexts = {}
	if reason==sgs.CardUseStruct_CARD_USE_REASON_RESPONSE
	or reason==sgs.CardUseStruct_CARD_USE_REASON_RESPONSE_USE then
		table.insert(contexts,{reason,pattern~="" and pattern or card_name,
			reason==sgs.CardUseStruct_CARD_USE_REASON_RESPONSE and sgs.Card_MethodResponse or sgs.Card_MethodUse})
	else
		-- cardsView 本質上列舉回應轉化；離開實際詢問時依序探測 pure response 與 response-use。
		table.insert(contexts,{sgs.CardUseStruct_CARD_USE_REASON_RESPONSE,card_name,sgs.Card_MethodResponse})
		table.insert(contexts,{sgs.CardUseStruct_CARD_USE_REASON_RESPONSE_USE,card_name,sgs.Card_MethodUse})
	end
	for _,context in ipairs(contexts)do
		local request = self.room:getAiSkillActionContext(self.player,skill_name,
			context[1],context[2],prompt,context[3])
		if request and request:isValid() then return request end
	end
end

local function insertCardsViewResult(self,cvs,result,request)
	if type(result)~="table" then result = {result} end
	for _,answer in ipairs(result)do
		if request then
			local card = type(answer)=="userdata" and answer
				or type(answer)=="string" and sgs.Card_Parse(answer)
			if card then
				-- Card 字串不序列化 provenance；先把 activation 名寫進 skillName，
				-- 讓 LuaAI::askForCard() 可按同一 response request 還原精確 instance。
				card:setSkillName(request:getActivationSkillName())
				card:setActivationSkill(request:getActivationSkillName(),request:getActivationInstanceId())
				card:setSourceSkill(request:getSourceSkillName(),request:getSourceInstanceID())
				self.cardsview_requests = self.cardsview_requests
					or setmetatable({}, {__mode="k"})
				self.cardsview_requests[card] = request
				table.insert(cvs,card)
			end
		elseif type(answer)=="string" or type(answer)=="userdata" then
			table.insert(cvs,answer)
		end
	end
end

local function runCardsViewCallback(self,cvs,registry,skill_name,class_name,request)
	local callback = registry[skill_name]
	if type(callback)~="function" and request then
		callback = registry[request:getSourceSkillName()]
	end
	if type(callback)=="function" then
		-- Lua 5.2 會忽略舊三參數 callback 未宣告的第 4 個 request。
		insertCardsViewResult(self,cvs,callback(self,class_name,self.player,request),request)
	end
end

function SmartAI:cardsView(class_name,cardsview_context)
	local card_name = patterns(class_name)
	if (class_name=="Peach" or class_name=="Analeptic")
	and global_room:getCurrentDyingPlayer()==self.player
	then card_name = "peach+analeptic" end
	local cvs = {}
	for _,s in ipairs(sgs.getPlayerSkillList(self.player))do
		local skill_name = s:objectName()
		local vs = sgs.Sanguosha:getViewAsSkill(skill_name)
		if not vs then continue end
		local request = getCardsViewAIRequest(self,skill_name,card_name,cardsview_context)
		if request or vs:isEnabledAtResponse(self.player,card_name) then
			runCardsViewCallback(self,cvs,sgs.ai_cardsview_valuable,
				skill_name,class_name,request)
			runCardsViewCallback(self,cvs,sgs.ai_cardsview,
				skill_name,class_name,request)
		end
	end
	return cvs
end

function getSkillViewCard(class_name,card,player,place)
	for _,s in ipairs(sgs.getPlayerSkillList(player))do
		local va = sgs.ai_view_as[s:objectName()]
		if type(va)=="function" then
			local vs = sgs.Sanguosha:getViewAsSkill(s:objectName())
			if vs==nil then continue end
			local card_name = patterns(class_name)
			if (class_name=="Peach" or class_name=="Analeptic")
			and global_room:getCurrentDyingPlayer()==player then card_name = "peach+analeptic" end
			-- V2 轉化技不覆寫 isEnabledAtResponse；改以 canActivate 發出的 request 判斷。
			if vs:isEnabledAtResponse(player,card_name)
			or getCardsViewAIRequest({room=global_room,player=player},s:objectName(),card_name) then
				place = place or global_room:getCardPlace(card:getId())
				if place==sgs.Player_PlaceSpecial and player:getHandPile():contains(card:getId()) then
					if sgs.Sanguosha:getCurrentCardUseReason()==sgs.CardUseStruct_CARD_USE_REASON_RESPONSE_USE
					or sgs.Sanguosha:getCurrentCardUseReason()==sgs.CardUseStruct_CARD_USE_REASON_RESPONSE
					then place = sgs.Player_PlaceHand end
				end
				vs = va(card,player,place,class_name)
				if vs==nil then continue end
				vs = sgs.Card_Parse(vs)
				if vs and vs:isKindOf(class_name)
				then return vs end
			end
		end
	end
end

function isCard(class_name,card,player)
	if type(class_name)~="string" then return end
	if class_name:contains(",") then
		for _,cn in ipairs(class_name:split(","))do
			local c = isCard(cn,card,player)
			if c then return c end
		end
	else
		if aiValueKind(card)=="card" then
			-- 值代理只按投影判斷；轉牌與 CardFilter 推演仍待候選契約，不以 ID 回查 Engine。
			return card:isKindOf(class_name) and card or nil
		end
		aiRejectValueView("isCard",card)
		if type(card)~="userdata" then
			card = aiCardId(card)
			card = card and sgs.Sanguosha:getCard(card)
			if not card then return end
		end
		if card:isKindOf(class_name) then return card end
		local cf = CardFilter(card,player,sgs.Player_PlaceHand)
		if cf:isKindOf(class_name) then return card end
		cf = global_room:getCardOwner(card:getEffectiveId())
		cf = cf~=player and sgs.Player_PlaceHand
		return getSkillViewCard(class_name,card,player,cf)
	end
end

function string:isCard(card,player)
	return isCard(self,card,player)
end

function SmartAI:getMaxCard(player,cards)
	player = player or self.player
	cards = cards or player:getHandcards()
	cards = sgs.QList2Table(cards)
	if #cards<1 then return end
	local max_card,max_point = nil,0
	for _,card in ipairs(cards)do
		if player==self.player and self:isValuableCard(card) then continue end
		if self.player:canSeeHandcard(player) or card:hasFlag("visible")
		or card:hasFlag("visible_"..self.player:objectName().."_"..player:objectName()) then
			local point = card:getNumber()
			if player:hasSkill("tianbian") and card:getSuit()==sgs.Card_Heart then point = 13 end
			if point>max_point then max_point = point max_card = card end
		end
	end
	if player==self.player and not max_card then
		for _,card in ipairs(cards)do
			local point = card:getNumber()
			if player:hasSkill("tianbian") and card:getSuit()==sgs.Card_Heart then point = 13 end
			if point>max_point then max_point = point max_card = card end
		end
	end
	if player~=self.player then return max_card end
	if max_point>0 then
		if self.player:hasFlag("AI_XiechanUsing") or player:hasSkills("tianyi|dahe|xianzhen") then
		for _,card in ipairs(cards)do
			if card:getNumber()==max_point
			and not isCard("Slash",card,player)
			then return card end
		end
	end
		if player:hasSkill("qiaoshui") then
		for _,card in ipairs(cards)do
			if card:getNumber()==max_point
			and not card:isNDTrick()
			then return card end
		end
	end
	end
	return max_card
end

function SmartAI:getMinCard(player,cards)
	player = player or self.player
	cards = cards or player:getHandcards()
	cards = sgs.QList2Table(cards)
	if #cards<1 then return end
	local min_card,min_point = nil,14
	for _,card in ipairs(cards)do
		if card:hasFlag("visible") or self.player:canSeeHandcard(player)
		or card:hasFlag("visible_"..self.player:objectName().."_"..player:objectName()) then
			local point = card:getNumber()
			if card:getSuit()==sgs.Card_Heart and player:hasSkill("tianbian") then point = 13 end
			if point<min_point then min_point = point min_card = card end
		end
	end
	return min_card
end

-- 获取玩家的明置牌（通过property存储的牌）
-- 这与getKnownCards不同，getKnownCards获取visible flag的牌
-- 明置牌是通过UniversalCardDisplayMove机制创建的
function getDisplayCards(player, from)
	-- display_cards property 尚未投影；未支援不是「沒有明置牌」。
	aiRejectValueView("getDisplayCards",player)
	if type(player) ~= "userdata" then return {} end
	from = from or global_room:getCurrent() or current_self.player
	local cards = {}
	
	-- 只检查统一的display_cards property
	local prop_value = player:property("display_cards"):toString()
	if prop_value ~= "" then
		local id_list = prop_value:split("+")
		for _, id_str in pairs(id_list) do
			if id_str ~= "" then
				local card_id = tonumber(id_str)
				local card = sgs.Sanguosha:getCard(card_id)
				-- 确认卡牌还在手牌中
				if card and player:handCards():contains(card_id) then
					table.insert(cards, card)
				end
			end
		end
	end
	
	return cards
end

-- 检查玩家是否有依赖明置牌的技能
-- 这些技能通常会将卡牌添加到pile中并依赖这些明置牌
function hasDisplaySkills(player)
	aiRejectValueView("hasDisplaySkills",player)
	if type(player) ~= "userdata" then return false end
	
	-- 检查是否有display_cards property
	local display_prop = player:property("display_cards"):toString()
	if display_prop ~= "" then
		return true
	end
	
	return false
end

function SmartAI:getKnownNum(player)
	if player and player~=self.player
	then return #getKnownCards(player,self.player)
	else return #self:addHandPile() end
end

function getKnownNum(player,ap)
	return #getKnownCards(player,ap)
end

local baseBoundary, baseKind = aiRejectValueView, aiValueKind
local baseContains, baseSplit, baseFind = string.contains, string.split, string.find
local baseIsCard = isCard
local function nativeCardQueries()
	return aiRejectValueView==baseBoundary and aiValueKind==baseKind and string.contains==baseContains
		and string.split==baseSplit and string.find==baseFind and ipairs==baseIPairs
end

local function recordKnownCount(class_name, visible)
	keep_profile.he_reads=keep_profile.he_reads+1
	keep_profile.he_cards=keep_profile.he_cards+visible
	if visible==0 then keep_profile.he_empty=keep_profile.he_empty+1 end
	if class_name=="Nullification" then keep_profile.null_reads=keep_profile.null_reads+1 end
end

local function countKnownClass(player,from,class_name,viewas,flags,kcs)
	local known = 0
	-- None of these printed classes is a native suit or colour. Preserve
	-- the per-card view-as call, including any filter or skill callbacks.
	local class_only = class_name=="Peach" or class_name=="Analeptic" or class_name=="Nullification"
	for _,kc in ipairs(kcs)do
		local native = class_only and type(kc)=="userdata"
		if native and viewas and isCard==baseIsCard and nativeCardQueries() then
			-- isCard checks the printed class before CardFilter. A miss must
			-- still run the filter and check the possibly changed face again.
			if isCard(class_name,kc,player) then known = known+1 end
		elseif kc:isKindOf(class_name)
		or not native and (kc:getColorString()==class_name or kc:getSuitString()==class_name)
		or viewas and isCard(class_name,kc,player) then known = known+1 end
	end
	local n = player:getHandcardNum()
	local visible = #kcs
	if keep_profile and flags=="he" then recordKnownCount(class_name,visible) end
	if visible<n/2 and n>2 and known<n/3
	and not(from or global_room:getCurrent()):hasFlag("Global_Dying")
	then known = known+1 end
	return known
end

function getKnownCard(player,from,class_name,viewas,flags)
	if type(class_name)~="string" then return 0 end
	local known = 0
	if class_name:contains(",") then
		for _,cn in ipairs(class_name:split(","))do
			known = known+getKnownCard(player,from,cn,viewas,flags)
		end
		return known
	end
	local kcs = getKnownCards(player,from,flags)
	return countKnownClass(player,from,class_name,viewas,flags,kcs)
end

function string:getKnownCard(to,from,viewas,flags)
	return getKnownCard(player,from,self,viewas,flags)
end

function getKnownCards(player,from,flags)
	-- 可見性 flag 與 hand pile 尚未投影；代理要明講未支援，不回空清單當「沒有已知牌」。
	aiRejectValueView("getKnownCards",player)
	if type(player)~="userdata" then global_room:writeToConsole(debug.traceback()) return {} end
	from = from or global_room:getCurrent() or current_self.player
	if type(flags)~="string" then flags = "&h" end
	-- The common estimate reads the hand and equipment in this order.
	-- Keep all classification, view-as callbacks and priors in getKnownCard.
	if flags=="he" and type(from)=="userdata" and player.knownHandAndEquipCardsFor then
		return player:knownHandAndEquipCardsFor(from)
	end
	local cards = {}
	if flags:contains("h") then
		-- Keep the ordered hand projection local to this read and viewer.
		-- The pile grants and equipment below use their own visibility rules.
		if type(from)=="userdata" and player.knownHandcardsFor then
			for _,h in sgs.qlist(player:knownHandcardsFor(from)) do cards[#cards+1]=h end
		else
			local visible_hand, flag
			for _,h in sgs.qlist(player:getHandcards())do
				local visible=h:hasFlag("visible")
				if not visible then
					if visible_hand==nil then visible_hand=from:canSeeHandcard(player) end
					if not visible_hand then
						flag=flag or "visible_"..from:objectName().."_"..player:objectName()
						visible=h:hasFlag(flag)
					end
				end
				if visible or visible_hand then table.insert(cards,h) end
			end
		end
		if flags:contains("&") then
			for _,id in sgs.qlist(player:getHandPile())do
				if player:pileOpen(player:getPileName(id),from:objectName())
				then table.insert(cards,sgs.Sanguosha:getCard(id)) end
			end
		end
	end
	if flags:contains("e") then
		for _,e in sgs.qlist(player:getEquips())do
			table.insert(cards,e)
		end
	end
	return cards
end

function SmartAI:getCard(class_name,islist,cardsview_context)
	if type(class_name)~="string" then return islist and {} end
	local cardArrs = {}
	if class_name:contains(",") then
		sgs.isSplit = 1
		for _,cn in ipairs(class_name:split(","))do
			table.insertTable(cardArrs,self:getCard(cn,true,cardsview_context))
		end
		sgs.isSplit = 0
		self:sortByUsePriority(cardArrs)
		return islist and cardArrs or cardArrs[1]
	end
	for _,cs in ipairs(self:getGuhuoCard(class_name))do
		table.insert(cardArrs,sgs.Card_Parse(cs))
	end
	for _,cs in ipairs(self:cardsView(class_name,cardsview_context))do
		local card = type(cs)=="userdata" and cs or sgs.Card_Parse(cs)
		if card then table.insert(cardArrs,card) end
	end
	local cards = self.player:getCards("he")
	local handp = self.player:getHandPile()
	for _,id in sgs.qlist(handp)do
			cards:append(sgs.Sanguosha:getCard(id))
		end
	for _,c in sgs.qlist(cards)do
		if c:hasFlag("using") then continue end
		local cp = self.room:getCardPlace(c:getId())
		if (c:isKindOf(class_name) or class_name==".")
		and (cp~=sgs.Player_PlaceSpecial or handp:contains(c:getId()))
		then table.insert(cardArrs,c)
		else
			cp = getSkillViewCard(class_name,c,self.player,cp)
			if cp then table.insert(cardArrs,cp) end
		end
	end
	for i=#cardArrs,1,-1 do
		if cardArrs[i]:isKindOf("Jinchantuoqiao")
		or cardArrs[i]:toString():contains("jinchantuoqiao") then
			local ids = self.player:handCards()
			for _,id in sgs.qlist(cardArrs[i]:getSubcards())do
				if ids:contains(id) then ids:removeOne(id) end
			end
			handp = 0
			for _,id in sgs.qlist(ids)do
				if sgs.Sanguosha:getCard(id):isKindOf("Jinchantuoqiao") then continue end
				handp = 1
				break
			end
			if handp==1 then
				table.remove(cardArrs,i)
				continue
			end
		end
		if self.player:isLocked(cardArrs[i])
		then table.remove(cardArrs,i) end
	end
	if sgs.isSplit~=1 then self:sortByUsePriority(cardArrs) end
	return islist and cardArrs or cardArrs[1]
end

function SmartAI:getCardId(class_name,islist)
	local cards = self:getCard(class_name,islist)
	if cards then
		if islist then
		local viewArr = {}
		for _,c in ipairs(cards)do
			table.insert(viewArr,c:toString())
		end
		return viewArr
		end
		return cards:toString()
	end
end

function SmartAI:getCards(class_name,flags,acards)
	local cards = {}
	if type(class_name)~="string" then return cards
	elseif class_name:contains(",") then
		for _,cn in ipairs(class_name:split(","))do
			table.insertTable(cards,self:getCards(cn,flags,acards))
		end
		return cards
	end
	local haspile = type(flags)~="string"
	flags = self.player:getCards(haspile and "he" or flags)
	if acards then
		flags = acards
		for _,c in sgs.list(acards)do
			self.player:addCard(c,sgs.Player_PlaceHand)
		end
	elseif haspile then
		for _,id in sgs.qlist(self.player:getHandPile())do
				flags:append(sgs.Sanguosha:getCard(id))
			end
		end
	haspile = self.player:getHandPile()
	for _,c in sgs.list(flags)do
		if c:hasFlag("using") then continue end
		local cp = self.room:getCardPlace(c:getId())
		if (c:isKindOf(class_name) or class_name==".")
		and (cp~=sgs.Player_PlaceSpecial or haspile:contains(c:getId()))
		then table.insert(cards,c)
		else
			cp = getSkillViewCard(class_name,c,self.player,cp)
			if cp then table.insert(cards,cp) end
		end
	end
	for _,cs in ipairs(self:cardsView(class_name))do
		local card = type(cs)=="userdata" and cs or sgs.Card_Parse(cs)
		if card then table.insert(cards,card) end
	end
	if acards then
		for _,c in sgs.list(acards)do
			self.player:removeCard(c,sgs.Player_PlaceHand)
		end
	end
	--self.aiUsing = sgs.IntList()
	for i=#cards,1,-1 do
		if self.player:isLocked(cards[i]) then table.remove(cards,i) end
	end
	return cards
end

function getCardsNum(class_name,to,from)
	return getKnownCard(to,from,class_name,true,"he")
end

function string:getCardsNum(to,from)
	return getCardsNum(self,to,from)
end

function SmartAI:getCardsNum(class_name,flag,selfonly)
	local n = 0
	if type(class_name)=="table" then
		for _,class in ipairs(class_name)do
			n = n+self:getCardsNum(class,flag,selfonly)
		end
		return n
	end
	if type(class_name)~="string" then return 0 end
	for _,c in ipairs(self:getCards(class_name,flag))do
		if ("spear|fuhun"):match(c:getSkillName())
		then n = n+math.floor(#self:addHandPile()/2)
		elseif table.contains(c:getSkillNames(), "jiuzhu")
		then n = math.max(n,math.max(0,math.min(self.player:getCardCount(),self.player:getHp()-1)))
		elseif c:getSkillName():contains("chunlao")
		then n = n+self.player:getPile("wine"):length()
		else n = n+1 end
	end
	if selfonly then return n end
	if class_name:contains("Jink") then
		if self.player:hasLordSkill("hujia") then
			for _,liege in sgs.list(self.room:getLieges("wei",self.player))do
				if self:isFriend(liege) then n = n+getCardsNum("Jink",liege,self.player) end
			end
		end
	elseif class_name:contains("Slash") then
		if self.player:hasLordSkill("jijiang") then
			for _,liege in sgs.list(self.room:getLieges("shu",self.player))do
				if self:isFriend(liege) then n = n+getCardsNum("Slash",liege,self.player) end
			end
		end
	end
	return n
end

-- A seat with no visible he cards has no view-as callback. In that case
-- Peach, Analeptic and Nullification all use the same hidden-card prior.
-- Expose this fact only to the current walk, not to public getCardsNum callers.
local baseCardsNum, baseKnownCard, baseKnownCards = getCardsNum, getKnownCard, getKnownCards
local function hiddenEstimate(class_name, hand, dying)
	local pair = class_name=="Peach,Analeptic"
	local prior = hand>2 and not dying and 1 or 0
	if keep_profile then
		recordKnownCount(pair and "Peach" or class_name,0)
		if pair then
			recordKnownCount("Analeptic",0)
			keep_profile.paired=keep_profile.paired+1
		end
	end
	return pair and prior*2 or prior
end

local function rosterEstimate(class_name, player, viewer, order, index)
	if getCardsNum~=baseCardsNum or getKnownCard~=baseKnownCard or getKnownCards~=baseKnownCards
	or not nativeCardQueries()
	or type(player)~="userdata" or type(viewer)~="userdata" or not player.knownHandAndEquipForEstimate then
		return getCardsNum(class_name,player,viewer),false
	end
	local cards,dying,following
	if order and player.knownHandAndEquipRun then
		cards,dying,following = player:knownHandAndEquipRun(viewer,order,index)
	else
		cards,dying = player:knownHandAndEquipForEstimate(viewer)
	end
	if type(cards)=="number" then
		return hiddenEstimate(class_name,cards,dying),true,following,dying
	end
	local pair = class_name=="Peach,Analeptic"
	local count = countKnownClass(player,viewer,pair and "Peach" or class_name,true,"he",cards)
	-- The first classification can change the visible cards, current flags,
	-- or even the active policy. Re-enter the original second-class query.
	if pair then count = count+getKnownCard(player,viewer,"Analeptic",true,"he") end
	return count,false
end

function SmartAI:getAllPeachNum(player)
	local pn = 0
	player = player or self.player
	local ws = (self.room:getCurrent() or self.player):hasSkill("wansha")
	if keep_profile then keep_profile.rescue_walks=keep_profile.rescue_walks+1 end
	local friends = self:getFriends(player)
	-- Only the built-in dense list has no user iterator. Wansha skips other
	-- seats entirely. No pre-read survives a visible card or a custom query.
	local order = not ws and self.getFriends==installed_friends and ipairs==baseIPairs
		and type(player)=="userdata" and type(self)=="table" and rawget(self,"player")
		and type(friends)=="table" and getmetatable(friends)==nil and #friends>1 and friends
	local following,first,dying
	for i,friend in ipairs(friends)do
		local cn = "Peach"
		if player==friend then cn = "Peach,Analeptic"
		elseif ws then continue end
		local hand = following and following[i-first]
		if hand then
			if keep_profile then keep_profile.grouped=keep_profile.grouped+1 end
			pn = pn+hiddenEstimate(cn,hand,dying)
		else
			local count,_
			count,_,following,dying = rosterEstimate(cn,friend,self.player,order,i)
			first = i
			pn = pn+count
		end
	end
	return pn
end

function SmartAI:getRestCardsNum(class_name,yuji)
	sgs.discard_pile = self.room:getDiscardPile()
	yuji = yuji or self.player
	local knownnum = 0
	for _,id in sgs.qlist(sgs.discard_pile)do
		if sgs.Sanguosha:getCard(id):isKindOf(class_name)
		then knownnum = knownnum+1 end
	end
	for _,ap in sgs.qlist(self.room:getOtherPlayers(yuji))do
		knownnum = knownnum+getKnownCard(ap,yuji,class_name)
	end
	local m = #PatternsCard(class_name,true)
	return m-knownnum-(sgs.ai_humanized and math.random(0,m/2) or 0)
end

function SmartAI:hasSuit(suit_strings,include_equip,player)
	return self:getSuitNum(suit_strings,include_equip,player)>0
end

function SmartAI:getSuitNum(suit_strings,include_equip,player)
	player = player or self.player
	local n,allcards = 0,player:getCards(include_equip and "he" or "h")
	if player~=self.player then
		allcards = getKnownCards(player,self.player,include_equip and "he" or "h")
	end
	for _,c in sgs.list(allcards)do
		for _,s in ipairs(suit_strings:split("|"))do
			if c:getColorString()==s
			or c:getSuitString()==s
			then n = n+1 end
		end
	end
	return n
end

function SmartAI:hasSkill(skill)
	if type(skill)=="table" then skill = skill.name
	elseif type(skill)~="string" then skill = skill:objectName() end
	local gs = sgs.Sanguosha:getSkill(skill)
	if gs and gs:isLordSkill() then return self.player:hasLordSkill(skill)
	else return self.player:hasSkill(skill) end
end

function SmartAI:hasSkills(skill_names,player)
	player = player or self.player
	if type(player)=="table" then
		for _,p in ipairs(player)do
			if p:hasSkills(skill_names)
			then return p end
		end
	else
		return player:hasSkills(skill_names)
	end
end

sgs.ai_fill_skill = {}

local function insertAIFillCards(self,cards,filled,instance_id,request,skill_name)
	if type(filled)~="table" then filled = {filled} end
	for _,card in ipairs(filled)do
		if type(card)=="userdata" then
			if instance_id>0 and card:isVirtualCard() then
				card:setSkillInstanceId(instance_id)
				card:setActivationSkill(request:getActivationSkillName(),request:getActivationInstanceId())
				card:setSourceSkill(request:getSourceSkillName(),request:getSourceInstanceID())
				if card:isKindOf("ActiveSkillCard") then card:setSkillName(skill_name) end
			end
			if request then
				self.active_skill_requests = self.active_skill_requests or {}
				self.active_skill_requests[aiCardKey(card)] = request
			end
			table.insert(cards,card)
		end
	end
end

local function getAIFillSkill(self,skill_name,instance_id)
	local request
	if instance_id>0 then
		request = self.room:getAiSkillActionContext(self.player,skill_name)
		if not request or not request:isValid() then return end
	end
	local callback = sgs.ai_fill_skill[skill_name]
	if type(callback)~="function" and request then
		callback = sgs.ai_fill_skill[request:getSourceSkillName()]
	end
	if type(callback)=="function" then return callback,request end
end

function SmartAI:fillSkillCards(cards)
	--[[
	for _,skill in ipairs(sgs.ai_skills)do
		if (self:hasSkill(skill.name) or self.player:getMark("ViewAsSkill_"..skill.name.."Effect")>0)
		and sgs.Sanguosha:getViewAsSkill(skill.name):isEnabledAtPlay(self.player) then
			local gc = skill.getTurnUseCard(self,#cards<1)
			if type(gc)=="table" then InsertList(cards,gc)
			elseif gc then table.insert(cards,gc) end
		end
	end--]]
	for _,skill in ipairs(sgs.getPlayerSkillList(self.player))do
		local skill_name = skill:objectName()
		local vs = sgs.Sanguosha:getViewAsSkill(skill_name)
		local instance_id = self.room:getAiSkillActionInstanceId(self.player,skill_name)
		local fs,request = getAIFillSkill(self,skill_name,instance_id)
		if fs and instance_id>=0 and (vs==nil or vs:isEnabledAtPlay(self.player)) then
			insertAIFillCards(self,cards,fs(self,#cards<1,request),instance_id,request,skill_name)
		end
	end
	if noMarkPrefix(self.player,"ViewAsSkill_") then return cards end
	for _,m in ipairs(self.player:getMarkNames())do
		if self.player:getMark(m)>0 and m:startsWith("ViewAsSkill_") then
			m = string.gsub(m,"ViewAsSkill_","")
			m = string.gsub(m,"Effect","")
			local vs = sgs.Sanguosha:getViewAsSkill(m)
			local instance_id = self.room:getAiSkillActionInstanceId(self.player,m)
			local fs,request = getAIFillSkill(self,m,instance_id)
			if fs and instance_id>=0 and (vs==nil or vs:isEnabledAtPlay(self.player)) then
				insertAIFillCards(self,cards,fs(self,#cards<1,request),instance_id,request,m)
			end
		end
	end
	return cards
end

function SmartAI:useSkillCard(card,use)
	local name = card:getClassName()
	local request
	if card:isKindOf("ActiveSkillCard") then
		name = card:getSkillName()
		request = self.active_skill_requests and self.active_skill_requests[aiCardKey(card)]
	elseif card:isKindOf("LuaSkillCard")
	then name = "#"..card:objectName() end
	local invoke = sgs.ai_skill_use_func[name]
	if type(invoke)~="function" and request then
		invoke = sgs.ai_skill_use_func[request:getSourceSkillName()]
	elseif type(invoke)~="function" and card:isKindOf("ActiveSkillCard") then
		invoke = sgs.ai_skill_use_func[card:getSourceSkillName()]
	end
	if type(invoke)=="function"
	then invoke(card,use,self,request)
	else
		invoke = self["useCard"..name]
		if invoke then invoke(self,card,use) end
	end
	if use.card and use.card:willThrow()
	and use.card:subcardsLength()>0 then
		invoke = self.player:getHp()
		for _,id in sgs.qlist(use.card:getSubcards())do
			local c = sgs.Sanguosha:getCard(id)
			if c:isKindOf("Poison") or c:isKindOf("Shit")
			then invoke = invoke-1 end
		end
		if invoke<1 and invoke+self:getAllPeachNum()<1
		then use.card = nil end
	end	
end

function SmartAI:aoeIsEffective(card,to,player)
	if self:hasHuangenEffect(to) then return end
	return self:hasTrickEffective(card,to,player)
end

function SmartAI:hasHuangenEffect(to)
	for _,lx in sgs.qlist(self.room:findPlayersBySkillName("huangen"))do
		local friends = self:getFriends(lx)
		if math.min(lx:getHp(),#friends)>0 then
			to = to or self.player
			if type(to)~="table" then to = {to} end
			for _,p in ipairs(to)do
				if table.contains(friends,p)
				then return lx end
			end
		end
	end
end

function SmartAI:canAvoidAOE(card)
	if not self:aoeIsEffective(card,self.player)
	or card:isKindOf("SavageAssault") and self:getCardsNum("Slash")>0
	then return true end
	if card:isKindOf("ArcheryAttack") then
		if self:getCardsNum("Jink")>0
		or self.player:getHp()>1 and self.player:hasArmorEffect("EightDiagram")
		then return true end
	end
end

function SmartAI:exclude(players,card,from)
	local excluded = {}
	for _,p in sgs.list(players)do
		if (from or self.player):canUse(card,p)
		then table.insert(excluded,p) end
	end
	return excluded
end

function SmartAI:getJiemingChaofeng(player)
	local max_x,chaofeng = 0,0
	for _,friend in sgs.list(self:getFriends(player))do
		local x = math.min(friend:getMaxHp(),5)-friend:getHandcardNum()
		if x>max_x then max_x = x end
	end
	if max_x<2 then chaofeng = 5-max_x*2
	else chaofeng = -max_x*2 end
	return chaofeng
end

function SmartAI:getAoeValueTo(card,to,from)
	local value,sj_num = 0,0
	if card:isKindOf("ArcheryAttack") then
		value = -50
		sj_num = getCardsNum("Jink",to,self.player)
		if sj_num<1 or to:isCardLimited(dummyCard("jink"),sgs.Card_MethodResponse)
		then value = -70 end
		if to:hasSkills("leiji|nosleiji|olleiji")
		and (sj_num>=1 or to:hasArmorEffect("EightDiagram"))
		and self:findLeijiTarget(to,50,self.player) then
			value = value+100
			if self:hasSuit("spade",true,to) then value = value+150
			else value = value+to:getHandcardNum()*35 end
		elseif to:hasArmorEffect("EightDiagram") then
			value = value+20
			if self:getFinalRetrial()==2 then value = value-15
			elseif self:getFinalRetrial()==1 then value = value+10 end
		end
		if sj_num>=1 and to:hasSkills("mingzhe|gushou") then value = value+8 end
		if sj_num>=1 and to:hasSkill("xiaoguo") then value = value-4 end
	elseif card:isKindOf("SavageAssault") then
		value = -50
		sj_num = getCardsNum("Slash",to,self.player)
		if sj_num<1 or to:isCardLimited(dummyCard(),sgs.Card_MethodResponse)
		then value = -70 end
		if sj_num>=1 and to:hasSkill("gushou") then value = value+8 end
		if sj_num>=1 and to:hasSkill("xiaoguo") then value = value-4 end
	end
	value = value+math.min(20,to:getHp()*5)
	if self:needToLoseHp(to,from,card,true) then value = value+30 end
	if to:hasSkill("chongzhen") and self:isEnemy(to)
	and getCardsNum("Slash,Jink",to,self.player)>=1
	then value = value+15 end
	--xiemu
	if to:hasSkill("xiemu") and to:getMark("@xiemu_"..from:getKingdom())>0 and card:isBlack() then value = value+35 end
	if to:getHp()<2 and self:getAllPeachNum(to)<1
	then value = value-30 end
	if not hasJueqingEffect(from,to) then
		if sgs.getMode~="06_3v3" and sgs.getMode~="06_XMode" and to:getHp()<2
		and isLord(from) and sgs.ai_role[to:objectName()]=="loyalist" and self:getCardsNum("Peach")<1
		then value = value-from:getCardCount()*20 end
		if to:getHp()>1 then
			if to:hasSkill("quanji") then value = value+10 end
			if to:hasSkill("langgu") and self:isEnemy(to) then value = value-15 end
			if to:hasSkillFamily("jianxiong") then
				value = value+(card:isVirtualCard() and card:subcardsLength()*10 or 10)
			end
			if to:hasSkills("fenyong+xuehen") and to:getMark("@fenyong")<1
			then value = value+30 end
			if to:hasSkill("shenfen") and to:hasSkill("kuangbao") then
				value = value+math.min(25,to:getMark("&wrath")*5)
			end
			if to:hasSkill("beifa") and to:getHandcardNum()==1 and self:needKongcheng(to) then
				if sj_num==1 or getCardsNum("Nullification",to,self.player)==1 then value = value+20
				elseif self:getKnownNum(to)<1 then value = value+5 end
			end
			if to:hasSkill("tanlan") and self:isEnemy(to) and from:getCardCount()>0 then value = value+10 end
		end
	end
	if to:hasSkill("juxiang") and not card:isVirtualCard()
	or to:hasSkill("danlao") and to:aliveCount()>2
	or self:hasHuangenEffect(to)
	then value = value+20 end
	return value
end

function getLord(player)
	if sgs.GetConfig("EnableHegemony",false) then return end
	local gl = global_room:getLord()
	if gl then return gl
	elseif player:getRole()~="renegade" then
		for _,p in sgs.list(global_room:getOtherPlayers(player))do
			if p:getRole()==player:getRole() then return p end
		end
	end
	return player
end

function isLord(player)
	return getLord(player)==player
end

function SmartAI:getAoeValue(card,from)
	local lord,good = getLord(self.player),0
	from = from or self.player
	function canHelpLord()
		local goodnull,kd = 0,{}
		if card:isVirtualCard() and card:subcardsLength()>0
		and from==self.player then
			for _,id in sgs.qlist(card:getSubcards())do
				if isCard("Nullification",id,from) then goodnull = goodnull-1 end
			end
		end
		if card:isKindOf("SavageAssault") then
			for _,s in ipairs(sgs.getPlayerSkillList(lord))do
				if s:objectName():contains("jijiang")
				or s:objectName():contains("qinwang") and lord:getCardCount()>0
				then kd["shu"] = "Slash" break end
			end
		elseif card:isKindOf("ArcheryAttack") then
			for _,s in ipairs(sgs.getPlayerSkillList(lord))do
				if s:objectName():contains("hujia")
				then kd["wei"] = "Jink" break end
			end
		end
		for _,p in sgs.qlist(self.room:getAlivePlayers())do
			if self:isFriend(lord,p) then
				if getCardsNum("Peach",p,self.player)>0 then return true end
				if kd[p:getKingdom()] and getCardsNum(kd[p:getKingdom()],p,self.player)>0 then return true end
				goodnull = goodnull+getCardsNum("Nullification",p,self.player)
			else goodnull = goodnull-getCardsNum("Nullification",p,self.player) end
		end
		return goodnull>=2
	end
	local isEffective_F,isEffective_E,enemy_number = 0,0,0
	self.aoeTos = self.room:getOtherPlayers(from)
	for _,p in sgs.qlist(self.aoeTos)do
		if self:hasTrickEffective(card,p,from) then
			if self:isFriend(p) then
				isEffective_F = isEffective_F+1
				good = good+self:getAoeValueTo(card,p,from)
				if lord==p and not canHelpLord()
				and sgs.isLordInDanger() and not hasBuquEffect(p)
				then good = good-(p:getHp()<2 and 2013 or 250) end
				if p:hasSkill("dushi") and not from:hasSkill("benghuai")
				and self:isWeak(p) then good = good-40 end
			else
				enemy_number = enemy_number+1
				if self:isEnemy(p) then
					isEffective_E = isEffective_E+1
					good = good-self:getAoeValueTo(card,p,from)
					if lord==p and not canHelpLord()
					and sgs.isLordInDanger() and not hasBuquEffect(p) then
						good = good+300-p:getHp()*100
						if #self.enemies==1 or p:isKongcheng()
						then good = good+200 end
					end
				end
			end
			if self:cantbeHurt(p,from) then
				if p:hasSkill("wuhun") and not self:isWeak(p) and from:getMark("&nightmare+#"..p:objectName())<1 then
					if from==self.player and self.role~="renegade" and self.role~="lord"
					or from~=self.player and not(self:isFriend(from) and from==lord)
					then else good = good-250 end
				else good = good-250 end
			end
		end
	end
	self.aoeTos = nil
	if from:hasSkills("nosjizhi|jizhi") then good = good+50 end
	if isEffective_F+isEffective_E<1 then return good
	elseif isEffective_E<1 then good = good-500 end
	if from:hasSkills("shenfen+kuangbao") then
		good = good+3*enemy_number
		if not from:hasSkill("wumou") then good = good+3*enemy_number end
		if from:getMark("&wrath")>0 then good = good+enemy_number end
	end
	if from:hasSkills("jianxiong|luanji|qice|manjuan") then good = good+2*enemy_number end
	if from:getMark("AI_fangjian-Clear")>0 then good = good+300 end
	local xiahou = self.room:findPlayerBySkillName("yanyu")
	if xiahou and self:isEnemy(xiahou) and xiahou:getMark("YanyuDiscard2")>0 then good = good-50 end
	return good
end

function SmartAI:hasTrickEffective(card,to,from)
	from = from or self.room:getCurrent() or self.player
	to = to or self.player
	local nature = card and sgs.card_damage_nature[card:getClassName()]
	if from:isProhibited(to,card)
	or card:isDamageCard() and self:ajustDamage(from,to,1,card,nature)==0 then return end
	local use = {card=card,from=from,to=self.aoeTos or sgs.SPlayerList()}
	if not use.to:contains(to) then use.to:append(to) end
	for _,sk in ipairs(aiConnect(to))do
		local tr = sgs.ai_target_revises[sk]
		if type(tr)=="function"
		and tr(to,card,self,use)
		then return end
	end
	--add
	if from and from:hasSkill("SE_Jiepi") and from:getHandcardNum() > to:getHandcardNum() then return end
	return true
end

function SmartAI:hasEightDiagramEffect(owner)
	owner = owner or self.player
	return owner:hasArmorEffect("EightDiagram")
end

sgs.ai_weapon_value = {}

function SmartAI:evaluateWeapon(card,owner,target,range_after_equip)
	if type(card)~="userdata" or not card:isKindOf("Weapon") then return -1 end
	local currentRange = range_after_equip or sgs.weapon_range[card:getClassName()] or 1
	owner = owner or self.player
	local deltaSelfThreat,inAttackRange = 0,false
	local w_enemies = target and {target} or self:getEnemies(owner)
	self:sort(w_enemies)
	for i,enemy in ipairs(w_enemies)do
		if owner:distanceTo(enemy)<=currentRange then
			local w_def = self:getDefenseSlash(enemy)/2
			if w_def<0 then w_def = 6-w_def
			elseif w_def<=1 then w_def = 6
			else w_def = 6/w_def end
			deltaSelfThreat = deltaSelfThreat+w_def+#w_enemies-i
			inAttackRange = true
		end
	end
	if inAttackRange and card:isKindOf("Crossbow") then
		local w_slash_num = getCardsNum("Slash",owner,self.player)
		deltaSelfThreat = deltaSelfThreat+w_slash_num*2
		if owner:hasSkill("kurou") then deltaSelfThreat = deltaSelfThreat+getCardsNum("Peach,Analeptic",owner,self.player)+self.player:getHp() end
		if w_slash_num>0 and #sgs.aiEffectiveEquipCards(owner, "Weapon") > 0 and not self:hasCrossbowEffect(owner) then
			for _,enemy in ipairs(w_enemies)do
				if owner:distanceTo(enemy)<=currentRange
				and (w_slash_num>1 or getCardsNum("Jink",enemy,self.player)<1)
				then deltaSelfThreat = deltaSelfThreat+5 end
			end
		end
	end
	local w_callback = sgs.ai_weapon_value[card:objectName()]
	if type(w_callback)=="function" then
		deltaSelfThreat = deltaSelfThreat+(w_callback(self,nil,owner) or 0)
		for _,enemy in ipairs(w_enemies)do
			if owner:distanceTo(enemy)<=currentRange then
				local added = sgs.ai_slash_weaponfilter[card:objectName()]
				if type(added)=="function" and added(self,enemy,owner) then deltaSelfThreat = deltaSelfThreat+1 end
				deltaSelfThreat = deltaSelfThreat+(w_callback(self,enemy,owner) or 0)
			end
		end
	end
	if owner:hasSkill("jijiu") and card:isRed() then deltaSelfThreat = deltaSelfThreat+0.5 end
	if owner:hasSkills("qixi|guidao") and card:isBlack() then deltaSelfThreat = deltaSelfThreat+0.5 end
	return deltaSelfThreat,inAttackRange
end

sgs.ai_armor_value = {}

function SmartAI:evaluateArmor(card,owner)
	owner = owner or self.player
	if type(card)=="number" then card = sgs.Sanguosha:getCard(card)
	else card = card or sgs.aiEffectiveEquipCards(owner, "Armor")[1] end
	local a_value = 0
	for _,as in sgs.qlist(owner:getVisibleSkillList(true))do
		local cb = sgs.ai_armor_value[as:objectName()]
		if type(cb)=="function" then a_value = a_value+(cb(owner,self,card) or 0)
		elseif type(cb)=="number" then a_value = a_value+cb end
	end
	if card then
		a_value = a_value+0.1
		if card:isRed() then
			if owner:hasSkill("jijiu") then a_value = a_value+0.5 end
		elseif card:isBlack() then
			if owner:hasSkills("qixi|guidao") then a_value = a_value+0.5 end
		end
		local cb = sgs.ai_armor_value[card:objectName()]
		if type(cb)=="function" then a_value = a_value+(cb(owner,self,card) or 0)
		elseif type(cb)=="number" then a_value = a_value+cb end
	end
	return a_value
end

function SmartAI:getSameEquip(card,owner)
	if card and card:isKindOf("EquipCard") then
		owner = owner or self.player
		local equipCard = card:getRealCard():toEquipCard()
		if equipCard then
			local occupy = equipCard:getOccupyLocations()
			if occupy and not occupy:isEmpty() then
				for _, slot in sgs.qlist(occupy) do
					local equip = owner:getEquip(slot)
					if equip then return equip end
				end
			end
		end
		return owner:getEquip(card:getRealCard():toEquipCard():location())
	end
end

function SmartAI:damageMinusHp(enemy,type)
	if not enemy then return 0 end
	local trick_effectivenum,slash_damagenum,analepticpowerup,effectivefireattacknum,basicnum = 0,0,0,0,0
	local cards = self.player:getCards("he")
	for _,acard in sgs.list(cards)do
		if acard:getTypeId()==sgs.Card_TypeBasic and not acard:isKindOf("Peach") then basicnum = basicnum+1 end
	end
	for _,acard in sgs.list(cards)do
		if acard:isDamageCard() and not self.player:isProhibited(enemy,acard)
		or acard:isKindOf("AOE") and self:aoeIsEffective(acard,enemy) then
			if acard:isKindOf("FireAttack") then
				if not enemy:isKongcheng()
				then effectivefireattacknum = effectivefireattacknum+1
				else trick_effectivenum = trick_effectivenum-1 end
			end
			trick_effectivenum = trick_effectivenum+1
		elseif acard:isKindOf("Slash") and self:slashIsEffective(acard,enemy)
		and self.player:distanceTo(enemy)<=self.player:getAttackRange()
		and (slash_damagenum<1 or self:hasCrossbowEffect()) then
			if not(basicnum<2 and enemy:hasSkill("xiangle")) then slash_damagenum = slash_damagenum+1 end
			if analepticpowerup<1 and not IgnoreArmor(self.player,enemy) and self:getCardsNum("Analeptic")>0
			and not(enemy:hasArmorEffect("SilverLion") or enemy:hasArmorEffect("EightDiagram")) then
				slash_damagenum = slash_damagenum+1
				analepticpowerup = analepticpowerup+1
			end
			if self.player:hasWeapon("GudingDlade")
			and (enemy:isKongcheng() or self.player:hasSkill("lihun") and enemy:isMale() and not enemy:hasSkill("kongcheng"))
			and not(not IgnoreArmor(self.player,enemy) and enemy:hasArmorEffect("SilverLion"))
			then slash_damagenum = slash_damagenum+1 end
		end
	end
	if type==0 then return trick_effectivenum+slash_damagenum-effectivefireattacknum-enemy:getHp()
	else return trick_effectivenum+slash_damagenum-enemy:getHp() end
	return -10
end


function getBestHp(owner)
	-- Core getBestHp logic (before --add)
	if owner:getCardCount()>2 and owner:hasSkill("longhun") then return 1 end
	if owner:getMark("hunzi")<1 and owner:hasSkill("hunzi") then return 2 end
	local n = owner:getMaxHp()
	for s,d in pairs({ganlu=1,yinghun=2,nosmiji=1,xueji=1,baobian=math.max(0,n-3)})do
		if owner:hasSkill(s) then
			return math.max((owner:getRole()=="lord" and 3 or 2),n-d)
		end
	end
	if owner:getMark("baiyin")<1 and owner:hasSkills("renjie+baiyin")
	or owner:hasSkills("quanji+zili") and owner:getMark("zili")<1
	then return owner:getMaxHp()-1 end

	-- Check extended getBestHp skills through table
	for _, s in ipairs(aiConnect(owner)) do
		local skill_func = sgs.ai_getBestHp_skill[s]
		if type(skill_func) == "function" then
			local result = skill_func(owner)
			if result then return result end
		end
	end
	
	return owner:getMaxHp()
end

function SmartAI:isGoodHp(to)
	to = to or self.player
	if to:getHp()>1 or hasBuquEffect(to) or canNiepan(to)
	or getCardsNum("Peach,Analeptic",to,self.player)>0 then return true
	elseif not(self.room:getCurrent() and self.room:getCurrent():hasSkill("wansha")) then
		for _,p in sgs.list(self:getFriends(to,true))do
			if getCardsNum("Peach",p,self.player)>0
			then return true end
		end
	end
end

function SmartAI:needToLoseHp(to,from,card,passive,recover)
	from = from or self.room:getCurrent() or self.player
	to = to or self.player
	--add
	if from:hasSkill("ckhuansha") then
		return
	end
	if from:hasSkill("wugshashou") then
		return
	end
	if from:hasSkill("se_origin") and from:getMark("@origin_bullet") > 0 and card and card:isKindOf("Slash") then
		return
	end
	if from:hasSkill("LuaBimie") and card and card:isKindOf("Slash") then
		return
	end
	if from:hasSkill("fatebimie") and card and card:isKindOf("Slash") then
		return
	end
	if from:hasSkill("se_kuangquan") and card and card:isKindOf("Slash") and from:distanceTo(to)==1 then
		return
	end
	if from:hasSkill("qingyue") and card and card:isKindOf("Slash") and to:isMale() then
		return
	end
	if from:hasSkill("sinzhisi") and card and card:isKindOf("Slash") and to:getMark("@sharengui") > 0 then
		return
	end
	if from:hasSkill("meizlhuhun") and card and card:isKindOf("Slash") and table.contains(card:getSkillNames(), "meizlhuhun") then
		return
	end
	if from:hasSkill("meizlxueshang") and from:getPhase() == sgs.Player_Play and to:getHp() <= 2 then
		return
	end
	if from:hasWeapon("tywz")  and card and card:isKindOf("Slash") and to:getMark("@hurt") >= to:getHp() then
		return
	end
	if from:hasWeapon("hqiangwei")  and card and card:isKindOf("Slash") and to:getMark("@hurt") >= to:getHp() then
		return
	end
	if to:getMark("@TH_terriblesouvenir") > 0 then
		return
	end
	if from:hasSkill("TH_aoyi_sanbubisha") and card and card:isKindOf("Slash") then
		return
	end
	if from:hasSkill("spmengyan") and from:hasSkill("spwuhun") then
		return
	end
	if to:hasSkill("sk_shiyong") and card and card:isKindOf("Slash") and card:isRed() then
		return
	end
	if from:hasSkill("nyarz_ninge") then
		return
	end
	if from:hasSkill("nyarz_ninge") and self:ajustDamage(from,to,1,card)==1 then
		return
	end
	if from:hasSkill("bu_s2_jiashe") and self:ajustDamage(from,to,1,card)>to:getHp() then
		return
	end
	if from:hasSkill("lxtx_zhuiji") then
		return
	end
	
	if from:hasSkill("s3_luofeng") and self:ajustDamage(from,to,1,card)>=to:getHp() and card and card:isKindOf("Slash") then
		return
	end
	
	

	for _,enemy in ipairs(self:getEnemies(to))do
		if enemy:hasSkill("jieffan") and getKnownCard(enemy, to, "TrickCard") > 0 and to:getHp() == 1 then
			return
		end
	end

	local nature = card and sgs.card_damage_nature[card:getClassName()]
	local n = self:ajustDamage(from,to,1,card,nature)
	if hasJueqingEffect(from,to) or n<0 then
		if to:hasSkills(sgs.masochism_skill)
		then return end
	else
		if card and card:isKindOf("Slash") then
			if n>1 or to:hasSkill("sizhan")
			or from:hasWeapon("IceSword") and to:getCardCount()>1 and not self:isFriend(from,to)
			or from:hasSkill("nosqianxi") and from:distanceTo(to)==1 and not self:isFriend(from,to)
			then return end
		end
		if to:hasLordSkill("shichou") then
			return sgs.ai_need_damaged.shichou(self,from,to)==1
		end
		-- if to:getMark("dev_110_first_time")<1
		-- and to:getPhase()==sgs.Player_NotActive and from:faceUp()
		-- and self:isWeak(from) and to:hasSkill("dev_110")
		-- then return true end--据守、放逐什么的再说吧
		if self:isGoodHp(to) then
			for _,as in ipairs(aiConnect(to))do
				local nd = sgs.ai_need_damaged[as]
				if type(nd)=="function" and nd(self,from,to,card)
				then return not sgs.ai_humanized or math.random()<0.95 end
			end
		end
	end

	--add
	if self:isFriend(to, from) and self:dontHurt(to, from) then return end
	if self:isFriend(to, from) and to:hasSkill("LuaGaokang") and to:canDiscard(to, "he")
	then
		if card and sgs.card_damage_nature[card:getClassName()] == sgs.DamageStruct_Normal then
			return
		end
	end
	if self:isFriend(to, from) and to:hasSkill("guandu_cangchu") then
		if card and sgs.card_damage_nature[card:getClassName()] == sgs.DamageStruct_Fire then
			return
		end
	end
	if self:isFriend(to, from) and from:hasSkill("sp_guoguanzhanjiang") and to:getMark("&LeVeL") > 0
	then
		return true
	end
	if to:hasSkill("pifeng") and ((card and sgs.card_damage_nature[card:getClassName()] ~= sgs.DamageStruct_Normal) or (card and card:isRed() and card:objectName():endsWith("shoot"))) and to:getMark("pifeng") < 3  then
		return
	end
	if to:hasSkill("sfofl_shaomou") and not to:isNude() and not to:getPile("sfofl_cangchu_liang"):isEmpty() and self:isFriend(to, from) then
		return
	end
	if self:isFriend(to, from) and from:hasSkill("f_jianyuan") and to:isMale()	then
		local JianYuanLu = from:property("SkillDescriptionRecord_f_jianyuan"):toString():split("+")
		if not table.contains(JianYuanLu, to:objectName()) then
			return true
		end
	end
	if self:isFriend(to, from) and to:hasSkill("f_jianyuan") and from:isMale()	then
		local JianYuanLu = to:property("SkillDescriptionRecord_f_jianyuan"):toString():split("+")
		if not table.contains(JianYuanLu, from:objectName()) then
			return true
		end
	end


	if from and from:getMark("@Frozen_Eu") > 0 and self:isFriend(from, to) and card and sgs.card_damage_nature[card:getClassName()] == sgs.DamageStruct_Fire then return true end
	if from and from:getMark("@meizlwuzhijingjichangstate") > 0 and self:isFriend(from, to) then return true end
	if from and from:getMark("@meizlwuzhijingjichangstate") > 0 and self:isEnemy(from, to) then return false end
	if to:hasSkill("xiehou") and card and sgs.card_damage_nature[card:getClassName()] ~= sgs.DamageStruct_Normal then return true end
	if from and from:getMark("FiveYingzhan") == 0 and self:isFriend(from, to) and not from:hasFlag("FiveYingzhan_Damage")
		and card and sgs.card_damage_nature[card:getClassName()] == sgs.DamageStruct_Fire then
		return true
	end
	if from and self:isFriend(to, from) and from:getMark("keguijingmumark") > 0 then
		return
	end
	

	local nature = card and sgs.card_damage_nature[card:getClassName()]
	if self:ajustDamage(from,to,1,card,nature)>=to:getHp() then return end
	local bh = getBestHp(to)


	--add
	if to:hasSkill("emeng") and to:hasSkill("daohe") and from and self:isFriend(to, from) and (not to:inMyAttackRange(from)) and card and card:isKindOf("Slash") then
		return true
	end
	if self:isFriend(to, from) and to:hasSkill("sy_jiancheng") and not to:getPile("jiancheng"):isEmpty() and card and sgs.card_damage_nature[card:getClassName()] ~=  sgs.DamageStruct_Normal then
		return
	end
	if not passive and to:getMaxHp()>2 then
        if to:hasSkills("longluo|miji|yinghun") and self:findFriendsByType(sgs.Friend_Draw,to)
		or to:hasSkills("nosrende|rende") and not self:willSkipPlayPhase(to) and self:findFriendsByType(sgs.Friend_Draw,to)
		or to:hasSkill("jspdanqi") and self:getOverflow()==0
		then bh = math.min(bh,to:getMaxHp()-1) end
        local count = sgs.Sanguosha:getPlayerCount(sgs.getMode)
        if to:hasSkill("qinxue") and (self:getOverflow()==1 and count>=7 or self:getOverflow()==2 and count<7)
		or to:hasSkill("canshi") and count>=3 then bh = math.min(bh,to:getMaxHp()-1) end
		--add
		if to:hasSkills("echinei") and self:findFriendsByType(sgs.Friend_Draw, to) and not self:willSkipDrawPhase(to) then bh = math.min(bh, to:getMaxHp() - 1) end
		if to:hasSkills("meizljichi") and self:findFriendsByType(sgs.Friend_Draw, to) and not self:willSkipPlayPhase(to) then bh = math.min(bh, to:getMaxHp() - 1)	end
    end

	if to:hasSkill("ronghe") and #self:getEnemies(to) > 0 and to:getPile("&ronghe"):length() == 0 and not self:willSkipPlayPhase(to) then
		local max = 0
		for _,p in ipairs(self:getEnemies(to))do
			if p:getHp() > max and not p:isKongcheng() then max = p:getHp() end
		end
		bh = math.min(bh, math.max(max-1, 1))
	end
	local xiangxiang = self.room:findPlayerBySkillName("jieyin")
    if xiangxiang and xiangxiang:isWounded()
	and not to:isWounded() and to:isMale()
	and self:isFriend(xiangxiang,to) then
        local need_jieyin = true
        for _,friend in ipairs(self:sort(self:getFriends(to, true),"hp"))do
            if friend:isMale() and friend:isWounded() then need_jieyin = false break end
        end
        if need_jieyin then bh = math.min(bh,to:getMaxHp()-1) end
    end
	return (recover and to:getHp()>=bh or to:getHp()>bh)
	and (not sgs.ai_humanized or math.random()<0.95)
end

function IgnoreArmor(from,to)
	return from:hasWeapon("QinggangSword")
		or not to:hasArmorEffect(nil)
		--add
		or from:hasSkill("keshengqinggang")
		--add dongmanbao
		or (from:hasSkill("SE_Wuwei") and from:getMark("@Wuwei") > 2)
		--add leo
		or (from:hasSkill("luaqiangwang") and from:distanceTo(to) > 1)
		--add scarlet
		or (from:hasSkill("s3_xiaoyong") and from:distanceTo(to) == 1)
		--add yy
		or (from:hasSkill("Qinggang"))
end

function SmartAI:needToThrowArmor(player,reason)
	player = player or self.player
	if type(player)~="userdata" then return false end
	local armor = player:getArmor()
	if not armor then return false end
	local beneficiary = sgs.aiEquipBeneficiary(self.room, player, armor:getEffectiveId())
	if not beneficiary then return false end
	local active = beneficiary:hasArmorEffect(armor:objectName())
	if active and beneficiary:objectName() == player:objectName()
	and (not armor:isKindOf("EightDiagram") and player:hasSkills("bazhen|yizhong")
	or self:evaluateArmor(armor,player)<=-2) then return true end
	if active and armor:isKindOf("SilverLion") and beneficiary:isWounded() then
		if beneficiary:objectName() ~= player:objectName() then return true end
		if player~=self.player and self:isFriend(player)
		then return self:isWeak(player) and not player:hasSkills(sgs.use_lion_skill) end
		return true
	end
	--add
	if player:hasSkill("sgkgodxiejia") then
		return true
	end
	if player:hasSkill("s_nixing") then
		return true
	end
	if not active or not armor:isKindOf("Vine") then return false end
	player = beneficiary
	return reason~="moukui"
	and self.player:getPhase()==sgs.Player_Play
	and getCardsNum("Jink",player,self.player)<1
	and self:isEnemy(player) and player:hasArmorEffect("Vine")
	and not self:slashProhibit(dummyCard("fire_slash"),player)
	and self:slashIsAvailable(nil,false) and not IgnoreArmor(self.player,player)
	and (self:getCard("FireSlash") or (self:getCard("Slash") and (self.player:hasSkills("lihuo|zonghuo") or self:getCardsNum("fan")>0)))
end

function SmartAI:loseEquipEffect(to)
	to = to or self.player
	if to:hasSkills(sgs.lose_equip_skill) then return true end
	for _,sk in ipairs(sgs.getPlayerSkillList(to))do
		local dp = sk:getDescription()
		if string.find(dp,"装备区") and string.find(dp,"失去") then
			local t = sgs.Sanguosha:getTriggerSkill(sk:objectName())
			if t and t:hasEvent(sgs.CardsMoveOneTime)
			then return true end
		end
	end
end

-- 擴展接口：杀增益技能評估表
-- 每個技能函數返回 {value = 數值, benefit = 增益描述表} 或 nil
-- 強命系
sgs.ai_slash_benefit = {}

-- 強命系技能評估 (使對手不能閃或需要多閃)
sgs.ai_slash_benefit.unblockable = function(self, player, slash)
	for _, skill in ipairs(aiConnect(player)) do
		if sgs.ai_canliegong_skill[skill] then
			return {value = 30, unblockable = true, skill = skill}
		end
	end
	
	if sgs.hit_skill and player:hasSkills(sgs.hit_skill) then
		local skills = aiConnect(player)
		for _, skill in ipairs(skills) do
			if string.find(sgs.hit_skill, skill) then
				return {value = 28, unblockable = true, skill = skill}
			end
		end
	end
	
	-- 方法3: 檢查技能描述
	for _, skill in sgs.list(player:getVisibleSkillList(true)) do
		local desc = skill:getDescription()
		if string.find(desc, "使用【杀】") or string.find(desc, "使用【殺】") then
			if string.find(desc, "不能使用【闪】") 
			or string.find(desc, "不能使用【閃】")
			or string.find(desc, "不可以使用【闪】")
			or string.find(desc, "不可以使用【閃】")
			or string.find(desc, "無法使用【闪】")
			or string.find(desc, "無法使用【閃】")
			or string.find(desc, "不可闪避")
			or string.find(desc, "不可閃避") then
				return {value = 25, unblockable = true, skill = skill:objectName()}
			end
		end
	end
	
	if player:hasSkill("fuqi") or player:hasSkill("tenyearfuqi") then
		return {value = 18, unblockable = true, skill = "fuqi"}
	end
	if  player:hasSkill("jiandao") then
		if slash and slash:isRed() then
			return {value = 18, unblockable = true, skill = "jiandao"}
		end
	end
	
	return nil
end

-- 無距離限制評估
sgs.ai_slash_benefit.no_distance_limit = function(self, player, slash)
	local value = 0
	local skills = {}

	local slash = slash or dummyCard("slash")
	local distance_correction = sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_DistanceLimit, player, slash)
	if distance_correction > 10 then
		value = value + 18
	end
	
	for _, skill in sgs.list(player:getVisibleSkillList(true)) do
		local desc = skill:getDescription()
		if (string.find(desc, "使用【杀】") or string.find(desc, "使用【殺】")) and
		   (string.find(desc, "無距離限制") or string.find(desc, "无距离限制") or 
		    string.find(desc, "無視距離") or string.find(desc, "无视距离")) then
			value = value + 12
			table.insert(skills, skill:objectName())
		end
	end
	
	if player:hasSkill("jiangchi") and player:hasFlag("JiangchiInvoke") then
		value = value + 20
		table.insert(skills, "jiangchi")
	end
	
	if player:hasSkill("tianyi") and player:hasFlag("TianyiSuccess") then
		value = value + 25
		table.insert(skills, "tianyi")
	end
	
	if player:hasFlag("InfinityAttackRange") or player:hasFlag("slashNoDistanceLimit") then
		value = value + 15
	end
	
	if value > 0 then
		return {value = value, no_distance_limit = true, skills = skills}
	end
	
	return nil
end

-- 額外目標評估
sgs.ai_slash_benefit.extra_target = function(self, player, slash)
	local slash = slash or dummyCard("slash")
	local extra_target_num = sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget, player, slash)
	
	if extra_target_num > 0 then
		return {value = extra_target_num * 10, extra_targets = extra_target_num}
	end
	
	return nil
end

-- 主函數：尋找最適合輔助使用殺的角色
function SmartAI:findPlayerToUseSlash(distance_limit, players, reason, slash, extra_targets, fixed_target)
    -- distance_limit: 距離限制 (若為 false，則模擬無距離限制)
    -- players: 可選的玩家列表 (若為 nil 則檢查所有友方)
    -- reason: 原因字符串 (附加到技能名上)
    -- slash: 預想使用的殺牌
    -- extra_targets: 允許的額外目標數
    -- fixed_target: 指定的攻擊目標
    
    local friends = players or self.friends_noself
    local candidates = {}
    
    -- 若沒有傳入 slash，動態生成一張虛擬殺用於評估
    local dummy_slash = slash or dummyCard("slash")
    extra_targets = extra_targets or 0
	fixed_target = fixed_target or nil
    if reason then
        dummy_slash:setSkillName(reason)
    end
    
    -- 緩存殺的屬性，避免在迴圈內重複獲取
    local nature = sgs.card_damage_nature[dummy_slash:getClassName()] or sgs.DamageStruct_Normal
    
    -- 評估每個友方角色使用殺的價值
    for _, friend in ipairs(friends) do
		local total_value = 0
		local all_benefits = {}
		
		-- 1. 遍歷所有殺增益評估函數 O(1) 查表
		if sgs.ai_slash_benefit then
			for benefit_type, benefit_func in pairs(sgs.ai_slash_benefit) do
				if type(benefit_func) == "function" then
					local result = benefit_func(self, friend, dummy_slash)
					if result and result.value then
						total_value = total_value + result.value
						-- 合併增益信息 (可供後續擴展或 Debug 使用)
						for k, v in pairs(result) do
							if k ~= "value" then
								if type(v) == "table" then
									if not all_benefits[k] then all_benefits[k] = {} end
									for _, item in ipairs(v) do
										table.insert(all_benefits[k], item)
									end
								else
									all_benefits[k] = v
								end
							end
						end
					end
				end
			end
		end
		
		-- 【完美結合點】：輕量級構建 dummy_use，精準觸發 ai_use_revises
		local dummy_use = { isDummy = true, from = friend, to = sgs.SPlayerList(), card = dummy_slash }
		
		-- 記下原始狀態，防止 Flag 污染下一個隊友
		local had_qinggang = dummy_slash:hasFlag("Qinggang") 
		
		-- 調用我們優化後的 O(1) aiConnect 緩存
		local connects = aiConnect(friend) 
		for _, ac in ipairs(connects) do
			local invoke = sgs.ai_use_revises[ac]
			if type(invoke) == "function" then
				invoke(self, dummy_slash, dummy_use)
			end
		end
		if dummy_use.card then
			local ignore_armor = dummy_slash:hasFlag("Qinggang") or dummy_slash:hasFlag("SlashIgnoreArmor")
		
			-- 3. 靜態評估目標威脅與傷害收益 (取代高成本的 aiUseCard 模擬)
			local valid_targets_count = 0
			
			if fixed_target then
				-- 針對指定目標進行評估
				if (not distance_limit or friend:inMyAttackRange(fixed_target)) 
					and not self:slashProhibit(dummy_slash, fixed_target, friend) 
					and self:slashIsEffective(dummy_slash, fixed_target, friend, ignore_armor) then
					
					local expected_damage = self:ajustDamage(friend, fixed_target, 1, dummy_slash, nature)
					if expected_damage > 0 then
						total_value = total_value + (expected_damage * 15)
						valid_targets_count = 1
						
						-- 額外計算無視防具的收益
						if dummy_slash:hasFlag("SlashIgnoreArmor") or ignore_armor then
							total_value = total_value + 12
						end
					end
				end
			else
				-- 尋找隊友攻擊範圍內的敵人
				for _, enemy in ipairs(self.enemies) do
					if (not distance_limit or friend:inMyAttackRange(enemy)) 
						and not self:slashProhibit(dummy_slash, enemy, friend)
						and self:slashIsEffective(dummy_slash, enemy, friend, ignore_armor) then
						
						local expected_damage = self:ajustDamage(friend, enemy, 1, dummy_slash, nature)
						if expected_damage > 0 then
							valid_targets_count = valid_targets_count + 1
							total_value = total_value + (expected_damage * 15)
							
							if dummy_slash:hasFlag("SlashIgnoreArmor") or ignore_armor then
								total_value = total_value + 12
							end
							
							-- 若已滿足殺的額外目標上限，停止尋找更多目標
							if valid_targets_count >= (1 + extra_targets) then
								break
							end
						end
					end
				end
			end
			-- 4. 比較攻擊範圍內的敵人數量 (提供基礎威懾價值)
			local enemies_in_range = 0
			for _, enemy in ipairs(self.enemies) do
				if (not distance_limit or friend:inMyAttackRange(enemy)) then
					enemies_in_range = enemies_in_range + 1
				end
			end
			total_value = total_value + enemies_in_range * 3
			
			-- 儲存候選人資料 (必須要有真實的輸出收益或範圍內有敵人才算有效)
			if total_value > 0 and (valid_targets_count > 0 or enemies_in_range > 0) then
				table.insert(candidates, {
					player = friend,
					value = total_value,
					benefits = all_benefits,
					enemies_in_range = enemies_in_range
				})
			end
		end
		if not had_qinggang and dummy_slash:hasFlag("Qinggang") then
			dummy_slash:setFlags("-Qinggang")
		end
    end
    
    -- 若 dummy_slash 是我們自己 clone 的虛擬卡牌，使用完畢後清理以防內存洩漏
    if not slash and dummy_slash:isVirtualCard() then
        table.insert(sgs._deferred_delete_cards, dummy_slash)
    end
    
    -- 按價值降序排序
    table.sort(candidates, function(a, b)
        return a.value > b.value
    end)
    
    -- 返回最佳候選人
    if #candidates > 0 then
        return candidates[1].player
    end
    
    return nil
end

function SmartAI:findPlayerToDiscard(flags,include_self,no_dis,players,reason)
	local friends,enemies = {},{}
	if players then
		for _,p in sgs.list(players)do
			if self:isEnemy(p) then table.insert(enemies,p)
			elseif self:isFriend(p) and (include_self or p:objectName()~=self.player:objectName())
			then table.insert(friends,p) end
		end
	else
		friends = include_self and self.friends or self.friends_noself
		enemies = self.enemies
	end
	flags = flags or "he"
	reason = reason or ""
	local player_table = {}
	no_dis = no_dis==false
	function IsDis(from,to)
		if reason=="zhujinqiyuan" then
			if from:distanceTo(to)>1
			then no_dis = false else no_dis = true end
		end
	end
	if type(flags)~="string" then return {} end
	self:sort(enemies)
	if flags:contains("e") then
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			local dangerous = self:getDangerousCard(enemy)
			if dangerous and self:doDisCard(enemy,dangerous,no_dis)
			then table.insert(player_table,enemy) end
		end
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if enemy:hasArmorEffect("EightDiagram")
			and enemy:getArmor() and not self:needToThrowArmor(enemy) then
				if self:doDisCard(enemy,enemy:getArmor():getEffectiveId(),no_dis)
				then table.insert(player_table,enemy) end
			end
		end
	end
	if flags:contains("j") then
		for _,friend in sgs.list(friends)do
			IsDis(self.player,friend)
			if (friend:containsTrick("indulgence") and not friend:hasSkill("keji") or friend:containsTrick("supply_shortage"))
			and (friend:containsTrick("qhstandard_indulgence") and not friend:hasSkill("keji") or friend:containsTrick("supply_shortage"))
			and not friend:containsTrick("YanxiaoCard") and not (friend:hasSkill("qiaobian") and not friend:isKongcheng())
			and self:doDisCard(friend,"j",no_dis)
			then table.insert(player_table,friend) end
		end
		for _,friend in sgs.list(friends)do
			IsDis(self.player,friend)
			if self:hasWizard(enemies,true)
			and friend:containsTrick("lightning")
			and self:doDisCard(friend,"j",no_dis)
			then table.insert(player_table,friend) end
		end
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if self:hasWizard(enemies,true)
			and enemy:containsTrick("lightning")
			and self:doDisCard(enemy,"j",no_dis)
			then table.insert(player_table,enemy) end
		end
	end
	if flags:contains("e") then
		for _,friend in sgs.list(friends)do
			IsDis(self.player,friend)
			if self:doDisCard(friend,"e",no_dis)
			then table.insert(player_table,friend) end
		end
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if self:doDisCard(enemy,"e",no_dis) then
				local valuable = self:getValuableCard(enemy)
				if valuable and self:doDisCard(enemy,valuable,no_dis)
				then table.insert(player_table,enemy) end
			end
		end
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if self:hasSkills(sgs.need_equip_skill, enemy) then
				for _,e in sgs.list(enemy:getEquips())do
					if self:doDisCard(enemy,e:getId(),no_dis)
					then table.insert(player_table,enemy) break end
				end
			end
		end
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if enemy:hasSkills("jijiu|beige|mingce|weimu|heg_qingcheng") then
				for _,e in sgs.list(enemy:getEquips())do
					if self:doDisCard(enemy,e:getId(),no_dis)
					then table.insert(player_table,enemy) break end
				end
			end
		end
	end
	if flags:contains("h") then
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if enemy:getHandcardNum()<=2 and enemy:getHandcardNum()>0
			and not(hasTuntianEffect(enemy) and not enemy:hasFlag("CurrentPlayer")) then
				local flag = string.format("%s_%s_%s","visible",self.player:objectName(),enemy:objectName())
				for _,h in sgs.list(enemy:getHandcards())do
					if (h:hasFlag("visible") or h:hasFlag(flag))
					and (h:isKindOf("Peach") or h:isKindOf("Analeptic")) 
					and self:doDisCard(enemy,h:getEffectiveId(),no_dis)
					then table.insert(player_table,enemy) end
				end
			end
		end
	end
	if flags:contains("e") then
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if enemy:hasEquip()
			and self:doDisCard(enemy,"e",no_dis)
			then table.insert(player_table,enemy) end
		end
	end
	if flags:contains("j") then
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if self:doDisCard(enemy,"j",no_dis)
			then table.insert(player_table,enemy) end
		end
	end
	if flags:contains("h") then
		self:sort(enemies,"handcard")
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if self:hasSkills(sgs.dont_kongcheng_skill, enemy) then
				if self:doDisCard(enemy,"h",no_dis)
				then table.insert(player_table,enemy) end
			end
		end
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if self:hasSkills(sgs.cardneed_skill, enemy) then
				if self:doDisCard(enemy,"h",no_dis)
				then table.insert(player_table,enemy) end
			end
		end
		for _,enemy in sgs.list(enemies)do
			IsDis(self.player,enemy)
			if self:doDisCard(enemy,"h",no_dis)
			then table.insert(player_table,enemy) end
		end
		local zhugeliang = self.room:findPlayerBySkillName("kongcheng")
		if zhugeliang then
			IsDis(self.player,zhugeliang)
			if self:isFriend(zhugeliang) and zhugeliang:getHandcardNum()==1
			and self:getEnemyNumBySeat(self.player,zhugeliang)>0 and zhugeliang:getHp()<=2
			and self:doDisCard(zhugeliang,"h",no_dis)
			then table.insert(player_table,zhugeliang) end
		end
		for _,friend in sgs.list(friends)do
			IsDis(self.player,friend)
			if hasTuntianEffect(friend) then
				if self:doDisCard(friend,"h",no_dis)
				then table.insert(player_table,friend) end
			end
		end
	end
 	local new_player_table = {}	--有的角色重复加入了，需要去重
	for _,p in sgs.list(player_table)do
		if table.contains(new_player_table,p)
		then else table.insert(new_player_table,p) end
	end
	-- Add scoring function
    local function scoreTarget(player)
        local score = 0
        if self:isEnemy(player) then
            score = score + 100
            score = score + player:getHandcardNum() * 5
            if self:getDangerousCard(player) then score = score + 50 end
            if self:getValuableCard(player) then score = score + 30 end
        else
            -- Friend scoring for removing bad cards
            if player:containsTrick("indulgence") or player:containsTrick("supply_shortage") or player:containsTrick("Dragon_indulgence") or player:containsTrick("qhstandard_indulgence") then
                score = score + 80
            end
            if hasTuntianEffect(player) then score = score + 20 end
        end
        return score
    end
    
    -- Sort by score descending
    table.sort(new_player_table, function(a, b)
        return scoreTarget(a) > scoreTarget(b)
    end)
    
    return new_player_table
end

function SmartAI:findPlayerToDraw(include_self,drawnum,count)
	drawnum = drawnum or 1
	local friends,tos = {},{}
	-- The two roster reads can return different wrappers for the same
	-- player. Use native equality and keep the lists in selection order.
	local seen = sgs.PlayerSet and sgs.PlayerSet()
	local function contains(list, p)
		if seen and type(p)=="userdata" then return seen:contains(p) end
		return table.contains(list,p)
	end
	local function append(list, p)
		if seen and type(p)=="userdata" then seen:insert(p) end
		table.insert(list,p)
	end
	for _,p in sgs.list(include_self and self.room:getAlivePlayers() or self.room:getOtherPlayers(self.player))do
		if self:isFriend(p) and self:canDraw(p) and self:needDraw(p,drawnum)
		and not(drawnum<=2 and p:isKongcheng() and p:hasSkill("kongcheng"))
		then append(friends,p) end
	end
	for _,p in sgs.list(include_self and self.room:getAlivePlayers() or self.room:getOtherPlayers(self.player))do
		if self:isFriend(p) and self:canDraw(p) and not contains(friends,p)
		and not(drawnum<=2 and p:isKongcheng() and p:hasSkill("kongcheng"))
		then append(friends,p) end
	end

	-- The friends list can be changed by a sort override. Its single
	-- AssistTarget check below still sees the live list after sorting.
	if seen then seen:clear() end
	local function addTarget(p)
		if not contains(tos,p) then append(tos,p) end
	end
	self:sort(friends)
	for _,friend in sgs.list(friends)do
		if friend:getHandcardNum()<2 and not self:needKongcheng(friend) and not self:willSkipPlayPhase(friend) and self:canDraw(friend) then
			addTarget(friend)
		end
	end

	local at = self:AssistTarget()
	if at and table.contains(friends,at) and not self:willSkipPlayPhase(at) and self:canDraw(at)
	and (at:getHandcardNum()<at:getMaxCards()*2 or at:getHandcardNum()<self.player:getHandcardNum()) then
		addTarget(at)
	end

	for _,friend in sgs.list(friends)do
		if friend:hasSkills(sgs.cardneed_skill) and not self:willSkipPlayPhase(friend) and self:canDraw(friend) then
			addTarget(friend)
		end
	end

	self:sort(friends,"handcard")
	for _,friend in sgs.list(friends)do
		if not self:needKongcheng(friend) and not self:willSkipPlayPhase(friend) and self:canDraw(friend) then
			addTarget(friend)
		end
	end
	return count and tos or tos[1]
end

-- @param damage The base damage amount (default: 1)
-- @param player The source player of the damage
-- @param nature Damage nature: "N"(normal), "F"(fire), "T"(thunder) (default: "N")
-- @param targets Optional player list to search (default: all other players)
-- @param base_value Minimum value threshold for inclusion (default: 0)
-- @param card Optional card object for accurate damage/nature calculation
-- @return A sorted table of valid targets with positive value, best targets first
function SmartAI:findPlayerToDamage(damage,player,nature,targets,base_value,card)
	damage = damage or 1
	base_value = base_value or 0	
	targets = targets or self.room:getOtherPlayers(player)
	targets = sgs.QList2Table(targets)
	if #targets<2 then return targets end
	
	-- Auto-detect nature from card if not specified
	if card and not nature then
		nature = sgs.card_damage_nature[card:getClassName()] or "N"
	end
	nature = nature or "N"
	
	function getDamageValue(target,self_only)
		-- Early validation checks using modern functions
		if not self_only then
			-- Check if damage is effective at all
			if not self:damageIsEffective(target,nature,player) then
				return -999
			end
			
			-- Check comprehensive damage feasibility
			if self:isEnemy(target) then
				if not self:canDamage(target,player,card) then
					return -999  -- Can't damage this enemy effectively
				end
			elseif self:isFriend(target) then
				-- For friends, check if we should avoid hurting them
				if self:dontHurt(target,player) then
					return -999  -- Protected friend, don't damage
				end
				-- Only damage friends if they benefit from it
				local need_lose = self:needToLoseHp(target,player,card,true)
				if not need_lose then
					return -999  -- Friend doesn't benefit from damage
				end
			end
		end
		
		local value,count = 0,self:ajustDamage(player,target,damage,card,nature)
		if count>0 then
			value = value+count*20 --设1牌价值为10，且1体力价值2牌，1回合价值2.5牌，下同
			local hp = target:getHp()
			local deathFlag = count>=hp and count>=hp+self:getAllPeachNum(target)
			if deathFlag then
				value = value+500
			else
				if hp>=getBestHp(target)+count then value = value-2 end
				if self:isWeak(target) then value = value+15
				else value = value+12-sgs.getDefense(target) end
				if hp<=count then
					if target:faceUp() and target:hasSkill("jiushi")
					then value = value+25 end
				end
				if self:needToLoseHp(target,player,card) then
					value = value-5
					if target:hasSkill("nosyiji") then value = value-20*count end
					if target:hasSkill("yiji") then value = value-10*count end
					if target:hasSkill("jieming") then
						local chaofeng = self:getJiemingChaofeng(target)
						if chaofeng>0 then value = value-(5-chaofeng)*5
						else value = value+chaofeng*5 end
					end
					if target:hasSkill("guixin") then
						local x = 0
						value = value+25
						for _,p in sgs.list(self.room:getOtherPlayers(target))do
							if p:getCardCount(true,true)>0 then
								if self:isFriend(p,target)
								then if p:getJudgingArea():length()>0 then value = value-5 end
								elseif p:isNude() then value = value+5 end
								x = x+1
							end
						end
						if not hasManjuanEffect(target)
						then value = value-x*10 end
					end
					if target:hasSkill("chengxiang") then value = value+15 end
					if target:hasSkill("noschengxiang") then value = value+15 end
				end
				for _,sk in ipairs(sgs.getPlayerSkillList(target)) do
					local ts = sgs.Sanguosha:getTriggerSkill(sk:objectName())
					if ts and ts:hasEvent(sgs.Damaged) then
						value = value+10
					end
				end
				if count > 1 and self:cantDamageMore(player, target) then
					value = value - 15
				end
			end
			if self:isFriend(target) then value = -value
			elseif not self:isEnemy(target) then value = value/2 end
			if self_only or nature=="N" then
			elseif target:isChained() then
				for _,p in sgs.list(self.room:getOtherPlayers(target))do
					if p:isChained() then
						value = value+getDamageValue(p,true)
					end
				end
				--add
				if target:hasSkill("kechengshishou") and target:hasSkill("kechengcangchu") and target:getMark("Qingchengkechengcangchu") == 0 and nature == "F" then value = value+15 end
			end
			if self:cantbeHurt(target,player,count) then value = value-800 end
			if deathFlag and self.role=="renegade" and target:getRole()=="lord"
			and target:aliveCount()>2 then value = value-1000 end
		end
		return value
	end
	local bcv = {}
	for _,p in sgs.list(targets)do
		bcv[p:objectName()] = getDamageValue(p)
	end
	local function func(a,b)
		return bcv[a:objectName()]>bcv[b:objectName()]
	end
	table.sort(targets,func)
	local result = {}
	for _,p in sgs.list(targets)do
		if bcv[p:objectName()]>base_value
		then table.insert(result,p) end
	end
		
	return result
end

--- Simplified helper: Find the best enemy to damage
-- Common use case wrapper that filters to only return enemies
-- @param damage Base damage amount (default: 1)
-- @param nature Damage nature "N"/"F"/"T" (default: "N")
-- @param min_value Minimum value threshold (default: 5)
-- @param card Optional card object for accurate calculation
-- @return The best enemy target, or nil if none suitable
function SmartAI:findBestDamageTarget(damage, nature, min_value, card)
	damage = damage or 1
	nature = nature or "N"
	min_value = min_value or 5
	
	local targets = self:findPlayerToDamage(damage, self.player, nature, nil, min_value, card)
	return targets[1]
end

function SmartAI:dontRespondPeachInJudge(judge)
	local peach_num = self:getCardsNum("Peach")
	if peach_num<1 then return false end
	if self:willSkipPlayPhase() and peach_num>self:getOverflow(self.player,true) then return false end
	local card = self:getCard("Peach")
	if card then
		local dummy_use = dummy()
		self:useCardPeach(card,dummy_use)
		if dummy_use.card and dummy_use.card:isKindOf("Peach") then return true end
	end
	if peach_num<=self.player:getLostHp()
	or self:isWeak(self.friends)
	then return true end
	--judge.reason:baonue,neoganglie,ganglie,caizhaoji_hujia
	if judge.reason=="tuntian" and judge.who:getMark("zaoxian")<1
	and judge.who:getPile("field"):length()<2 then return true
	elseif (judge.reason=="EightDiagram" or judge.reason=="bazhen")
	and (not self:isWeak(judge.who) or judge.who:hasSkills(sgs.masochism_skill))
	and self:isFriend(judge.who) then return true
	elseif judge.reason=="nosmiji" and judge.who:getLostHp()==1
	then return true
	elseif judge.reason=="shaoying"
	and sgs.shaoying_target then
		if sgs.shaoying_target:hasArmorEffect("Vine") and sgs.shaoying_target:getHp()>3
		or sgs.shaoying_target:getHp()>2 then return true end
	elseif judge.reason:contains("tieji")
	or judge.reason:contains("qianxi")
	or judge.reason:contains("beige")
	then return true end
	return false
end

function CanUpdateIntention(p)
	local rn = 0
	for _,ap in sgs.qlist(global_room:getAlivePlayers())do
		if sgs.ai_role[ap:objectName()]=="rebel" then rn = rn+1 end
	end
	return not(sgs.ai_role[p:objectName()]=="rebel" and rn>=sgs.playerRoles.rebel
	or sgs.ai_role[p:objectName()]=="neutral" and rn>sgs.playerRoles.rebel/2)
end

function SmartAI:AssistTarget()
	if self.ai_AssistTarget_off then return end
	if not self.ai_AssistTarget or self.ai_AssistTarget:isDead() then
		local human_count = 0
		for _,p in sgs.qlist(self.room:getAlivePlayers())do
			if p:getState()~="robot" then
				human_count = human_count+1
				self.ai_AssistTarget = p
			end
		end
		self.ai_AssistTarget_off = human_count~=1
	end
	if self.ai_AssistTarget and self.ai_AssistTarget~=self.player and self:isFriend(self.ai_AssistTarget)
	and self:getOverflow(self.ai_AssistTarget)==2 and not self.ai_AssistTarget:hasSkill("nosjuejing")
	then return self.ai_AssistTarget end
end

function SmartAI:findFriendsByType(prompt,player)
	player = player or self.player
	local friends = self:getFriends(player,true)
	if #friends<1 then return false end
	if prompt==sgs.Friend_Draw then
		for _,friend in sgs.list(friends)do
			if not friend:hasSkill("manjuan") and not self:needKongcheng(friend,true) then return true end
		end
	elseif prompt==sgs.Friend_Male then
		for _,friend in sgs.list(friends)do
			if friend:isMale() then return true end
		end
	elseif prompt==sgs.Friend_MaleWounded then
		for _,friend in sgs.list(friends)do
			if friend:isMale() and friend:isWounded() then return true end
		end
	elseif prompt==sgs.Friend_Weak then
		for _,friend in sgs.list(friends)do
			if self:isWeak(friend) then return true end
		end
	end
	return prompt==sgs.Friend_All
end

local function hasSkipPhaseMark(room, mark)
	-- findPlayerWithMark follows this same ordered roster and tests > 0.
	if room.findPlayerWithMark then return room:findPlayerWithMark(mark)~=nil end
	for _,p in sgs.list(room:getAllPlayers()) do
		if p:getMark(mark)>0 then return true end
	end
	return false
end

-- The base policy uses elseif. Inovation tests both relationships,
-- including a second live query after a friendly card conversion.
local rosterIterator = sgs.qlist
function SmartAI:estimateNullificationBalance(player, players, independent)
	local balance = 0
	local names, target, own, friendly, hostile
	local mayIndex = type(players)=="userdata" and sgs.qlist==rosterIterator
	if keep_profile then keep_profile.null_walks=keep_profile.null_walks+1 end
	for _,p in sgs.qlist(players)do
		if keep_profile then keep_profile.null_seats=keep_profile.null_seats+1 end
		local id, sameSide, friend, quiet
		if names then
			id = p:objectName()
			if keep_profile then keep_profile.null_indexed=keep_profile.null_indexed+1 end
			sameSide = names[id]==true
			friend = id==target or sameSide==friendly
		else
			friend = self:isFriend(p,player)
		end
		if friend then
			local count
			count,quiet = rosterEstimate("Nullification",p,self.player)
			balance = balance+count
			if not quiet then names = nil end
		end
		if independent or not friend then
			local enemy
			if names then
				enemy = id~=target and sameSide==hostile
			else
				enemy = self:isEnemy(p,player)
			end
			if enemy then
				local count
				count,quiet = rosterEstimate("Nullification",p,self.player)
				balance = balance-count
				if not quiet then names = nil end
			end
		end
		-- Only index the first run of pure reads. A callback ends the run.
		-- At most one index is built, even when every seat shows a card.
		if mayIndex and quiet then
			mayIndex = false
			names,target,own = relationScan(self,player,true)
			if names then
				friendly = names[target]==true
				hostile = own~=target and aiPlayerInList(self.enemies,player)
			end
		end
	end
	return balance
end

function SmartAI:willSkipPlayPhase(player,NotContains_Null)
	player = player or self.player
	--add
	if player:hasSkill("zhiyujz_jx") or player:hasSkill("zhiyujz_jz") then
		return true
	end
	if player:isSkipped(sgs.Player_Play) then return true end
	local fhh = self.room:findPlayerBySkillName("noszhuikong")
	if fhh and fhh~=player and fhh:getHandcardNum()>1 and fhh:isWounded()
	and self:isEnemy(player,fhh) and not player:isKongcheng() and not self:isWeak(fhh) then
		local max_card = self:getMaxCard(fhh)
		local player_max_card = self:getMaxCard(player)
		if max_card and player_max_card and max_card:getNumber()>player_max_card:getNumber()
		or max_card and max_card:getNumber()>=12 then return true end
	end
	local friend_snatch_dismantlement,friend_null = 0,0
	if self.player:getPhase()<=sgs.Player_Play and self.player~=player and self:isFriend(player) then
		for _,h in sgs.qlist(self.player:getCards("he"))do
			if isCard("Snatch",h,self.player) and self.player:distanceTo(player)==1
			or isCard("Dismantlement",h,self.player) then
				local trick = dummyCard("dismantlement")
				trick:addSubcard(h)
				if self:hasTrickEffective(trick,player,self.player)
				then friend_snatch_dismantlement = friend_snatch_dismantlement+1 end
			end
		end
	end
	if NotContains_Null~=true then
		friend_null = self:estimateNullificationBalance(player,self.room:getAlivePlayers(),false)
	end
	if player:containsTrick("indulgence") then
		if player:containsTrick("YanxiaoCard") 
		or player:hasSkills("keji|conghui")
		or player:getHandcardNum()>0 and player:hasSkill("qiaobian") then return false end
		if friend_null+friend_snatch_dismantlement>1 then return false end
		local i,to = self:getFinalRetrial(player)
		if i==1 and self:getSuitNum("heart",true,to)>0
		then return false end
		for _,c in sgs.qlist(player:getJudgingArea())do
			if string.find(c:objectName(),"kehexumou") and player:hasSkill("dl_yanxiao") then 
				return false 
			end
		end
		return true
	end
	if player:containsTrick("qhstandard_indulgence") then
		if player:containsTrick("YanxiaoCard")
		or player:hasSkills("keji|conghui")
		or not player:isKongcheng() and player:hasSkill("qiaobian") then return false end
		if friend_null+friend_snatch_dismantlement>1 then return false end
		local i,to = self:getFinalRetrial(player)
		if i==1 and self:getSuitNum("heart",true,to)>0
		then return false end
		for _,c in sgs.qlist(player:getJudgingArea())do
			if string.find(c:objectName(),"kehexumou") and player:hasSkill("dl_yanxiao") then 
				return false 
			end
		end
		return true
	end
	--add
	local caifuren = self.room:findPlayerBySkillName("meizlduyan")
	if caifuren and caifuren:objectName() ~= player:objectName() and self:isEnemy(player, caifuren)
		and caifuren:canPindian(player) and not self:isWeak(caifuren)
	then
		local max_card = self:getMaxCard(caifuren)
		local player_max_card = self:getMaxCard(player)
		if max_card and player_max_card and max_card:getNumber() > player_max_card:getNumber()
			or max_card and max_card:getNumber() >= 12 then
			return true
		end
	end
	if player:getMark("@meizlsepoxiao") > 0 then
		return true
	end
	if player:getMark("&kejiexianmabicp") > 0 then
		return true
	end
	if player:getMark("@SE_Mafuyu") > 0 then
		return true
	end
	if player:hasSkill("SE_Qizhuang") then
		return true
	end
	if player:hasSkill("chenmohy") then
		return true
	end
	--add
	if player:getMark("&kejiexianmabicp") > 0 then
		return true
	end
	if player:getMark("&basuran+:+play_lun") > 0 then
		return true
	end
	if hasSkipPhaseMark(self.room, "fzndz_3") then return true end
	if not player.hasMarkWithPrefix or player:hasMarkWithPrefix("sfofl_yufeng") then
		for _,mark in sgs.list(matchingMarkNames(player,"sfofl_yufeng")) do
			if string.find(mark, "sfofl_yufeng") and player:getMark(mark) > 0 and string.startsWith(mark, "sfofl_yufeng")  then
				local suit = mark:split("+")[3]:split("_")[1]
				if suit == "spade" then
					return true
				end
			end
		end
	end
	return false
end

function SmartAI:willSkipDrawPhase(player,NotContains_Null)
	player = player or self.player
	if player:getMark("&yizheng")+player:getMark("&zhibian")+player:getMark("kuanshi_skip")>0
	then return true end
	local friend_null,friend_snatch_dismantlement = 0,0
	if NotContains_Null~=true then
		friend_null = self:estimateNullificationBalance(player,self.room:getAlivePlayers(),false)
	end
	if self.player:getPhase()<=sgs.Player_Play
	and self.player~=player and self:isFriend(player) then
		for _,h in sgs.qlist(self.player:getCards("he"))do
			if isCard("Snatch",h,self.player) and self.player:distanceTo(player)==1
			or isCard("Dismantlement",h,self.player) then
				local trick = dummyCard("dismantlement")
				trick:addSubcard(h)
				if self:hasTrickEffective(trick,player,self.player)
				then friend_snatch_dismantlement = friend_snatch_dismantlement+1 end
			end
		end
	end
	if player:containsTrick("supply_shortage") then
		if player:containsTrick("YanxiaoCard") 
		or player:hasSkills("shensu|jisu")
		or player:getHandcardNum()>0 and player:hasSkill("qiaobian") then return false end
		if friend_null+friend_snatch_dismantlement>1 then return false end
		local i,to = self:getFinalRetrial(player)
		if i==1 and self:getSuitNum("club",true,to)>0
		then return false end
		for _,c in sgs.qlist(player:getJudgingArea())do
			if string.find(c:objectName(),"kehexumou") and player:hasSkill("dl_yanxiao") then 
				return false 
			end
		end
		return true
	end
	--add
	if player:getMark("&kejiexianmabimp") > 0 then
		return true
	end
	if player:getMark("&basuran+:+draw_lun") > 0 then
		return true
	end
	if hasSkipPhaseMark(self.room, "fzndz_2") then return true end
	if not player.hasMarkWithPrefix or player:hasMarkWithPrefix("sfofl_yufeng") then
		for _,mark in sgs.list(matchingMarkNames(player,"sfofl_yufeng")) do
			if string.find(mark, "sfofl_yufeng") and player:getMark(mark) > 0 and string.startsWith(mark, "sfofl_yufeng") then
				local suit = mark:split("+")[3]:split("_")[1]
				if suit == "heart" then
					return true
				end
			end
		end
	end
	if player:getPile("sfofl_zhengjing"):length() > 0 then
		return true
	end


	return false
end

function SmartAI:willSkipDiscardPhase(player)
	player = player or self.player
	--克己、巧变、界神速、奋励
	if player:getMark("&mobilexinyinju")>0
	or player:hasSkill("conghui")
	then return true end
	if player:hasSkill("xingzhao") then
		local wounded = 0
		for _,p in sgs.qlist(self.room:getAlivePlayers())do
			if p:isWounded() then wounded = wounded+1 end
			if wounded>=3 then return true end
		end
	end
	--add
	if hasSkipPhaseMark(self.room, "fzndz_4") then return true end
	if player:getMark("&basuran+:+discard_lun") > 0 then
		return true
	end
	for _,mark in sgs.list(matchingMarkNames(player,"sfofl_yufeng")) do
		if string.find(mark, "sfofl_yufeng") and player:getMark(mark) > 0 then
			local suit = mark:split("+")[3]:split("_")[1]
			if suit == "spade" then
				return true
			end
		end
	end


	return false
end


function hasBuquEffect(player)
	if player:hasSkill("buqu") and player:getPile("buqu"):length()<=4 then return true end
	if player:hasSkill("nosbuqu") and player:getPile("nosbuqu"):length()<=4 then return true end
	for _, s in ipairs(aiConnect(player)) do
		local skill_func = sgs.ai_hasBuquEffect_skill[s]
		if type(skill_func) == "function" then
			if skill_func(player) then return true end
		end
	end
	
	return false
end


function canNiepan(player)
	if player:hasSkill("niepan") and player:getMark("@nirvana")>0 then return true end
	if player:hasSkill("mobileniepan") and player:getMark("@mobileniepanMark")>0 then return true end
	if player:hasSkill("olniepan") and player:getMark("@olniepanMark")>0 then return true end
	if player:hasSkill("mouniepan") and player:getMark("@mouniepan")>0 then return true end
	if player:hasSkill("mouzhiba") and player:getMark("@mouzhiba")>0 then return true end
	if player:hasSkill("mouzhibas") and player:getMark("@mouzhibas")>0 then return true end
	if player:hasSkill("fuli") and player:getMark("@laoji")>0 then return true end

	for _, s in ipairs(aiConnect(player)) do
		local skill_func = sgs.ai_canNiepan_skill[s]
		if type(skill_func) == "function" then
			if skill_func(player) then return true end
		end
	end
	
	return false
end

function SmartAI:adjustAIRole()
	sgs.explicit_renegade = false
	for _,ap in sgs.qlist(self.room:getAlivePlayers())do
		if ap:getRole()~="lord" then
			sgs.roleValue[ap:objectName()]["renegade"] = 0
			if ap:getRole()=="renegade" then sgs.explicit_renegade = true end
			if ap:getRole()=="rebel" then sgs.roleValue[ap:objectName()]["loaylist"] = -65535
			else sgs.roleValue[ap:objectName()][ap:getRole()] = 65535 end
			sgs.ai_role[ap:objectName()] = ap:getRole()
		end
	end
end

function hasWulingEffect(element)
	if not element:startsWith("@") then element = "@"..element end
	for _,p in sgs.list(global_room:getAlivePlayers())do
		if p:getMark(element)>0 and p:hasSkill("wuling")
		then return true end
	end
end


function hasTuntianEffect(to,need_zaoxian)
	if to:hasSkills("tuntian|mobiletuntian|oltuntian") and to:getPhase()==sgs.Player_NotActive then
		return not need_zaoxian or to:hasSkills("zaoxian|olzaoxian")
	end

	for _, s in ipairs(aiConnect(to)) do
		local skill_func = sgs.ai_hasTuntianEffect_skill[s]
		if type(skill_func) == "function" then
			if skill_func(to, need_zaoxian) then return true end
		end
	end
	
	return false
end

function SmartAI:isValueSkill(skill_name,player,HighValue)
	player = player or self.player
	if string.find(sgs.bad_skills,skill_name) then return false end
	if (skill_name=="buqu" or skill_name=="nosbuqu") and hasBuquEffect(player) and (not HighValue or player:getHp()<=1) then return true end
	if not HighValue then
		local powerful_skills = {"zhiheng","tenyearzhiheng","jijiu"}	--待补充
		if table.contains(powerful_skills,skill_name) then return true end
	end
	local skill = sgs.Sanguosha:getSkill(skill_name)
	if not skill then return false end
	if skill:isLimitedSkill() and skill:getLimitMark()~="" and player:getMark(skill:getLimitMark())>0 then return true end
	if skill:getFrequency()==sgs.Skill_Wake and player:getMark(skill_name)==0 then
		if not HighValue then return true end
		if skill_name=="fengliang" then return true end
		if skill_name=="baiyin" and (player:getMark("&bear")>=4 or player:hasSkill("renjie")) then return true end
		if skill_name=="chuyuan" and (player:getPile("cychu"):length()>=3 or player:hasSkill("chuyuan")) then return true end
		if skill_name=="tianxing" and (player:getPile("cychu"):length()>=3 or player:hasSkill("chuyuan")) then return true end
		if skill_name=="baoling" and player:getMark("HengzhengUsed")>=1 then return true end
		if skill_name=="poshi" and (not player:hasEquipArea() or player:getHp()==1) then return true end
		if (skill_name=="hongju" or skill_name=="olhongju" or skill_name=="mobilehongju")	--暂且不管需不需要有死亡角色了
		and (player:getPile("rong"):length()>=3 or player:hasSkills("zhengrong|olzhengrong|mobilezhengrong")) then return true end
		if (skill_name=="zhiji" or skill_name=="mobilezhiji" or skill_name=="olzhiji") and player:isKongcheng() then return true end
		if skill_name=="mobilehunzi" and player:getHp()<=2 then return true end
		if skill_name=="hunzi" and player:getHp()==1 then return true end
		if skill_name=="mobilechengzhang" and player:getMark("&mobilechengzhang")+player:getMark("mobilechengzhang_num")>=7 then return true end
		if (skill_name=="zaoxian" or skill_name=="olzaoxian")
		and (player:getPile("field"):length()>=3 or hasTuntianEffect(player)) then return true end
		if (skill_name=="ruoyu" or skill_name=="olruoyu") and player:isLowestHpPlayer() then return true end
		if skill_name=="nosbaijiang" and player:getEquips():length()>=3 then return true end
		if skill_name=="noszili" and (player:getPile("nospower"):length()>=3 or player:hasSkill("nosyexin")) then return true end
		if skill_name=="zili" and (player:getPile("power"):length()>=3 or player:hasSkills("quanji|mobilequanji")) then return true end
		if skill_name=="zhiri" and (player:getPile("burn"):length()>=3 or player:hasSkill("fentian")) then return true end
		if skill_name=="oljixi" and player:getMark("oljixi_turn")>=2 then return true end
		if (skill_name=="wuji" or skill_name=="newwuji") and player:getMark("damage_point_round")>=3 then return true end
		if skill_name=="juyi" and player:isWounded() and player:getMaxHp()>player:aliveCount() then return true end
		if skill_name=="choujue" and math.abs(player:getHandcardNum()-player:getHp())>=3 then return true end
		if skill_name=="beishui" and (player:getHandcardNum()<2 or player:getHp()<2) then return true end
		if skill_name=="longyuan" and player:getMark("&yizan")>=3 then return true end
		if skill_name=="zhanyuan" and player:getMark("&zhanyuan_num")+player:getMark("zhanyuan_num")>7 then return true end
		if skill_name=="secondzhanyuan" and player:getMark("&secondzhanyuan_num")+player:getMark("secondzhanyuan_num")>7 then return true end
		if skill_name=="baijia" and player:getMark("&baijia_num")+player:getMark("baijia_num")>=7 then return true end
		if skill_name=="diaoling" and player:getMark("&mubing")+player:getMark("mubing_num")>=6 then return true end
		if skill_name=="shanli" and player:getTag("BaiyiUsed"):toBool() and #player:getTag("Jinglve_targets"):toStringList()>=2 then return true end
		if skill_name=="zhanshen" and player:isWounded() and (player:getMark("zhanshen_fight")>0 or player:getMark("@fight")>0) then return true end
		if skill_name=="qianxin" and player:isWounded() then return true end
		if skill_name=="qinxue" then
			n = player:getHandcardNum()-player:getHp()
			if sgs.Sanguosha:getPlayerCount(sgs.getMode)>=7 and n>=2
			or n>=3 then return true end
		end
		if skill_name=="jiehuo" and player:getMark("@shouye")>=7 then return true end
		if skill_name=="kegou" and player:getKingdom()=="wu" then
			for _,p in sgs.list(player:getAliveSiblings())do
				if p:getKingdom()=="wu" and not p:getRole()=="lord" then return false end
			end
			return true
		end
		if skill_name=="fanxiang" then
			for _,p in sgs.list(self.room:getAlivePlayers())do
				if p:getTag("liangzhu_draw"..player:objectName()):toBool() and p:isWounded() then return true end
			end
		end
		if skill_name=="jspdanqi" and player:getHandcardNum()>player:getHp() and self.room:getLord()~=nil and not string.find(self.room:getLord():getGeneralName(),"liubei")
		and (not self.room:getLord():getGeneral2() or not string.find(self.room:getLord():getGeneral2Name(),"liubei")) then return true end
		if skill_name=="danji" and player:getHandcardNum()>player:getHp() and self.room:getLord()~=nil and not string.find(self.room:getLord():getGeneralName(),"caocao")
		and (not self.room:getLord():getGeneral2() or not string.find(self.room:getLord():getGeneral2Name(),"caocao")) then return true end
		if skill_name=="jinsanchen" and (player:getMark("&jinsanchen")>=3 or player:hasSkill("jinsanchen")) then return true end
		if skill_name=="mobilezhisanchen" and (player:getMark("&mobilezhiwuku")>=3 or player:hasSkill("mobilezhiwuku")) then return true end
		if skill_name=="zongfan" and player:getMark("tunjiang_skip_play-Clear")<=0 and player:getMark("mouni-Clear")>0 then return true end
		if skill_name=="tenyearmoucheng" and player:getMark("tenyearlianji_choice_1")>0 and player:getMark("tenyearlianji_choice_2")>0 then return true end
		if skill_name=="olmoucheng" and (player:getMark("&ollianji")>=3 or player:hasSkill("ollianji")) then return true end
		if skill_name=="secondolmoucheng" and player:getMark("&ollianjidamage")>0 then return true end
		if skill_name=="mobilemoucheng" and player:getMark("&mobilelianji")>2 then return true end
	end
	return false
end

function SmartAI:needToThrowCard(to,flags,dis,give,draw)
	to = to or self.player
	flags = flags or "he"
	if not give and not draw then dis = true end
	if flags:contains("h") and not to:isKongcheng() then
		if not self:hasLoseHandcardEffective(to) and not dis
		or (dis or give) and self:needKongcheng(to,false,true)
		or draw and to:hasSkill("lirang") and self:findFriendsByType(sgs.Friend_Draw,to)
		or draw and to:hasSkill("shangjian") and to:getMark("shangjian-Clear")<to:getHp()
		or hasTuntianEffect(to)
		then return true end
	end
	if flags:contains("e") and to:hasEquip()
	and not(to:getEquips():length()==1 and self:keepWoodenOx(to)) then
		if self:loseEquipEffect(to) and (to:getOffensiveHorse() or to:getWeapon())
		or draw and to:hasSkill("shangjian") and to:getMark("shangjian_lose_card_num-Clear")<to:getHp() and (to:getOffensiveHorse() or to:getWeapon())
		or not dis and to:hasArmorEffect("SilverLion") and to:isWounded() and not self:needToLoseHp(to,self.player,false,true,true) and not to:hasSkill("dingpan")
		or draw and to:hasSkill("shanjia") and to:getMark("&shanjia")<3
		or self:needToThrowArmor(to)
		or hasTuntianEffect(to)
		then return true end
	end
	if flags:contains("j") then
		if (to:containsTrick("indulgence") or to:containsTrick("supply_shortage")) and not to:containsTrick("YanxiaoCard") then return true end
		if (to:containsTrick("qhstandard_indulgence")) and not to:containsTrick("YanxiaoCard") then return true end
	end
	return false
end

function SmartAI:keepCard(c,p,disPeach,asPeach)
	if not c then return true end
	p = p or self.player
	if c:isKindOf("WoodenOx")
	and p:getPile("wooden_ox"):length()>0 then 
		if asPeach then 
			for _,id in sgs.list(p:getPile("wooden_ox"))do
				if isCard("Peach",id,p) then return true end
			end
			return false
		end
		return true 
	end
	if not disPeach and c:isKindOf("Peach") then return true end
	return false
end

function SmartAI:keepWoodenOx(p,flag)
	p = p or self.player
	if not p:hasTreasure("wooden_ox") or p:getPile("wooden_ox"):length()<1 then return false end
	return p:getCards(flag or "e"):length()==1
end

function SmartAI:hasZhenguEffect(to,from)
	if not to or not to:hasSkill("zhengu") then return false end
	if to:getHp()<2 and to:getHandcardNum()<2 and self:isWeak(to)
	then return false end
	
	from = from or self.player
	for _,p in sgs.qlist(self.room:getAlivePlayers())do
		if p:getMark("&zhengu")>0 and self:isEnemy(p,from) and not self:needKongcheng(p,true)
		then return true end
	end
	return false
end

function SmartAI:needDraw(to,notDraw)
	if not to then return false end
	if to:hasSkills("manjuan|zishu") and to:getPhase()~=sgs.Player_NotActive then return true end
	if not notDraw and to:hasSkill("zhanji") and to:getPhase()==sgs.Player_Play then return true end
	
	--add
	if not notDraw and to:hasSkill("Luajianzai") then return true end
	if to:hasSkill("qhfiremanjuann") and to:getMark("qhfiremanjuann-Clear") < 2 then return true end
	if to:getHandcardNum()<5 and to:hasSkill("zhengu") then
		for _,p in sgs.list(self.room:getAlivePlayers())do
			if p:getMark("&zhengu")>0 and self:isFriend(p,to)
			then return true end
		end
	end
	return false
end

function SmartAI:hasJieyingyEffect(player)
	player = player or self.player
	if player:getMark("&jygying")>0 and not player:hasSkill("jieyingg") then
		for _,shenganning in sgs.list(self.room:findPlayersBySkillName("jieyingg"))do
			if not self:isFriend(shenganning,player) then return true end
		end
	end
	for _,gexuan in sgs.list(self.room:findPlayersBySkillName("zhafu"))do
		if table.contains(player:property("zhafu_from"):toStringList(),gexuan:objectName()) then
			if not self:isFriend(gexuan,player)
			then return true end
		end
	end
	--add
	if player:getMark("&Godying")>0 and not player:hasSkill("Godjieying") then
		for _,shenganning in sgs.list(self.room:findPlayersBySkillName("Godjieying"))do
			if not self:isFriend(shenganning,player) then return true end
		end
	end
	return false
end

function SmartAI:canDraw(to,from)
	to = to or self.player
	if self:needKongcheng(to,true) or hasManjuanEffect(to) 
		or to:hasSkill("sfofl_suiqu") --add
	or self:hasJieyingyEffect(to) and to:getPhase()>4 and to:getPhase()<7
	then return false end
	from = from or self.player
	return not self:hasZhenguEffect(to,from)
end

function SmartAI:noChoice(targets,reason)
	if reason=="damage" then
		for _,p in sgs.list(targets)do
			if self:needToLoseHp(p,self.player,nil,true)
			or sgs.ai_role[p:objectName()]=="neutral" then continue end
			if self:damageIsEffective(p,nil,self.player)
			then sgs.updateIntention(self.player,p,-10) end
		end
	elseif reason=="change" then
		for _,p in sgs.list(targets)do
			if hasManjuanEffect(p) or p:isNude()
			or sgs.ai_role[p:objectName()]=="neutral"
			then continue end
			sgs.updateIntention(self.player,p,10)
		end
	elseif reason=="discard" then
		for _,p in sgs.list(targets)do
			if self:doDisCard(p)
			or sgs.ai_role[p:objectName()]=="neutral"
			then continue end
			sgs.updateIntention(self.player,p,-10)
		end
	elseif reason=="letDis" then
		for _,p in sgs.list(targets)do
			if self:needToThrowCard(p) or p:isNude()
			or sgs.ai_role[p:objectName()]=="neutral"
			then continue end
			sgs.updateIntention(self.player,p,-10)
		end
	else
		for _,p in sgs.list(targets)do
			if sgs.ai_role[p:objectName()]=="neutral"
			or not self:canDraw(p)
			then continue end
			sgs.updateIntention(self.player,p,10)
		end
	end
end

function SmartAI:canDamage(to,from,slash)
	from = from or self.room:getCurrent() or self.player
	to = to or self.player
	if not self:damageIsEffective(to,slash,from) then return false
	elseif self:isEnemy(to) then return not(self:needToLoseHp(to,from,slash,true) or self:isFriend(from) and self:cantbeHurt(to,from))
	else return true end
end

function SmartAI:findPlayerToLoseHp(must)
	local second
	self:sort(self.enemies,"hp")
	for _,enemy in sgs.list(self.enemies)do
		if not hasZhaxiangEffect(enemy) and not self:needToLoseHp(enemy,self.player,false,true) then return enemy end
		if must and not second then second = enemy end
	end
	if must then
		self:sort(self.friends_noself,"hp",true)
		for _,friend in sgs.list(self.friends_noself)do
			if hasZhaxiangEffect(friend) and not self:isWeak(friend)
			or self:needToLoseHp(friend,self.player,false,true)
			then return friend end
		end
	end
	return second
end

function SmartAI:disEquip(hand_only,equip_only)
	if self:needToThrowArmor() then
		return self.player:getArmor():getEffectiveId()
	end
	if hand_only and equip_only then return -1 end
	local cards = self.player:getCards("he")
	if hand_only then cards = self.player:getHandcards() end
	if equip_only then cards = self.player:getEquips() end
	local equips = {}
	for _,c in sgs.list(cards)do
		if c:isKindOf("EquipCard") then
			if c:isKindOf("WoodenOx") and self.player:getPile("wooden_ox"):length()>0 then continue end
			table.insert(equips,c)
		end
	end
	if #equips<1 then return end
	self:sortByKeepValue(equips)
	return equips[1]:getEffectiveId()
end

function hasOrangeEffect(player)
	return global_room:findPlayerBySkillName("huaiju") and player:getMark("&orange")>0
end

function SmartAI:cantDamageMore(from,to)
	from = from or self.room:getCurrent() or self.player
	to = to or self.player
	if not hasJueqingEffect(from,to) then
		if to:hasArmorEffect("SilverLion") and not IgnoreArmor(from,to)
		or to:hasSkill("gongqing") and from:getAttackRange()<3
		or hasOrangeEffect(to)
		then return true end
		local jiaren_zidan = self.room:findPlayerBySkillName("jgchiying")
		if jiaren_zidan and jiaren_zidan:getRole()==to:getRole()
		then return true end
		if getSpecialMark("&tiansuan4",to)+getSpecialMark("&tiansuan5",to)<1 then
			if getSpecialMark("&tiansuan2",to)>0 or getSpecialMark("&tiansuan3",to)>0
			then return true end --受到火焰伤害会加伤待补充
		end
		--add
		if to:hasSkill("keyaoliandu") then return true end
		if to:hasSkill("kejieyaoliandu") then return true end
		if to:getMark("@silver_lion") > 0 and not IgnoreArmor(from,to) then return true end
		if to:hasSkill("s2_gangzhi") then return true end
		if to:hasSkill("s4_s_gedang") then return true end
	end
	return false
end

function canJiaozi(player)
	if player:hasSkill("jiaozi") then
		for _,p in sgs.qlist(player:getAliveSiblings())do
			if p:getHandcardNum()>=player:getHandcardNum() then return end
	end
	return true
end
end

function beFriend(to,from)
	if not(from and to) then return false end
	if from:objectName()==to:objectName() then return true end
	if from:getRole()=="lord" or from:getRole()=="loyalist" then
		if sgs.turncount<=1 and to:getRole()=="renegade" and from:aliveCount()>7
		or to:getRole()=="lord" or to:getRole()=="loyalist"
		then return true end
	end	
	if from:getRole()=="rebel" and to:getRole()=="rebel" then return true end
	if from:getRole()=="renegade" then
		if sgs.turncount<=1 and to:getRole()=="loyalist" and from:aliveCount()>7
		or to:getRole()=="lord" and from:aliveCount()>2
		then return true end
	end
	return false
end

sgs.ai_ajustdamage_to = {}
sgs.ai_ajustdamage_from = {}

function SmartAI:ajustDamage(from,to,dmg,card,nature,depth)
	depth = depth or 0
	from = from or self.room:getCurrent() or self.player
	to = to or self.player
	dmg = dmg or 1
	if hasJueqingEffect(from,to) then return -dmg end
	if self:cantDamageMore(from,to) then return 1 end
	if getSpecialMark("&tiansuan1",to)>0 then return 0 end
	if type(nature)~="string" then
		if type(nature)~="number" then
			nature = card and sgs.card_damage_nature[card:getClassName()] or sgs.DamageStruct_Normal
		end
		local na = {
			[sgs.DamageStruct_Normal]="N",
			[sgs.DamageStruct_Fire]="F",
			[sgs.DamageStruct_Thunder]="T",
			[sgs.DamageStruct_Ice]="I",
			[sgs.DamageStruct_Poison]="P",
			[sgs.DamageStruct_God]="G",
		}
		nature = na[nature] or "N"
	end
	if nature=="F" or hasWulingEffect("@fire") then
		if hasWulingEffect("@wind") then dmg = dmg+1 end
		if hasWulingEffect("@earth") and not to:hasSkill("ranshang") then return 1 end
		nature = "F"
	end

	--add
	if from:hasSkill("Zhena") then
		if from:getWeapon() and not beFriend(to, from) then
			if not self:cantDamageMore(from, to) and
				((self:isWeak(from) or from:getHp() == 1) or
					(from:getHp() <= to:getHp() and self:getCardsNum("Peach") > 0) or to:isLord()) then
				nature = "F"
				dmg = to:getHp()
			end
		end
	end
	if from:hasSkill("keyaoleimu") then
		nature = "T"
	end
	if from:hasSkill("TH_SubterraneanSun") then
		nature = "F"
	end
	if to:getMark("&undershouli-Clear")>0 then
		dmg = dmg+to:getMark("&undershouli-Clear")
		nature = "T"
	end
	if to:getMark("&tyshouli-Clear")>0 then
		dmg = dmg+to:getMark("&tyshouli-Clear")
		nature = "T"
	end

	if to:getMark("&shouli_debuff-Clear")>0 then
		dmg = dmg+to:getMark("&shouli_debuff-Clear")
		nature = "T"
	end
	if to:getMark("&f_jishen+jsweapon-SelfClear")>0 and card and not card:isVirtualCard() then
		dmg = dmg * 2
	end
	if card and table.contains(card:getSkillNames(), "s4_s_yuanshe") then
		nature = "T"
	end
	local sj = self.room:getTag("guandu_sj"):toString()
	if sj == "gd_huoshaowuchao" and nature == "N" then
		nature = "F"
	end

	self.to = to
	self.from = from
	self.card = card
	self.nature = nature
	for _,s in ipairs(aiConnect(from))do
		local ad = sgs.ai_ajustdamage_from[s]
		if type(ad)=="function" then
			ad = ad(self,from,to,card,nature)
			if type(ad)=="number" then dmg = dmg+ad end
		end
	end
	if nature=="T" then
		if hasWulingEffect("@earth") then return 1 end
		if hasWulingEffect("@thunder") then dmg = dmg+1 end
	end
	if canJiaozi(from) then dmg = dmg+1 end
	if canJiaozi(to) then dmg = dmg+1 end
	if card then
		if card:isKindOf("Duel") then
			if from:hasFlag("luoyi") then dmg = dmg+1 end
			if from:hasFlag("neoluoyi") then dmg = dmg+1 end
			if from:hasFlag("heg_luoyi") then dmg = dmg+1 end
		elseif card:isKindOf("Slash") then
			if card:hasFlag("drank") then dmg = dmg+math.max(1,card:getTag("drank"):toInt()) end
			if from:hasFlag("nosluoyi") then dmg = dmg+1 end
			if from:hasFlag("neoluoyi") then dmg = dmg+1 end
			if from:hasFlag("heg_luoyi") then dmg = dmg+1 end
			if self.room:getTag("keqiyanhuonum"):toInt()>0 then dmg = dmg+1 end
			dmg = dmg+from:getMark("&olpaoxiao_missed-Clear")+to:getMark("&yise")
			if card:hasFlag("yj_nvzhuang_debuff") then dmg = dmg+1 end
			local guanyu = self.room:findPlayerBySkillName("zhongyi")
			if guanyu and guanyu:getPile("loyal"):length()>0 and self:isFriend(guanyu,from) then dmg = dmg+1 end
		elseif card:isKindOf("AOE") and card:hasFlag("hanyong") then dmg = dmg+1 end
		if card:hasFlag("yb_canqu1_add_damage") then dmg = dmg+1 end
		if card:hasFlag("cuijinAddDamage_1") then dmg = dmg+1 end
		if card:hasFlag("cuijinAddDamage_2") then dmg = dmg+2 end
	end
	dmg = dmg+getSpecialMark("&tiansuan4",to)+getSpecialMark("&tiansuan5",to)

	--add
	if from:hasSkill("se_yezhan") and dmg >= to:getHp() then
		dmg = dmg + 1
	end
	if from:hasSkill("feitouhuo") and nature ~= "N" then
		nature = "F"
	end
	if from:hasSkill("sy_wushuang") and card and math.fmod(card:getNumber(), 2) ~= 0 then
		dmg = 3
	end
	if card and card:getTag("heg_midao_nature"):toString() ~= "" then
		local newnature = card:getTag("heg_midao_nature"):toString()
		nature = na[newnature] or "N"
	end

	for _,s in ipairs(aiConnect(to))do
		local ad = sgs.ai_ajustdamage_to[s]
		if type(ad)=="function" then
			ad = ad(self,from,to,card,nature)
			if type(ad)=="number" then dmg = dmg+ad end
		end
	end

	--add
	if to:getMark("&kechengyechou")>0
		and dmg >= to:getHp() then
		dmg = dmg*2*to:getMark("&kechengyechou")
	end
	if to:hasSkill("keyaoliandu") and dmg > 1 then
		dmg = 1
	end
	if to:hasSkill("kejieyaoliandu") and dmg > 1 then
		dmg = 1
	end
	if to:hasSkill("Sixu") and dmg == 1 and not to:faceUp() then
		dmg = 0
	end
	if from:hasSkill("nirendao") and card and card:isKindOf("Slash") and dmg >= to:getHp() then
		dmg = 0
	end
	if to:hasSkill("DSTP") and dmg > 1 then
		dmg = 1
	end
	
	if to:getMark("@inu_to") and dmg > 1 then
		dmg = dmg - 1
	end
	if to:hasSkill("luaRkuangyan") and nature == "N" and dmg == 1 then
		dmg = 0
	end
	if to:hasSkill("luaRkuangyan") and dmg > 1 then
		dmg = dmg + 1
	end
	if to:hasSkill("ark_kewang") and dmg > 1 then
		dmg = 0
	end
	if to:hasSkill("sk_kuangyan") and nature == "N" and dmg == 1 then
		dmg = 0
	end
	if to:hasSkill("sk_kuangyan") and dmg >= 2 then
		dmg = dmg + 1
	end
	if to:hasSkill("Djianxiong") and dmg > 1 then
		local names, name = to:property("SkillDescriptionRecord_Djianxiong"):toString():split("+"), card:objectName()
		if card:isKindOf("Slash") then name = "DjianxiongSlash" end
		if table.contains(names, name) then
			dmg = 1
		end
	end
	if to:hasSkill("zhouchu") and dmg > 1 then
		dmg = dmg - 1
	end
	if to:hasSkill("optimistic") and dmg > 1 and to:getMark("@SuperLimitBreak") > 0 then
		dmg = 0
	end
	if sj == "gd_huoshaowuchao" then
		if from and to and to:getHp() > from:getHp() then
			dmg = dmg + 1
		end
	end
	if sj=="gd_liangjunxiangchi" then
		if card and card:isKindOf("Slash") and card:hasFlag("gd_liangjunxiangchi") then
			dmg = dmg + 1
		end
	end
	if to:hasSkill("cheerful") and dmg > 1 then
		dmg = 1
	end
	if to:getMark("&f_jishen+jsarmor-SelfClear") > 0 and dmg > 1 and card and not card:isVirtualCard() then
		dmg = dmg / 2
	end

	-- 核心修改：處理鐵索傳導感知、深度控制與 KillLord 判斷
    -- 僅在 depth == 0 時計算傳導，避免無限遞迴
    if depth == 0 and nature ~= "N" and to:isChained() then
        local friends_hurt = 0
        local enemies_hurt = 0
        local lord = getLord(from)

        for _, p in sgs.qlist(self.room:getOtherPlayers(to)) do
            if p:isChained() then
                -- 這裡不能再調用 damageIsEffective，否則會重新進入 ajustDamage(depth=0) 造成遞迴爆棧
                local p_dmg = self:ajustDamage(from, p, dmg, card, nature, 1)
                if p_dmg > 0 then
                    if self:isFriend(p, from) then
                        friends_hurt = friends_hurt + p_dmg
                        local hp_left = p:getHp() + p:getHujia()
                        if p_dmg >= hp_left then
                            if lord and p:objectName() == lord:objectName() then
                                return -100
                            end
                            friends_hurt = friends_hurt + 10
                        end
                    elseif self:isEnemy(p, from) then
                        enemies_hurt = enemies_hurt + p_dmg
                        if p_dmg >= (p:getHp() + p:getHujia()) then
                            enemies_hurt = enemies_hurt + 2
                        end
                    end
                end
            end
        end

        dmg = dmg + (enemies_hurt * 1.2) - (friends_hurt * 2.5)
    end

	return dmg<-10 and 0 or dmg
end

function SmartAI:hasHeavyDamage(from,card,to,nature)
	return self:ajustDamage(from,to,1,card,nature)>1
end

function hasYinshiEffect(to,hasArmor)
	if hasArmor then return to:getMark("&dragon_signet")+to:getMark("&phoenix_signet")<1 and to:hasSkill("yinshi") end
	return to:getMark("&dragon_signet")+to:getMark("&phoenix_signet")<1 and not to:getArmor() and to:hasSkill("yinshi")
end

function hasJueqingEffect(from,to, nature)
	if from and from:hasSkills("jueqing|gangzhi") then return true end
	if from and from:hasSkill("tenyearjueqing") and from:getMark("tenyearjueqing") > 0 then return true end
	if to and to:hasSkill("gangzhi") then return true end

	nature = nature or sgs.DamageStruct_Normal
	if from and from:hasSkill("meizlwuqing") and from:isWounded() and nature == sgs.DamageStruct_Normal then
		return true
	end
	if from and from:hasSkill("MeowJueqing") then return true end
	if from and from:hasSkill("exjueqing") then return true end
	if to and to:hasSkill("nyarz_shibei") and to:getMark("nyarz_shibei-Clear") > 1 then return true end
	if to and to:hasSkill("xinnian") then return true end
	if from and from:getPile("sp_ss"):length() > 0 then return true end
	if from and from:hasSkill("sy_xushu") then return true end
	if to and to:hasSkill("sy_xushu") then return true end
	if to and to:hasSkill("s3_yijue") then return true end
	if from and to and from:hasSkill("bffeedingpoisoning") and ((from:distanceTo(to) == 1) or (to:distanceTo(from) == 1)) and not beFriend(to, from) then return true end

	return false
end

function hasZhaxiangEffect(to)
	if to:hasSkill("zhaxiang") then return true end
	if to:hasSkill("moukurou") then return true end
end

function SmartAI:hasGuanxingEffect(owner)
	owner = owner or self.player
	if owner:aliveCount()>3 and owner:hasSkills("guanxing|tenyearguanxing")
	or owner:getCardCount()>2 and owner:hasSkill("zhiming")
	then return true end
end

function SmartAI:throwEquipArea(choices,player)
	player = player or self.player
	local items = choices:split("+")
	if self:isFriend(player) then--友方有sgs.lose_equip_skill待补充
		if self:needToThrowArmor(player) and player:hasEquipArea(1) and table.contains(items,"1")
		then return "1"
		elseif player:hasEquipArea(4) and not player:getTreasure() and table.contains(items,"4")
		then return "4"
		elseif player:hasEquipArea(1) and not player:getArmor() and table.contains(items,"1")
		then return "1"	
		elseif player:hasEquipArea(0) and not player:getWeapon() and table.contains(items,"0")
		then return "0"
		elseif player:hasEquipArea(3) and not player:getOffensiveHorse() and table.contains(items,"3")
		then return "3"	
		elseif player:hasEquipArea(2) and not player:getDefensiveHorse() and table.contains(items,"2")
		then return "2"
		elseif player:hasEquipArea(4) and not self:keepWoodenOx(player) and table.contains(items,"4")
		then return "4"
		elseif player:hasEquipArea(1) and table.contains(items,"1")
		then return "1"
		elseif player:hasEquipArea(0) and table.contains(items,"0")
		then return "0"
		elseif player:hasEquipArea(3) and table.contains(items,"3")
		then return "3"
		elseif player:hasEquipArea(2) and table.contains(items,"2")
		then return "2"
		else
			return items[1]
		end
	else
		--待补充
	end
	return items[#items]
end

function SmartAI:moveField(player,flag,froms,tos)
	froms = froms or self.room:getAlivePlayers()
	tos = tos or self.room:getAlivePlayers()
	player = player or self.player
	flag = flag or "ej"
	local from_friends,from_enemies,to_friends,to_enemies = {},{},{},{}
	for _,p in sgs.list(froms)do
		if self:isFriend(p) then table.insert(from_friends,p)
		else table.insert(from_enemies,p) end
	end
	for _,p in sgs.list(tos)do
		if self:isFriend(p) then table.insert(to_friends,p)
		else table.insert(to_enemies,p) end
	end
	local from_friends_noself = {}
	for _,p in sgs.list(from_friends)do
		if p:objectName()==player:objectName() then continue end
		table.insert(from_friends_noself,p)
	end
	self:sort(from_enemies)
	self:sort(from_friends)
	self:sort(from_friends_noself)
	if flag:contains("j") then
		for _,friend in sgs.list(from_friends)do
			if friend:getJudgingArea():length()>0
			and not friend:containsTrick("YanxiaoCard") then
				local to,c = self:card_for_qiaobian(friend,flag,to_friends,to_enemies)
				if to and c then return friend,c,to end
			end
		end
		for _,enemy in sgs.list(from_enemies)do
			if enemy:getJudgingArea():length()>0
			and enemy:containsTrick("YanxiaoCard") then
				local to,c = self:card_for_qiaobian(enemy,flag,to_friends,to_enemies)
				if to and c then return enemy,c,to end
			end
		end
	end
	if flag:contains("e") then
		for _,friend in sgs.list(from_friends_noself)do
			if friend:hasEquip() and self:loseEquipEffect(friend) then
				local to,c = self:card_for_qiaobian(friend,flag,to_friends,to_enemies)
				if to and c then return friend,c,to end
			end
		end
		local targets = {}
		for _,enemy in sgs.list(self.enemies)do
			if not self:loseEquipEffect(enemy)
			and self:card_for_qiaobian(enemy,flag,to_friends,to_enemies)
			then table.insert(targets,enemy) end
		end
		if #targets>0 then
			self:sort(targets)
			local to,c = self:card_for_qiaobian(targets[1],flag,to_friends,to_enemies)
			if to and c then return targets[1],c,to end
		end
	end
end

sgs.ai_dont_hurt_to["@Kekkai"] = true
sgs.ai_dont_hurt_to["@jujiman"] = true
sgs.ai_dont_hurt_to["@TH_exileddoll"] = true
sgs.ai_dont_hurt_to["@TH_terriblesouvenir"] = true
sgs.ai_dont_hurt_to["@mark_zhanshan"] = true
sgs.ai_dont_hurt_to["&KunPeng"] = true
sgs.ai_dont_hurt_to["sizhan"] = true
sgs.ai_dont_hurt_to["lixun"] = true
sgs.ai_dont_hurt_to["kehezhendan"] = true
sgs.ai_dont_hurt_to["Jianqiao"] = true
sgs.ai_dont_hurt_to["se_Fanshe"] = true
sgs.ai_dont_hurt_to["se_shenglong"] = true
sgs.ai_dont_hurt_to["keqinji"] = true
sgs.ai_dont_hurt_to["yuri_sizhan"] = true
sgs.ai_dont_hurt_to["heg_jilix"] = true
sgs.ai_dont_hurt_to["lol_hudun"] = true

sgs.ai_dont_hurt_from["TH_IllusionaryDominance"] = true
sgs.ai_dont_hurt_from["LuaRevenge"] = true

sgs.ai_dont_hurt_to["meispliwu"] = function(self, to, from)
	return to:getMark("@meispliwuprevent") > 0
end

sgs.ai_dont_hurt_to["&beketinghu"] = true

sgs.ai_dont_hurt_to["meispshliwu"] = function(self, to, from)
    return to:getMark("@meispshliwuprevent") > 0
end

sgs.ai_dont_hurt_to["meispshfengdan"] = function(self, to, from)
    return to:getMark("@meispshfeng") > 0
end

sgs.ai_dont_hurt_to["meispshengguangjiahu"] = function(self, to, from)
    return to:getMark("@meispniangzhaoyunmark") >= 2
end

sgs.ai_dont_hurt_to["kejieguiqideng"] = function(self, to, from)
    return to:getMark("@kedeng") > 0
end

sgs.ai_dont_hurt_to["kexianfenshen"] = function(self, to, from)
    return to:getMark("&kexianfenshen") > 0
end

sgs.ai_dont_hurt_to["kejiexianfenshen"] = function(self, to, from)
    return to:getMark("&kexianfenshen") > 0
end

sgs.ai_dont_hurt_to["SE_Wuwei"] = function(self, to, from)
    return to:getMark("@Wuwei") >= 2
end

sgs.ai_dont_hurt_to["fateheijian"] = function(self, to, from)
    return not to:getPile("fateheijiancards"):isEmpty()
end

sgs.ai_dont_hurt_to["betacheater"] = function(self, to, from)
    return not to:getPile("hide"):isEmpty()
end

sgs.ai_dont_hurt_to["sandun"] = function(self, to, from)
    return to:getEquips():isEmpty() and to:getHandcardNum() > 2
end

sgs.ai_dont_hurt_to["ckshengyu"] = function(self, to, from)
    return to:getMark("ckshengyu-Clear") == 0
end

sgs.ai_dont_hurt_to["danyind"] = function(self, to, from)
    return to:hasSkill("miyund") and to:getMark("danyind-Clear") == 1
end

sgs.ai_dont_hurt_to["langke"] = function(self, to, from)
    return to:getMark("@langke") >= 4
end

sgs.ai_dont_hurt_to["tieren"] = function(self, to, from)
    return to:getMark("@tie") > 0
end

sgs.ai_dont_hurt_to["machiko"] = function(self, to, from)
    return to:getMark("@waked") == 0
end

sgs.ai_dont_hurt_to["s4_s_zhanchuan"] = function(self, to, from)
    return not to:getPile("s4_s_zhanchuan"):isEmpty()
end

sgs.ai_dont_hurt_to["heg_qiuan"] = function(self, to, from)
    return to:getPile("heg_qiuan_han"):isEmpty()
end

sgs.ai_dont_hurt_to["heg_caiyuan"] = function(self, to, from)
    return to:getMark("&heg_caiyuan+fail-Self" .. sgs.Player_Finish .. "Clear") == 0
end

sgs.ai_dont_hurt_to["TH_guilty"] = function(self, to, from)
    return from:getMark("@TH_Guilty") > 0
end

function SmartAI:dontHurt(to,from)	--针对队友
	if hasJueqingEffect(from,to)
	or hasOrangeEffect(to)
	then return true end

    if from then
		local from_states = aiConnect(from)
		for _, state in ipairs(from_states) do
			local rule = sgs.ai_dont_hurt_from[state]
			if rule then
				if type(rule) == "function" then
					if rule(self, to, from) then return true end
				else
					return true
				end
			end
		end
	end
	if to then
		local to_states = aiConnect(to)
		for _, state in ipairs(to_states) do
			local rule = sgs.ai_dont_hurt_to[state]
			if rule then
				if type(rule) == "function" then
					if rule(self, to, from) then return true end
				else
					return true
				end
			end
		end
	end

	return false
end

function SmartAI:justDamage(to,from,isSlash,lock)	--针对敌人
	if from:hasFlag("NosJiefanUsed") then return true end
	if self:isFriend(to,from) then return false end
	if self:dontHurt(to,from) then return true end
	if from:hasSkill("nosdanshou") then return true end
	if #from:property("duorui_skills"):toStringList()<1 and from:hasSkill("duorui") then return true end
	if from:hasSkill("olduorui") then return true end
	if to:getHp()<=2 and to:hasSkill("chanyuan") then return true end
	if isSlash and from:hasSkill("chuanxin") then
		if to:getEquips():length()>0 and not hasZhaxiangEffect(to)
		and self:doDisCard(to,"e") then return true end
		if to:getMark("@chuanxin")<1 and not to:hasSkills(sgs.bad_skills) then
			if to:getVisibleSkillList():length()>1 then return true end
		end		
	end
	if from:hasSkills("zhiman|tenyearzhiman")
	and self:doDisCard(to,"e") then return true end
	if isSlash then
		if not lock and from:hasSkill("tieji") then return true end
		if from:hasSkill("nosqianxi") and from:distanceTo(to)==1
		then return true end
		if from:hasWeapon("IceSword") and self:doDisCard(to,"he")
		then return true end
	end
	return false
end

function SmartAI:goodJudge(p,reason,c)
	if not reason then return false end
	if p:hasSkills("qianxi|olqianxi") and not self:isFriend(p) then return false end
	c = CardFilter(c,p)
	if reason=="lightning" and not p:hasSkills("wuyan") then
		if self:isFriend(p) then return not (c:getSuit()==sgs.Card_Spade and c:getNumber()>=2 and c:getNumber()<=9)
		elseif self:isEnemy(p) then return c:getSuit()==sgs.Card_Spade and c:getNumber()>=2 and c:getNumber()<=9 end
	elseif reason=="indulgence" then
		if self:isFriend(p) then return c:getSuit()==sgs.Card_Heart
		elseif self:isEnemy(p) then return c:getSuit()~=sgs.Card_Heart end
	elseif reason=="supply_shortage" then
		if self:isFriend(p) then return c:getSuit()==sgs.Card_Club			
		elseif self:isEnemy(p) then return c:getSuit()~=sgs.Card_Club end
	elseif reason=="black" then
		if self:isFriend(p) then return c:isBlack()
		elseif self:isEnemy(p) then return c:isRed() end
	end
	return false
end

function SmartAI:canUse(card,players,from)
	players = players or self.room:getAlivePlayers()
	from = from or self.player
	if type(players)=="table" then
		local new_players = sgs.SPlayerList()
		for _,p in sgs.list(players)do
			new_players:append(p)
		end
		players = new_players
	end
	if players:isEmpty() then return false end
	return from:canUse(card,players)
end

function SmartAI:willUse(player,card,ignoreDistance,disWeapon,play)
	from = player or self.player
	if play then
		if self:aiUseCard(card).card
		then return true end
	else
		if card:isKindOf("Slash") then
			for _,to in sgs.list(self.enemies)do
				local far = false
				if from:hasSkill("tenyearliegong") or from:hasFlag("TianyiSuccess")
				or from:hasFlag("JiangchiInvoke") or from:hasFlag("InfinityAttackRange")
				or from:getMark("InfinityAttackRange")>0 then far = true end
				if disWeapon then
					if from:distanceTo(to)>1 and not far
					or to:hasArmorEffect("renwang_shield") and card:isBlack()
					or to:hasArmorEffect("Vine") and not card:isKindOf("NatureSlash")
					then continue end
				end
				if (from:canSlash(to,card,not ignoreDistance) or far)
				and self:slashIsEffective(card,to,from) and self:isGoodTarget(to,self.enemies,card) 
				and not self:slashProhibit(card,to,from)
				then return true end
			end
		elseif card:isKindOf("SupplyShortage") then
			if from:hasSkill("jizhi") then ignoreDistance = true end
			for _,to in sgs.list(self.enemies)do
				if not ignoreDistance and from:distanceTo(to)>1
				or to:containsTrick("supply_shortage")
				or to:containsTrick("YanxiaoCard")
				then continue end
				if self.room:isProhibited(from,to,card)
				then else return true end
			end
		elseif card:isKindOf("Snatch") then
			if from:hasSkill("jizhi") then ignoreDistance = true end
			for _,to in sgs.list(self.enemies)do
				if not ignoreDistance and from:distanceTo(to)>1 then continue end
				if self:hasTrickEffective(card,to,from) and self:doDisCard(to) then return true end
			end
		end
		if card:getTypeId()>1 and from:objectName()==self.player:objectName()
		and self:aiUseCard(card).card then return true end
	end
	return false
end

function SmartAI:GetAskForPeachActionOrderSeat(player)
	local another_seat,nextAlive = {},self.room:getCurrent()
	player = player or self.player
	for i=1,self.room:alivePlayerCount()do
		table.insert(another_seat,nextAlive)
		nextAlive = nextAlive:getNextAlive()
	end
	for i=1,#another_seat do
		if another_seat[i]:objectName()==player:objectName()
		then return i end
	end
	return -1
end

function ZishuEffect(player)
	local n = 0
	if player:getPhase()==sgs.Player_Play and player:hasSkill("zhanji") then n = n+1 end
	if player:getPhase()~=sgs.Player_NotActive and player:hasSkill("zishu") then n = n+1 end
	--add
	if player:hasSkill("Luajianzai") then n = n+1 end
	if player:hasSkill("nyarz_xunxun") then n = n+1 end
	if player:getPhase()~=sgs.Player_NotActive and player:hasSkill("fcj_zishu") then n = n+1 end
	return n
end

function canAiSkills(name)
	if type(name)=="string" then
		for fname,fs in pairs(sgs.ai_fill_skill)do
			if fname==name then return {name=fname,ai_fill_skill=fs} end
		end
	else
		local cas,bp = {},sgs.Sanguosha:getBanPackages()
		for _,g in sgs.list(sgs.Sanguosha:getAllGenerals())do
			if table.contains(bp,g:getPackage()) or g:isHidden()
			or g:isTotallyHidden() then continue end
			for _,s in sgs.list(g:getSkillList())do
				local fs = {name=s:objectName()}
				fs.ai_fill_skill = sgs.ai_fill_skill[s:objectName()]
				if fs.ai_fill_skill then table.insert(cas,fs) end
			end
		end
		return cas
	end
end

sgs.ai_can_damagehp = {}

function SmartAI:canDamageHp(from,card,to)
	to = to or self.player
	for _,s in ipairs(aiConnect(to))do
		local d = sgs.ai_can_damagehp[s]
		if type(d)=="function" then
			d = d(self,from,card,to)
			if d then return true
			elseif d~=nil then return end
		end
	end
	if to:inYinniState() and to:objectName()==self.player:objectName() then
		local general = sgs.Sanguosha:getGeneral(to:property("yinni_general"):toString())
		if general then
			for _,s in sgs.list(general:getSkillList())do
				local d = sgs.ai_can_damagehp[s:objectName()]
				if type(d)=="function" then
					d = d(self,from,card,self.player)
					if d then return true
					elseif d~=nil then return end
				end
			end
		end
		general = sgs.Sanguosha:getGeneral(to:property("yinni_general2"):toString())
		if general then
			for _,s in sgs.list(general:getSkillList())do
				local d = sgs.ai_can_damagehp[s:objectName()]
				if type(d)=="function" then
					d = d(self,from,card,self.player)
					if d then return true
					elseif d~=nil then return end
				end
			end
		end
	end
	if noMarkPrefix(to,"canDamage") then return end
	for _,m in sgs.list(to:getMarkNames())do
		if m:startsWith("canDamage") and to:getMark(m)>0 then
			if m:startsWith("canDamage_") then
				if from and m:endsWith(from:objectName())
				then else continue end
			end
			return self:canLoseHp(from,card,to)
		end
	end
end

function SmartAI:canLoseHp(from,card,to)
	from = from or self.room:getCurrent() or self.player
	to = to or self.player
	local n = self:ajustDamage(from,to,1,card)
	if n<0 then return end
	if not self:isFriend(to,from) then
		if from:getMark("jinyimie-Clear")<1
		and from:hasSkill("jinyimie")
		then return end
		if from:getHp()<=to:getHp()
		and from:getHandcardNum()>0
		and from:hasSkill("jieyuan")
		then return end
		if self:isWeak(to) then
			if from:getMark("@flyuqing")>0
			and from:hasSkill("zhenyi")
			then return end
			if from:hasSkill("pojun")
			then return end
		end
		if from:getMark("jiedao-Clear")>0
		and from:getLostHp()>=to:getHp()
		and from:hasSkill("jiedao")
		then return end
		if to:getJudgingArea():isEmpty()
		and from:hasSkill("shanzhuan")
		then return end
		if #from:property("duorui_skills"):toStringList()<1
		and from:hasSkill("duorui")
		then return end
		if from:hasSkill("nosdanshou")
--		and self:isWeak(to)
		then return end
		if from:hasSkill("chuanxin")
		then return end
		if from:distanceTo(to)==1 then
			if card and card:isKindOf("Slash")
			and from:hasSkill("nosqianxi")
			then return end
			if from:hasSkill("kuanggu")
			then return end
		end
		--add
		if from:getMark("fcj_yimie-Clear")<1
		and from:hasSkill("fcj_yimie")
		then return end
	end
	if self:isWeak(to) then
		if to:getMark("@brutal")>0
		and from:hasSkill("xionghuo")
		then return end
		if from:hasSkill("zhuixi")
		and (from:faceUp() and not to:faceUp() or to:faceUp() and not from:faceUp())
		then return end
	end
	if n>=to:getHp() then return end
	if card and card:isKindOf("Slash")
	and from:getMark("&kannan")>=to:getHp()
	then return end
	if from:hasSkill("jiaozi")
	and from:getHandcardNum()>to:getHandcardNum()
	then return end
	if from:getPhase()~=sgs.Player_NotActive
	and from:hasSkill("ov_equan")
	then return end
	return true
end

sgs.ai_poison_card.shit = true

function SmartAI:poisonCards(flags,owner)
	owner = owner or self.player
	local cards = {}
	flags = flags or "h"
	if type(flags)=="string" then flags = owner:getCards(flags) end
	for _,cid in sgs.list(flags)do
		local c,id = cid,cid
		if type(cid)=="number" then c = sgs.Sanguosha:getCard(cid)
		else id = cid:getEffectiveId() end
		if owner:handCards():contains(id) then
			local has = false
			for _,kc in ipairs(getKnownCards(owner,self.player))do
				has = kc:getId()==id
				if has then break end
			end
			if has==false then continue end
		end
		local ap = sgs.ai_poison_card[c:objectName()]
		if ap==true or type(ap)=="function" and ap(self,c,owner)
		or owner:getEquipsId():contains(id) and self:evaluateArmor(c,owner)<-5
		or owner:getJudgingAreaID():contains(id) and not(owner:containsTrick("YanxiaoCard") or c:isKindOf("Xumou"))
		then table.insert(cards,c) end
	end
	return cards
end

function addAiSkills(sk)
	local ai_sk = {}
	ai_sk.name=sk
	table.insert(sgs.ai_skills,ai_sk)
	return ai_sk
end

function SmartAI:useCardByClassName(card,use)
	local connects = aiConnect(self.player)
	for _,ac in ipairs(connects)do
		local strategy = sgs.ai_skill_carduse[ac]
        if type(strategy) == "function" then
            local result = strategy(self, card, use)
            if result == true then
                -- 技能接管决策，不执行通用逻辑
                return true
            end
        end
    end
	
	-- 没有技能接管，执行通用决策
	local usefunc = self["useCard"..card:getClassName()]
	if usefunc then
		self.aiUsing = card:getSubcards()
		return usefunc(self,card,use)
	end
end

function SmartAI:targetRevises(use)
	if use.card:getTypeId()==3 then return end
	local tos = {}
	if use.card:isKindOf("AOE") then
		for _,p in sgs.qlist(self.room:getAlivePlayers())do
			if self.player~=p and not self.player:isProhibited(p,use.card) then table.insert(tos,p) end
		end
	elseif use.card:isKindOf("GlobalEffect") then
		for _,p in sgs.qlist(self.room:getAlivePlayers())do
			if not self.player:isProhibited(p,use.card) then table.insert(tos,p) end
		end
	elseif use.to:length()>0 then
		for _,p in sgs.qlist(use.to)do
			if p and p:isAlive() then table.insert(tos,p) end
		end
	elseif use.card:targetFixed()
	then tos = {self.player} end
	local utr,uc = {},use.card
	for i,to in ipairs(tos)do
		local tx = use.to:length()>1
		if tx and use.card:isKindOf("SingleTargetTrick")
		and use.to:length()>1+sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget,self.player,use.card,to) then
			if i%2~=1 then continue end
			tx = use.to:length()>2
		end
		if tx and use.card:isKindOf("TrickCard") and (not sgs.ai_humanized or math.random()<0.95)
		and self:isEnemy(to) and self:hasHuangenEffect(to) then table.insert(utr,to)
		else
			tx = use.card:hasFlag("Qinggang") or not to:hasArmorEffect(nil)
			for _,ac in ipairs(aiConnect(to))do
				if tx and sgs.armorName[ac] then continue end
				local tr = sgs.ai_target_revises[ac]
				if type(tr)=="function" and tr(to,use.card,self,use)
				--and (not sgs.ai_humanized or math.random()<0.95)
				then table.insert(utr,to) break end
				if use.card~=uc then return end
			end
		end
	end
	if #utr<1 then return end
	for _,p in ipairs(utr)do
		if p and p:isAlive() then
			p:setProperty("aiNoTo",sgs.QVariant(true))
		end
	end
	use.card = nil
	use.to = sgs.SPlayerList()
	self.aiUsing = uc:getSubcards()
	self["use"..sgs.ai_type_name[uc:getTypeId()+1]](self,uc,use)
	for _,p in ipairs(utr)do
		p:setProperty("aiNoTo",sgs.QVariant(false))
	end
end

function SmartAI:aiUseCard(card,use)
	-- 值型出牌與推演仍待候選契約；代理要明講未支援，不當成「沒有出牌」。
	aiRejectValueView("aiUseCard",card)
	if type(card)~="userdata" then global_room:writeToConsole(debug.traceback()) return end
	use = use or dummy()
	if card:getTypeId()<1 then
		self:useSkillCard(card,use)
		return use
	end
	local ai_connect = aiConnect(self.player)
	for _,ac in ipairs(ai_connect)do
		local invoke = sgs.ai_use_revises[ac]
		if type(invoke)=="function"	then
			invoke = invoke(self,card,use)
			if type(invoke)=="boolean" then
				if invoke then
					if use.card then break end
					self:useCardByClassName(card,use)
				else return use end
			end
		end
	end
	for _,p in sgs.qlist(sgs.getCachedAlivePlayers())do
		for _,ac in sgs.list(aiConnect(p))do
			local invoke = sgs.ai_useto_revises[ac]
			if type(invoke)=="function" then
				invoke = invoke(self,card,use,p)
				if type(invoke)=="boolean" then
					if invoke then
						if use.card then break end
						self:useCardByClassName(card,use)
					else return use end
				end
			end
		end
		for _,j in sgs.qlist(p:getJudgingArea())do
			local invoke = sgs.ai_useto_revises[j:objectName()]
			if type(invoke)=="function" then
				invoke = invoke(self,card,use,p)
				if type(invoke)=="boolean" then
					if invoke then
						if use.card then break end
						self:useCardByClassName(card,use)
					else return use end
				end
			end
		end
	end
	if not use.card then
		self.aiUsing = card:getSubcards()
		self["use"..sgs.ai_type_name[card:getTypeId()+1]](self,card,use)
	end
	if use.card then
		self:targetRevises(use)
		if use.card and not use.isDummy then
			for _,ac in ipairs(ai_connect)do
				local tr = sgs.ai_used_revises[ac]
				if type(tr)=="function" and (not sgs.ai_humanized or math.random()<0.95)
				then tr(self,use) end
			end
		end
	end
	return use
end

function SmartAI:getGuhuoCard(class_name)
	local ghs = {}
	local card_name = patterns(class_name)
	for _,s in ipairs(sgs.getPlayerSkillList(self.player))do
		local gc = sgs.ai_guhuo_card[s:objectName()]
		if type(gc)=="function" then
			local vs = sgs.Sanguosha:getViewAsSkill(s:objectName())
			if vs==nil then continue end
			if (card_name=="peach" or card_name=="analeptic")
			and self.room:getCurrentDyingPlayer()==self.player
			then card_name = "peach+analeptic" end
			if vs:isEnabledAtResponse(self.player,card_name) then
				vs = gc(self,patterns(class_name),class_name)
				if vs then
					if type(vs)=="table" then
						for _,st in ipairs(vs)do
							table.insert(ghs,st)
						end
					else
						table.insert(ghs,vs)
					end
				end
			end
		end
	end
	return ghs
end

function SmartAI:useBasicCard(card,use)
	self:useCardByClassName(card,use)
end

function SmartAI:useEquipCard(card,use)
	local ea = self:evaluateArmor(card)
	if self.player:getHandcardNum()<=1 and ea>-5 and self:needKongcheng()
	or ea>-5 and #self.enemies>1 and self:loseEquipEffect()
	then use.card = card return end
	local same = self:getSameEquip(card)
	if same and self:hasSkills("guzheng",self.friends) and self:evaluateArmor(same)>-5
	or self:useCardByClassName(card,use) then return end
	local gof = self:getOverflow()
	if card:isKindOf("Weapon") then
		local canUseSlash = self:slashIsAvailable(nil,false)
		if gof<=(canUseSlash and 1 or 0) then
			if canUseSlash or self.player:hasWeapon("Crossbow")
			or self:needKongcheng() then else return end
		end
		if same and gof>0 and #self.toUse<2 and self:evaluateWeapon(card)>=self:evaluateWeapon(same)
		then use.card = card return end
	elseif card:isKindOf("Armor") then
		if card:isKindOf("SilverLion") and self.player:isWounded() and not self.player:hasArmorEffect(nil)
		or ea>0 and self.player:hasArmorEffect("SilverLion") and self:aiUseCard(dummyCard("peach")).card
		or not same and ea>0 and self:isWeak() then use.card = card return end
	elseif card:isKindOf("OffensiveHorse") then
		if same and not(self:slashIsAvailable(nil,false) or self:getCard("Snatch")) then return end
	elseif card:isKindOf("DefensiveHorse") then
		if not same and ea>0 and self:isWeak()
		then use.card = card return end
	elseif card:isKindOf("Treasure") then
		for _,p in sgs.list(self.friends_noself)do
			if p:getPile("wooden_ox"):length()>1
			then return end
		end
	end
	if ea>-5 and gof>1
	and self:hasSkills("guzheng",self.enemies)
	then use.card = card
	else
		same = same and self:evaluateArmor(same)
		if type(same)=="number" then if gof<1 and same>1 then return end
		else same = card:isKindOf("Armor") and self:evaluateArmor() or -1 end
		if ea>same or ea>1 then use.card = card end
	end
end

function SmartAI:useTrickCard(card,use)
	if self:useCardByClassName(card,use)
	or use.card then return end
	if card:isKindOf("AOE") then
		-- Large rooms: AOE damages dozens of targets; DamageInflicted/BreakYinni
		-- nesting overflowed RoomThread stack in 50p soak (SIGSEGV). Skip AOE.
		if self.room:alivePlayerCount() >= 20 then return end
		if sgs.getMode:find("p")
		and sgs.getMode>="04p" then
			if card:isKindOf("ArcheryAttack") and self.player:getMark("AI_fangjian-Clear")>0 and self:getOverflow()<1
			or sgs.turncount<2 and (self.role=="loyalist" and card:isKindOf("ArcheryAttack") or self.role=="rebel" and card:isKindOf("SavageAssault"))
			then return end
		end
		if self:getAoeValue(card)>0
		then use.card = card end
	end
end


function SmartAI:canLiegong(to, from)
	from = from or self.room:getCurrent()
	to = to or self.player
	if not from then return false end
	if from:hasSkill("liegong") and from:getPhase() == sgs.Player_Play and (to:getHandcardNum() >= from:getHp() or to:getHandcardNum() <= from:getAttackRange()) then return true end
	if from:hasSkill("kofliegong") and from:getPhase() == sgs.Player_Play and to:getHandcardNum() >= from:getHp() then return true end
	if from:hasSkill("tenyearliegong") and to:getHandcardNum() <= from:getHandcardNum() then return true end

	-- Check extended liegong-like skills through table
	for _, s in ipairs(aiConnect(from)) do
		local skill_func = sgs.ai_canliegong_skill[s]
		if type(skill_func) == "function" then
			local result = skill_func(self, from, to)
			if result then return true end
		end
	end
	
	return false
end

do
sgs.ai_use_revises.god_sword = function(self,card,use)
	if card:isKindOf("Slash") then
		card:setFlags("Qinggang")
	end
end

sgs.ai_use_revises.qinggang_sword = function(self,card,use)
	if card:isKindOf("Slash") then
		card:setFlags("Qinggang")
	end
end

sgs.ai_nullification.FireAttack = function(self,trick,from,to,positive,null_num)
	if to:isKongcheng() or from:isKongcheng() or self.player==from and self.player:getHandcardNum()==1
	then return false
	elseif positive then
		if self:isEnemy(from)
		and self:isFriend(to) then
			if from:getHandcardNum()>2
			or to:isChained() and not self:isGoodChainTarget(to,trick,from)
			then return true end
		end
	else
		
	end
end

sgs.ai_nullification.ExNihilo = function(self,trick,from,to,positive,null_num)
	if positive then
		if self:isEnemy(to) and (self:isWeak(to) or to:hasSkills(sgs.cardneed_skill) or ZishuEffect(to)>0 or to:hasSkill("manjuan"))
		and not(self.role=="rebel" and not self:hasExplicitRebel() and sgs.turncount<1 and self.room:getCurrent():getNextAlive()~=self.player)
		then return true end--敌方在虚弱、需牌技、漫卷中使用无中生有->命中
	else
		
	end
end

sgs.ai_nullification.IronChain = function(self,trick,from,to,positive,null_num)
	if positive then
		if self:isEnemy(from) and self:isFriend(to)
		and not to:isChained() and self:hasHeavyDamage(from,nil,to,"F")
		then return true end--铁索连环的目标有加伤->命中
	else
		
	end
end

sgs.ai_nullification.Duel = function(self,trick,from,to,positive,null_num)
	if positive then
		if to==self.player then
			if self:hasSkills(sgs.masochism_skill)
			and (self.player:getHp()>1 or self:getCardsNum("Analeptic,Peach")>0)
			then elseif self:getCardsNum("Slash")<1 then return true end
		end
		if to:getHp()<2 and sgs.ai_role[to:objectName()]=="rebel"
		and sgs.ai_role[from:objectName()]=="rebel"
		then return end
		if self:isFriend(to) then
			if self:isEnemy(from) and self:isWeak(to)
			or (self:isWeak(to) or null_num>1 or self:getOverflow()>0 or not self:isWeak())
			then return true end
		end
	else
		if self:isEnemy(to)
		and (self:isWeak(to) or null_num>1 or self:getOverflow()>0 or not self:isWeak())
		then return true end
	end
end

sgs.ai_nullification.Indulgence = function(self,trick,from,to,positive,null_num)
	if positive then
		if self:isFriend(to)
		and not(self:hasGuanxingEffect(to) or to:isSkipped(sgs.Player_Play))
		then--无观星友方判定区有乐不思蜀->视“突袭”、“巧变”情形而定
			if to:getHp()-to:getHandcardNum()>=2
			or to:getHp()>2 and to:hasSkill("tuxi")
			or null_num<2 and self:getOverflow(to)<-1
			or not to:isKongcheng() and to:hasSkill("qiaobian")
			and (to:containsTrick("supply_shortage") or self:willSkipDrawPhase(to))
			then else return true end
		end
	else
		
	end
end

sgs.ai_nullification.SupplyShortage = function(self,trick,from,to,positive,null_num)
	if positive then
		if self:isFriend(to)
		and not(self:hasGuanxingEffect(to) or to:isSkipped(sgs.Player_Draw))
		then--无观星友方判定区有兵粮寸断->视“鬼道”、“天妒”、“溃围”、“巧变”情形而定
			if self:hasSkills("guidao|tiandu",to)
			or to:getMark("@kuiwei")<1
			or null_num<=1 and self:getOverflow(to)>1
			or not to:isKongcheng() and to:hasSkill("qiaobian")
			and (to:containsTrick("indulgence") or self:willSkipPlayPhase(to))
			then else return true end
		end
	else
		
	end
end

sgs.ai_nullification.GodSalvation = function(self,trick,from,to,positive,null_num)
	if positive then
		if self:isEnemy(to) and self:isWeak(to)
		and to:getLostHp()>0
		then return true end
	else
		
	end
end

sgs.ai_nullification.AmazingGrace = function(self,trick,from,to,positive,null_num)
	if positive then
		local use = self.room:getUseStruct(trick)
		if use.to:last()~=to and self:isEnemy(to) then
			for i=1,null_num do
				local NP = to:getNextAlive(i)
				while not use.to:contains(NP) do
					NP = NP:getNextAlive()
				end
				if self:isFriend(NP) then
					local t = {p=0,e=0,s=0,a=0,c=0,i=0}
					for _,id in sgs.list(self.room:getTag("AmazingGrace"):toIntList())do
						local c = sgs.Sanguosha:getCard(id)
						if isCard("Peach",c,NP) then t.p = t.p+1 end
						if isCard("ExNihilo",c,NP) then t.e = t.e+1 end
						if isCard("Snatch",c,NP) then t.s = t.s+1 end
						if isCard("Analeptic",c,NP) then t.a = t.a+1 end
						if isCard("Crossbow",c,NP) then t.c = t.c+1 end
						if isCard("Indulgence",c,NP) then t.i = t.i+1 end
						if c:isDamageCard() then
							for _,friend in sgs.list(self.friends)do
								if to:canUse(c,friend) and to:getHandcardNum()>2
								and self:ajustDamage(to,friend,1,c)>1
								then return true end
							end
						end
					end
					if t.p==1 and to:getHp()<getBestHp(to)
					or t.p>0 and (self:isWeak(to) or NP:getHp()<getBestHp(NP) and self:getOverflow(NP)<1)
					then return true end
					if t.p<1 and not self:willSkipPlayPhase(NP) then
						if t.p>0 then
							if NP:hasSkills("nosjizhi|jizhi|nosrende|zhiheng")
							or NP:hasSkill("rende") and not NP:hasUsed("RendeCard")
							or NP:hasSkill("jilve") and NP:getMark("&bear")>0
							then return true end
						else
							for _,enemy in sgs.list(self.enemies)do
								if t.i>0 and not self:willSkipPlayPhase(enemy,true)
								or t.s>0 and to:distanceTo(enemy)==1 and (self:willSkipPlayPhase(enemy,true) or self:willSkipDrawPhase(enemy,true))
								or t.a>0 and (enemy:hasWeapon("Axe") or getCardsNum("Axe",enemy,self.player)>0)
								then return true
								elseif t.c>0
								and getCardsNum("Slash",enemy,self.player)>2 then
									for _,friend in sgs.list(self.friends)do
										if enemy:distanceTo(friend)==1
										and self:slashIsEffective(dummyCard(),friend,enemy)
										then return true end
									end
								end
							end
						end
					end
				end
			end
		end
	else
		
	end
end

sgs.ai_can_damagehp.zili = function(self,from,card,to)
	return not(self:isWeak(to) or to:hasSkill("paiyi"))
	and self:ajustDamage(from,to,1,card)>0
end

sgs.ai_can_damagehp.wumou = function(self,from,card,to)
	return to:getMark("&wrath")<7 and not self:isWeak(to)
	and self:ajustDamage(from,to,1,card)>0
end

sgs.ai_can_damagehp.longhun = function(self,from,card,to)
	return to:getHp()>1 and self:ajustDamage(from,to,1,card)~=0
end

sgs.ai_can_damagehp.tianxiang = function(self,from,card,to)
	local d = {damage=1}
	d.nature = card and sgs.card_damage_nature[card:getClassName()] or sgs.DamageStruct_Normal
	return sgs.ai_skill_use["@@tianxiang"](self,d,sgs.Card_MethodDiscard)~="."
end

--evaluateCardThreat新卡牌判定表
function SmartAI:evaluateCardThreat(use, target)
    local card = use.card
    local card_class = card:getClassName()
    local threat_level = 0
    
    -- O(1) 查表 (Table Lookup)
    local rule = sgs.ai_nullification_threat_table[card_class]
    
    if rule then
        -- 命中註冊表：注入上下文並執行專屬閉包
        threat_level = threat_level + (rule.base or 0)
        if type(rule.eval) == "function" then
            threat_level = rule.eval(self, use, target, threat_level)
        end
    else
        -- 兜底邏輯 (Fallback)：處理未註冊的自定義/新擴展卡牌
        local is_trick = card:getTypeId() == sgs.Card_TypeTrick
        local is_damage = card:isDamageCard()
        local use_value = sgs.ai_use_value[card_class] or 0
        
        if is_damage then
            threat_level = threat_level + 1
            if self:isWeak(target) then threat_level = threat_level + 2 end
        elseif is_trick then
            threat_level = threat_level + (use_value >= 5 and 2 or 1)
        end
    end
    
    -- 通用修飾器：目標擁有受傷收益技能時降低威脅
    if card:isDamageCard() and self:canDamage(target, use.from, card) then
        threat_level = threat_level - 2
    end
    
    return threat_level
end


-- 通用的有代价令牌无效技能判断函数
-- 判断是否应该发动需要弃牌/失去体力来无效卡牌的技能
-- @param use 卡牌使用结构
-- @param need_discard 是否需要弃牌
-- @param need_losehp 是否需要失去体力
-- @param discard_num 需要弃牌数量
-- @param target 受影响的目标，默认为self.player
-- @return boolean 是否应该发动技能
function SmartAI:shouldInvokeCostNullifySkill(use, need_discard, need_losehp, discard_num, target)
	if not use or not use.from or use.from:isDead() then return false end
	
	target = target or self.player
	discard_num = discard_num or 1
	
	-- 判断敌我关系（基于target和use.from）
	local is_enemy_user = self:isEnemy(use.from)
	local is_friend_user = self:isFriend(use.from)
	local target_is_friend = self:isFriend(target)
	local target_is_enemy = self:isEnemy(target)
	
	-- 检查代价是否可以承受
	if need_losehp then
		-- 需要失去体力的情况
		if self.player:getHp() <= 1 and self:getAllPeachNum() < 1 then
			-- 体力为1且无桃时，只在极端情况下发动
			if not (is_enemy_user and use.card:isKindOf("Peach")) then
				return false
			end
		end
		-- 体力过低时谨慎
		if self:isWeak() and not self:needToLoseHp(self.player, use.from, use.card) then
			if self.player:getHp() - 1 <= 0 then
				return false
			end
		end
	end
	
	if need_discard then
		-- 需要弃牌的情况
		if not self.player:canDiscard(self.player, "he") then
			return false
		end
		if self.player:getCardCount(true) < discard_num then
			return false
		end
	end
	
	-- 基本情况：残局中与攻击者同阵营且目标濒死时的判断
	if self.role == "rebel" and sgs.ai_role[use.from:objectName()] == "rebel" 
		and hasJueqingEffect(use.from, target) and target:getHp() < 2 
		and self:getAllPeachNum() < 1 and target_is_friend then 
		return false 
	end
	
	-- 判断是否应该为目标无效
	-- 如果目标是友方，且使用者是敌人，应该发动
	-- 如果目标是敌人，且使用者是友方（例如桃），不应该发动
	local should_nullify = false
	
	if target_is_friend then
		-- 目标是友方时
		should_nullify = is_enemy_user 
			or (is_friend_user and self.role == "loyalist" and not use.from:hasSkill("jueqing") 
				and use.from:isLord() and target:getHp() < 2)
	elseif target_is_enemy then
		-- 目标是敌人时，通常不无效（除非是有益卡牌）
		if use.card:isKindOf("Peach") or use.card:isKindOf("Analeptic") 
			or use.card:isKindOf("GodSalvation") or use.card:isKindOf("ExNihilo") then
			should_nullify = true
		end
	end
	
	if not should_nullify then return false end
	
	-- 通用判断逻辑：基于卡牌对目标的威胁程度
	local card = use.card
	local threat_level = self:evaluateCardThreat(use, target)  -- 威胁等级
	
	-- 1. 判断卡牌是否对目标有效
	if not self:hasTrickEffective(card, target, use.from) then
		return false
	end
	
	-- 2. 判断伤害类卡牌
	if card:isDamageCard() then
		-- 检查伤害是否有效
		local nature = sgs.DamageStruct_Normal
		if card:isKindOf("FireSlash") or card:isKindOf("FireAttack") then
			nature = sgs.DamageStruct_Fire
		elseif card:isKindOf("ThunderSlash") then
			nature = sgs.DamageStruct_Thunder
		end
		
		if not self:damageIsEffective(target, nature, use.from) then
			return false
		end
		
		-- 计算预期伤害
	local card_nature = nature or (card and sgs.card_damage_nature[card:getClassName()])
	local expected_damage = self:ajustDamage(use.from, target, 1, card, card_nature)
	
	-- 高伤害直接发动
	if expected_damage > 1 then
		threat_level = threat_level + 3
	elseif expected_damage > 0 then
		threat_level = threat_level + 2
	end
	
	-- 濒死状态下任何伤害都是高威胁
	if self:isWeak(target) then
		threat_level = threat_level + 3
	end
	
	-- 属性杀连环判断
	if card:isKindOf("NatureSlash") and target:isChained() then
		if not self:isGoodChainTarget(target, card, use.from) then
			threat_level = threat_level + 2
		end
	end
	
	-- 火攻特殊判断
	if card:isKindOf("FireAttack") then
		if target:hasArmorEffect("vine") or target:getMark("@gale") > 0 then
			threat_level = threat_level + 2
		end
	end
	
	-- 检查目标是否有应对手段
	if card:isKindOf("Slash") then
		local jink_num = self:getExpectedJinkNum(use)
		local target_jink = getCardsNum("Jink", target, self.player)
		if target_jink < jink_num then
			threat_level = threat_level + 2
		end
	elseif card:isKindOf("AOE") then
		local response_card = card:isKindOf("SavageAssault") and "Slash" or "Jink"
		if getCardsNum(response_card, target, self.player) == 0 then
			threat_level = threat_level + 2
		end
		elseif card:isKindOf("Duel") then
			if getCardsNum("Slash", target, self.player) == 0 then
				threat_level = threat_level + 2
			end
		end
		
		-- 检查目标的受伤收益技能（降低威胁）
		if self:canDamage(target,use.from,card) then
			threat_level = threat_level - 2
		end
		
	-- 3. 判断控制类卡牌
	elseif card:isKindOf("Dismantlement") or card:isKindOf("Snatch") or card:isKindOf("Zhujinqiyuan") or card:isKindOf("xianzhencard") then
		if not target:isAllNude() then
			-- 检查目标是否有重要牌
			if getCardsNum("Peach", target, self.player) > 0 and self:isWeak(target) then
				threat_level = threat_level + 3
			end
			if getCardsNum("Analeptic", target, self.player) > 0 and self:isWeak(target) then
				threat_level = threat_level + 2
			end
			-- 关键装备
			local weapon, armor = target:getWeapon(), target:getArmor()
			local user = weapon and sgs.aiEquipBeneficiary(self.room,target,weapon:getEffectiveId())
			if user and weapon:isKindOf("Crossbow") and user:hasWeapon(weapon:objectName())
				and getCardsNum("Slash", user, self.player) > 1 then
				threat_level = threat_level + 2
			end
			user = armor and sgs.aiEquipBeneficiary(self.room,target,armor:getEffectiveId())
			if user and user:hasArmorEffect(armor:objectName()) then
				if armor:isKindOf("EightDiagram") or armor:isKindOf("Vine") or armor:isKindOf("RenwangShield") then
					threat_level = threat_level + 2
				else
					threat_level = threat_level + 1
				end
			end
			-- 判定区保护
			if self:willSkipPlayPhase(target) or self:willSkipDrawPhase(target) then
				threat_level = threat_level + 2
			end
			-- 基础威胁
			threat_level = threat_level + 1
		end
		
	-- 4. 判断延时锦囊
	elseif card:isKindOf("Indulgence") or card:isKindOf("QhstandardIndulgence") then
		if not self:willSkipPlayPhase(target) then
			-- 出牌阶段重要性判断
			if self:hasSkills("zhiheng|rende|nosrende|jizhi|nosjizhi|luoyi|nosluoyi", target) then
				threat_level = threat_level + 3
			end
			if getCardsNum("Peach", target, self.player) > 0 and self:isWeak(target) then
				threat_level = threat_level + 2
			end
			for _, skill in sgs.list(target:getVisibleSkillList()) do
				if string.find(skill:getDescription(), "出牌阶段") or string.find(skill:getDescription(), "出牌阶段限一次") then
					threat_level = threat_level + 2
				end
			end
			threat_level = threat_level + 2
		end
		
	elseif card:isKindOf("SupplyShortage") then
		if not self:willSkipDrawPhase(target) then
			-- 摸牌阶段重要性判断
			if self:hasSkills("luoshen|yongsi|yinling", target) then
				threat_level = threat_level + 3
			end
			if target:getHandcardNum() <= 1 then
				threat_level = threat_level + 2
			end
			for _, skill in sgs.list(target:getVisibleSkillList()) do
				if string.find(skill:getDescription(), "摸牌阶段") then
					threat_level = threat_level + 2
				end
			end
			threat_level = threat_level + 2
		end
		
	elseif card:isKindOf("Lightning") then
		-- 闪电判断
		local can_retrial = self:hasSkills("guicai|guidao|nosguicai|jilve|huanshi", target)
		if not can_retrial then
			local enemy_retrial = false
			for _, enemy in ipairs(self.enemies) do
				if enemy:hasSkills("guicai|guidao|nosguicai|jilve") then
					enemy_retrial = true
					break
				end
			end
			if enemy_retrial then
				threat_level = threat_level + 2
			else
				threat_level = threat_level + 1
			end
		end
		
	-- 5. 判断借刀杀人
	elseif card:isKindOf("Collateral") then
		local victim = nil
		for _, p in sgs.qlist(sgs.getCachedAlivePlayers()) do
			if p:hasFlag("CollateralVictim") then
				victim = p
				break
			end
		end
		if victim then
			if self:isFriend(victim) then
				threat_level = threat_level + 3
			elseif not target:canSlash(victim, nil, false) then
				threat_level = threat_level + 2
			elseif getCardsNum("Slash", target, self.player) == 0 then
				threat_level = threat_level + 2
			else
				threat_level = threat_level + 1
			end
		end
	elseif card:isKindOf("quanxiang") then
		threat_level = threat_level + 2
	elseif card:isKindOf("together_go_die") then
		threat_level = threat_level + 2
	elseif card:isKindOf("Luojingxiashi") then
		threat_level = threat_level + 2
	elseif card:isKindOf("BearingDownBorder") then
		threat_level = threat_level + 2
	elseif card:isKindOf("GodFlower") then
		if getCardsNum("Slash", target, self.player) == 0 then
			threat_level = threat_level + 2
		else
			threat_level = threat_level + 1
		end
		
	-- 6. 铁索连环
	elseif card:isKindOf("IronChain") then
		if not target:isChained() then
			-- 将被横置
			if not self:isWeak(target) then
				threat_level = threat_level + 1
			end
		end
		
	-- 7. 有益卡牌的判断
	elseif card:isKindOf("ExNihilo") or card:isKindOf("Peach") 
		or card:isKindOf("Analeptic") or card:isKindOf("GodSalvation") 
		or card:isKindOf("AmazingGrace") or card:isKindOf("Dongzhuxianji") or card:isKindOf("Lianjunshengyan") or card:isKindOf("GodNihilo") or card:isKindOf("rotenburo") or card:isKindOf("EXCard_YJJG") or card:isKindOf("Yuanjun") or card:isKindOf("Tunliang") or card:isKindOf("TacticalCombo") or card:isKindOf("Liangleichadao") or card:isKindOf("Xiongdiqixin") or card:isKindOf("Shengsiyugong") or card:isKindOf("Hongyundangtou") or card:isKindOf("Wutianwujie") or card:isKindOf("JingxiangGoldenage") or card:isKindOf("Zengbingjianzao") then
		-- 如果目标是敌人，这些有益卡牌应该被无效
		if target_is_enemy then
			threat_level = threat_level + 2
		else
			return false
		end
	end
	
    if threat_level < 0 then return false end 
    
    -- 2. 計算沉沒成本與代價 (Cost Calculation)
	local cost_value = 0
	if need_losehp then
        cost_value = cost_value + (self.player:getHp() <= 2 and 4 or 2)
	end
	if need_discard then
        cost_value = cost_value + (discard_num * 1.5)
	end
	return threat_level > cost_value
end



sgs.ai_guhuo_card.guhuo = function(self,cname,class_name)
	local handcards = self:addHandPile("h")
	if #handcards>0 then
		handcards = self:sortByUseValue(handcards) -- 按保留值排序
		local hc,fake,question = {},{},#self.enemies
		local all = sgs.getMode=="_mini_48"
		for _,enemy in sgs.list(self.enemies)do
			if enemy:hasSkill("chanyuan")
			or enemy:hasSkill("hunzi") and enemy:getMark("hunzi")<1
			then question = question-1 end
			if question<1 then all = true end
		end
		for _,h in sgs.list(handcards)do
			if h:isKindOf(class_name) then table.insert(hc,h)
			elseif self:getCardsNum(class_name)>0
			then table.insert(fake,h) end
		end
		if all then hc = handcards end
		if #hc>1 or #hc>0 and all then
			local index = 1
			if not all and (class_name=="Peach" or class_name=="Analeptic" or class_name=="Jink")
			then index = #hc end
			return "@GuhuoCard="..hc[index]:getEffectiveId()..":"..cname
		end
	 	question = question<1 and 100 or #self.enemies/question
		if #fake>0 and math.random(1,5)<=question
		then return "@GuhuoCard="..fake[1]:getEffectiveId()..":"..cname end
		if #hc>0 then return "@GuhuoCard="..hc[1]:getEffectiveId()..":"..cname end
		if self:isWeak() then
			if class_name=="Analeptic" and self:getCardsNum("Peach,Analeptic")<1
			then return "@GuhuoCard="..handcards[1]:getEffectiveId()..":"..cname end
			if class_name=="Jink" then return "@GuhuoCard="..handcards[1]:getEffectiveId()..":"..cname end
		end
		if class_name=="Jink" and math.random(1,#handcards+1)<(#handcards+1)/2
		then return "@GuhuoCard="..handcards[1]:getEffectiveId()..":"..cname
		elseif class_name=="Slash" and math.random(1,#handcards+2)>(#handcards+1)/2
		then return "@GuhuoCard="..handcards[1]:getEffectiveId()..":"..cname
		elseif class_name=="Peach" or class_name=="Analeptic" then
			question = self.room:getCurrentDyingPlayer()
			if question and self:isFriend(question) and math.random(1,#handcards+1)>(#handcards+1)/2
			then return "@GuhuoCard="..handcards[1]:getEffectiveId()..":"..cname end
		end
	end
end

sgs.ai_guhuo_card.nosguhuo = function(self,cname,class_name)
	if self.player:hasFlag(cname.."nosguhuoFailed") then return end
	local handcards = self:addHandPile("h")
	if #handcards>0 then
		handcards = self:sortByUseValue(handcards) -- 按保留值排序
		local hc,fake,question = {},{},#self.enemies
		for _,enemy in sgs.list(self.enemies)do
			if enemy:getHp()<2 then question = question-1 end
		end
		for _,h in sgs.list(handcards)do
	 		if h:isKindOf(class_name) and h:getSuit()==2
			then table.insert(hc,h) end
		end
		for _,h in sgs.list(handcards)do
			if h:isKindOf(class_name)
			then if h:getSuit()~=2 then table.insert(hc,h) end
			elseif self:getCardsNum(class_name)>0
			then table.insert(fake,h) end
		end
		if question<1 then hc = handcards end
		self.player:setFlags(cname.."nosguhuoFailed")
		question = self.room:getCurrentDyingPlayer()
		if question and self:isFriend(question) and #hc>0
		then return "@NosGuhuoCard="..hc[1]:getEffectiveId()..":"..cname end
		if self:isWeak() then
			for _,h in sgs.list(handcards)do
				if class_name=="Analeptic" and not isCard("Peach,Analeptic",h,self.player)
				then return "@NosGuhuoCard="..h:getEffectiveId()..":"..cname end
			end
			if #hc>0 then return"@NosGuhuoCard="..hc[1]:getEffectiveId()..":"..cname end
			if class_name=="Jink" then return"@NosGuhuoCard="..handcards[1]:getEffectiveId()..":"..cname end
		end
		if #fake>0 and self:isWeak()
		then return "@NosGuhuoCard="..fake[1]:getEffectiveId()..":"..cname end
	 	if #hc>1 or #hc>0 and hc[1]:getSuit()==2 then
			local index = 1
			if class_name=="Peach" or class_name=="Jink"
			or class_name=="Analeptic" then index = #hc end
			return "@NosGuhuoCard="..hc[index]:getEffectiveId()..":"..cname
		end
	end
end

sgs.ai_guhuo_card.taoluan = function(self,cname,class_name)
	if self:getCardsNum(class_name)<1 and self.player:getCardCount()>0 then
		local he = self.player:getCards("he")
		he = self:sortByUseValue(he,nil,"l") -- 按保留值排序
	 	self:sort(self.friends_noself,"card",true)
		if #self.friends_noself>0 and self.friends_noself[1]:getCardCount()>1 or self.player:getHp()>1
		then return "@TaoluanCard="..he[1]:getEffectiveId()..":"..cname end
	end
end

sgs.ai_ajustdamage_to.shenjun = function(self,from,to,card,nature)
	if to:getGender()~=from:getGender() and nature~="T"
	then return -99 end
end

sgs.ai_ajustdamage_to.fenyong = function(self,from,to,card,nature)
	if to:getMark("@fenyong")>0
	then return -99 end
end

sgs.ai_ajustdamage_to["&dawu"] = function(self,from,to,card,nature)
	if nature~="T"
	then return -99 end
end

sgs.ai_ajustdamage_to["&ollie"] = function(self,from,to,card,nature)
	--return -99
end

sgs.ai_ajustdamage_to.jgyuhuo = function(self,from,to,card,nature)
	if nature=="F" then return -99 end
end

sgs.ai_ajustdamage_to.shixin = function(self,from,to,card,nature)
	if nature=="F" then return -99 end
end

sgs.ai_ajustdamage_to["&jinxuanmu-Clear"] = function(self,from,to,card,nature)
	return -99
end

sgs.ai_ajustdamage_from.tenyearzishou = function(self,from,to,card,nature)
	if from:objectName()~=to:objectName()
	then return -99 end
end

sgs.ai_ajustdamage_from.olzishou = function(self,from,to,card,nature)
	if from:hasFlag("olzishou") and from:objectName()~=to:objectName()
	then return -99 end
end

sgs.ai_ajustdamage_from.olchezheng = function(self,from,to,card,nature)
	if from:getPhase()==sgs.Player_Play and not to:inMyAttackRange(from)
	then return -99 end
end

sgs.ai_ajustdamage_to.shichou = function(self,from,to,card,nature)
	if to:getMark("xhate")>0 then
		for _,p in sgs.list(self.room:getOtherPlayers(to))do
			if p:getMark("hate_"..to:objectName())>0 and p:getMark("@hate_to")>0
			then return self:ajustDamage(from,p,0,card,nature) end
		end
	end
end

sgs.ai_ajustdamage_to.yuce = function(self,from,to,card,nature)
	if not to:isKongcheng() and to:getHp()>1 then
		if self:isFriend(to,from) then return -1
		else
			if from:objectName()~=self.player:objectName() then
				if from:getHandcardNum()<=2
				then return -1 end
			else
				if getKnownCard(to,self.player,"TrickCard,EquipCard",false,"h")<to:getHandcardNum()
				and getCardsNum("TrickCard,EquipCard",from,self.player)-from:getEquips():length()<1
				or getCardsNum("BasicCard",from,self.player)<2
				then return -1 end
			end
		end
	end
end

sgs.ai_ajustdamage_to.shibei = function(self,from,to,card,nature)
	if getKnownCard(from,self.player,"TrickCard")>1
	or getKnownCard(from,self.player,"Slash")>1 and (getKnownCard(from,self.player,"Crossbow")>0 or from:hasSkills(sgs.double_slash_skill))
	or from:hasSkills(sgs.straight_damage_skill)
	or self:getOverflow(from)>0 then
	else
		return to:getMark("shibei")<1
	end
end

sgs.ai_card_priority.jianying = function(self,card,v)
	if self.player:getMark("JianyingSuit")==card:getSuit()+1
	or self.player:getMark("JianyingNumber")==card:getNumber()
	then return 10 end
end

sgs.ai_card_priority.yanxiao = function(self,card,v)
	if card:isKindOf("YanxiaoCard") and self.player:containsTrick("YanxiaoCard")
	then v = 0.10 end
end

sgs.ai_card_priority.luanji = function(self,card,v)
	if card:isKindOf("ArcheryAttack")
	then return 6 end
end

sgs.ai_card_priority.sp_moonspear = function(self,card,v)
	if card:isBlack() and self.player:getPhase()==sgs.Player_NotActive
	then return 5 end
end

sgs.ai_card_priority.moon_spear = function(self,card,v)
	if card:isBlack() and self.player:getPhase()==sgs.Player_NotActive
	then return 5 end
end

sgs.ai_card_priority.shuangxiong = function(self,card,v)
	if card:isKindOf("Duel")
	then return 6.3 end
end

sgs.ai_card_priority.cihuai = function(self,card,v)
	if card:isKindOf("Slash")
	and self.player:getMark("@cihuai")>0
	then return 9 end
end

sgs.ai_card_priority.danshou = function(self,card,v)
	if (card:isDamageCard() or sgs.dynamic_value.damage_card[card:getClassName()])
	and not self.player:hasSkill("jueqing")
	then v = 0 end
end

sgs.ai_card_priority.kuanggu = function(self,card,v)
	if card:isKindOf("Peach")
	then v = 1.09 end
end

sgs.ai_card_priority.kofkuanggu = function(self,card,v)
	if card:isKindOf("Peach")
	then v = 1.09 end
end

sgs.ai_ajustdamage_to.heg_mingshi = function(self,from,to,card,nature)
    -- V2 Mingshi checks the damage source's revealed generals, not equipment counts.
    if from and not from:hasShownAllGenerals() then return -1 end
end

sgs.ai_ajustdamage_to.ranshang = function(self,from,to,card,nature)
	if nature=="F"
	then return 1 end
end

sgs.ai_ajustdamage_to["&kuangfeng"] = function(self,from,to,card,nature)
	if nature=="F"
	then return 1 end
end

sgs.ai_ajustdamage_to.vine = function(self,from,to,card,nature)
	if nature=="F" and not IgnoreArmor(from,to)
	then return 1 end
end

sgs.ai_ajustdamage_to.gongqing = function(self,from,to,card,nature)
	if from:getAttackRange()>3
	then return 1 end
end

sgs.ai_ajustdamage_from.xionghuo = function(self,from,to,card,nature)
	if to:getMark("@brutal")>0
	then return 1 end
end

sgs.ai_ajustdamage_from.jinjian = function(self,from,to,card,nature)
	if from:getMark("&jinjianreduce-Clear")>0
	then return -from:getMark("&jinjianreduce-Clear") end
	if not self:isFriend(from)
	then return 1 end
end

sgs.ai_ajustdamage_to.jinjian = function(self,from,to,card,nature)
	if to:getMark("&jinjianadd-Clear")>0
	then return to:getMark("&jinjianadd-Clear") end
end

sgs.ai_ajustdamage_from.jieyuan = function(self,from,to,card,nature)
	if not beFriend(to,from)
	and (to:getHp()>=from:getHp() or from:getMark("jieyuan_rebel-Keep")>0)
	and (from:getHandcardNum()>=3 or (from:getMark("jieyuan_renegade-Keep")>0 and not from:isNude()))
	then return 1 end
end

sgs.ai_ajustdamage_to.chouhai = function(self,from,to,card,nature)
	if to:isKongcheng()
	then return 1 end
end

sgs.ai_ajustdamage_from.jiedao = function(self,from,to,card,nature)
	if from:getLostHp()>0 and not beFriend(to,from)
	then return from:getLostHp() end
end

sgs.ai_ajustdamage_from.lingren = function(self,from,to,card,nature)
	if from:getPhase()==sgs.Player_Play and to:hasFlag("lingren_damage_to")
	then return 1 end
end

sgs.ai_ajustdamage_from.zhuixi = function(self,from,to,card,nature)
	if from:faceUp()~=to:faceUp()
	then return 1 end
end

sgs.ai_ajustdamage_to.zhuixi = function(self,from,to,card,nature)
	if from:faceUp()~=to:faceUp()
	then return 1 end
end

sgs.ai_ajustdamage_from["@luoyi"] = function(self,from,to,card,nature)
	if card and card:isKindOf("Duel")
	then return 1 end
end

sgs.ai_ajustdamage_to.yj_yinfengyi = function(self,from,to,card,nature)
	if card and card:isKindOf("TrickCard")
	then return 1 end
end

sgs.ai_ajustdamage_to.zl_yinfengjia = function(self,from,to,card,nature)
	if card and card:isKindOf("TrickCard")
	then return 1 end
end

sgs.ai_ajustdamage_to.yinshi = function(self,from,to,card,nature)
	if card and hasYinshiEffect(to) and (card:getTypeId()==2 or card:isKindOf("NatureSlash") or nature~="N")
	then return -99 end
end

sgs.ai_ajustdamage_from.wenjiu = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash") and slash:isBlack()
	then return 1 end
end

sgs.ai_ajustdamage_from.shenli = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash") and from:getMark("@struggle")>0
	then return math.min(3,from:getMark("@struggle")) end
end

sgs.ai_ajustdamage_from["&mobileliyong"] = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash")
	then return 1 end
end

sgs.ai_ajustdamage_from.wangong = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash") and from:getMark("&wangong")+from:getMark("wangong")>0
	then return 1 end
end

sgs.ai_ajustdamage_from["&kannan"] = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash")
	then return from:getMark("&kannan") end
end

sgs.ai_ajustdamage_from.jie = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash") and slash:isRed()
	then return 1 end
end

sgs.ai_ajustdamage_from.zonghuo = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash")
	then nature = "F" end
end

sgs.ai_ajustdamage_from.anjian = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash") and not to:inMyAttackRange(from)
	then return 1 end
end

sgs.ai_ajustdamage_to.jiaojin = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash") and from:isMale() and to:getEquips():length()>0
	then return -1 end
end

sgs.ai_ajustdamage_from.guding_blade = function(self,from,to,slash,nature)
	if slash and slash:isKindOf("Slash") and to:isKongcheng()
	then return 1 end
end

sgs.ai_card_priority.zhulou = function(self,card,v)
	if self.useValue
	and card:isKindOf("Weapon")
	then v = 2 end
end

sgs.ai_card_priority.taichen = function(self,card,v)
	if self.useValue
	and card:isKindOf("Weapon")
	then v = 2 end
end

sgs.ai_card_priority.qiangxi = function(self,card,v)
	if self.useValue
	and card:isKindOf("Weapon")
	then v = 2 end
end

sgs.ai_card_priority.kurou = function(self,card,v)
	if self.useValue
	and card:isKindOf("Crossbow")
	then return 9 end
end

sgs.ai_card_priority.yizhong = function(self,card,v)
	if self.useValue
	and card:isKindOf("Armor")
	then v = 2 end
end

sgs.ai_card_priority.bazhen = function(self,card,v)
	if self.useValue
	and card:isKindOf("Armor")
	then v = 2 end
end

sgs.ai_card_priority.kuanggu = function(self,card,v)
	if self.useValue
	and card:inherits("Shit")
	and card:getSuit()~=sgs.Card_Spade
	then v = 0.1 end
end

sgs.ai_card_priority.jizhi = function(self,card,v)
	if self.useValue
	and card:isKindOf("TrickCard")
	then v = v+3 end
end

sgs.ai_card_priority.nosjizhi = function(self,card,v)
	if self.useValue
	and card:isNDTrick()
	then v = v+4 end
end

sgs.ai_card_priority.shuangxiong = function(self,card,v)
	if self.useValue
	and table.contains(card:getSkillNames(), "shuangxiong")
	then v = 6 end
end

sgs.ai_card_priority.wumou = function(self,card,v)
	if self.useValue and card:isNDTrick() and not card:isKindOf("AOE")
	and not (card:isKindOf("Duel") and self.player:hasUsed("WuqianCard"))
	then v = 1 end
end

sgs.ai_card_priority.tenyearchouhai = function(self,card,v)
	if self.useValue
	and self.player:getHandcardNum()<=1
	then v = 1 end
end

sgs.ai_card_priority.chouhai = function(self,card,v)
	if self.useValue
	and self.player:hasFlag("canshi")
	and self.player:getHandcardNum()<=2
	then v = 1 end
end

sgs.ai_card_priority.canshi = function(self,card,v)
	if self.useValue and self.player:hasFlag("canshi")
	then v = v-2 end
end

sgs.ai_card_priority.halberd = function(self,card,v)
	if self.useValue and card:isKindOf("Slash")
	and self.player:isLastHandCard(card)
	then v = 10 end
end

sgs.ai_card_priority.spear = function(self,card)
	if table.contains(card:getSkillNames(), "spear")
	then
		if self.useValue
		then return -1 end
		return -0.2
	end
end

sgs.ai_card_priority.jie = function(self,card)
	if card:isKindOf("Slash") and card:isRed()
	then return 0.16 end
end

sgs.ai_card_priority.chongzhen = function(self,card)
	if table.contains(card:getSkillNames(), "longdan")
	then
		if self.useValue
		then return 1 end
		return 0.08
	end
end

sgs.ai_card_priority.fuhun = function(self,card)
	if table.contains(card:getSkillNames(), "fuhun")
	then
		if self.useValue
		then return self.player:getPhase()==sgs.Player_Play and 1 or -1 end
		return self.player:getPhase()==sgs.Player_Play and 0.06 or -0.05
	end
end

sgs.ai_card_priority.jiang = function(self,card)
	if card:isKindOf("Slash") and card:isRed()
	then return 0.05 end
end

sgs.ai_card_priority.wushen = function(self,card)
	if card:isKindOf("Slash") and card:getSuit()==sgs.Card_Heart
	then return 0.03 end
end

sgs.ai_card_priority.olwushen = function(self,card)
	if card:isKindOf("Slash") and card:getSuit()==sgs.Card_Heart
	then return 0.03 end
end

sgs.ai_card_priority.lihuo = function(self,card)
	if table.contains(card:getSkillNames(), "lihuo")
	then return -0.02 end
end

sgs.ai_card_priority.mingzhe = function(self,card)
	if card:isRed() then return self.player:getPhase()~=sgs.Player_NotActive and 0.05 or -0.05 end
end

sgs.ai_card_priority.zenhui = function(self,card)
	if card:isBlack() and (card:isKindOf("Slash") or card:isNDTrick())
	and sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget,self.player,card)<1
	and not self.player:hasFlag("zenhui")
	then return 0.1 end
end

sgs.ai_target_revises.god_diagram = function(to,card)
	if card:isKindOf("Slash")
	then return true end
end

sgs.ai_target_revises.vine = function(to,card)
	if card:isKindOf("SavageAssault")
	or card:isKindOf("ArcheryAttack")
	or card:isKindOf("Chuqibuyi")
	or card:objectName()=="slash"
	then return true end
end

sgs.ai_nullification.kongcheng = function(self,trick,from,to,positive,null_num)
	if positive and from and self:isEnemy(from) and self:isFriend(to)
	and sgs.ai_role[from:objectName()]~="neutral"
	and self.player:getHandcardNum()<=null_num 
	then return true end
end

sgs.ai_nullification.wumou = function(self,trick,from,to,positive,null_num)
	if self.player:getMark("&wrath")<1 and self:isWeak()
	or not self:isWeak() and to:objectName()==self.player:objectName() and trick:isDamageCard()
	then return false end
end

sgs.ai_target_revises["dream"] = function(to,card)
	if to:isLocked(card) then return true end
end

sgs.ai_target_revises.huoshou = function(to,card)
	if card:isKindOf("SavageAssault")
	then return true end
end

sgs.ai_target_revises.danlao = function(to,card,self,use)
	if card:isKindOf("TrickCard") and use.to:length()>1
	and not self:isFriend(to)
	then return true end
end

sgs.ai_target_revises.xiemu = function(to,card,self,use)
	if card:getTypeId()>0 and card:isBlack() and self:isEnemy(to)
	and to:getMark("@xiemu_"..self.player:getKingdom())>0
	and not(self:isWeak(to) and card:isDamageCard())
	then return true end
end

sgs.ai_target_revises.juxiang = function(to,card)
	if card:isKindOf("SavageAssault")
	then return true end
end

sgs.ai_target_revises.manyi = function(to,card)
	if card:isKindOf("SavageAssault")
	then return true end
end

sgs.ai_target_revises.olzhennan = function(to,card)
	if card:isKindOf("SavageAssault")
	then return true end
end

sgs.ai_target_revises.tenyearzongshi = function(to,card)
	if (card:isKindOf("DelayedTrick") or not card:isBlack() and not card:isRed())
	and to:getPhase()==sgs.Player_NotActive and to:getHandcardNum()>=to:getMaxCards()
	then return true end
end

sgs.ai_target_revises["@late"] = function(to,card,self)
	return card:isKindOf("Slash") or card:isNDTrick()
end

sgs.ai_target_revises.noswuyan = function(to,card,self)
	return card:isNDTrick() and self.player~=to
	and not hasJueqingEffect(self.player,to)
end

sgs.ai_target_revises.wuyan = function(to,card,self)
	return card:isNDTrick() and card:isDamageCard()
	and not hasJueqingEffect(self.player,to)
end

sgs.ai_use_revises.wuyan = function(self,card,use)
	if card:isKindOf("SavageAssault") then
		local menghuo = self.room:findPlayerBySkillName("huoshou")
		if menghuo and (not menghuo:hasSkill("wuyan") or hasJueqingEffect(menghuo))
		then else return false end
	elseif card:isKindOf("AOE") then
		if self:hasHuangenEffect(self.friends_noself)
		then else return false end
	elseif card:isNDTrick() and card:isDamageCard()
	and not hasJueqingEffect(self.player)
	then return false end
end

sgs.ai_use_revises.noswuyan = function(self,card,use)
	if card:isKindOf("AOE") then
		if self:hasHuangenEffect(self.friends_noself)
		then else return false end
	elseif card:isKindOf("AmazingGrace") then use.card = card
	elseif card:isKindOf("GlobalEffect") then
		if self.player:isWounded() or self.player:hasSkills("nosjizhi|jizhi")
		then use.card = card else return false end
	elseif card:isNDTrick() and not card:targetFixed()
	then use.card = nil return false end
end

sgs.ai_use_revises.luanji = function(self,card,use)
	if card:isKindOf("AOE") and self.player:getRole()=="lord" and sgs.turncount<2 and math.random()>0.7
	then self.player:addMark("AI_fangjian-Clear") end
end

sgs.ai_use_revises.nosgongqi = function(self,card,use)
	if card:isKindOf("EquipCard") and self:getSameEquip(card)
	and self:slashIsAvailable(nil,false)
	then return false end
end

sgs.ai_use_revises.xiaoji = function(self,card,use)
	if card:isKindOf("EquipCard") and self:evaluateArmor(card)>-5
	then use.card = card return true end
end

sgs.ai_use_revises.kofxiaoji = function(self,card,use)
	if card:isKindOf("EquipCard") and self:evaluateArmor(card)>-5
	then use.card = card return true end
end

sgs.ai_use_revises.yongsi = function(self,card,use)
	if card:isKindOf("EquipCard") and self:getOverflow()<2
	then return false end
end

sgs.ai_use_revises.qixi = function(self,card,use)
	if card:isKindOf("EquipCard")
	and card:isBlack()
	then
		local same = self:getSameEquip(card)
		if same and same:isBlack()
		then return false end
	end
end

sgs.ai_use_revises.duanliang = function(self,card,use)
	if card:isKindOf("EquipCard")
	and card:isBlack()
	then
		local same = self:getSameEquip(card)
		if same and same:isBlack()
		then return false end
	end
end

sgs.ai_use_revises.yinling = function(self,card,use)
	if card:isKindOf("EquipCard")
	and card:isBlack()
	then
		local same = self:getSameEquip(card)
		if same and same:isBlack()
		then return false end
	end
end

sgs.ai_use_revises.guose = function(self,card,use)
	if card:isKindOf("EquipCard")
	and card:getSuit()==sgs.Card_Diamond
	then
		local same = self:getSameEquip(card)
		if same and same:getSuit()==sgs.Card_Diamond
		then return false end
	end
end

sgs.ai_use_revises.longhun = function(self,card,use)
	if card:isKindOf("EquipCard")
	and card:getSuit()==sgs.Card_Diamond
	then
		local same = self:getSameEquip(card)
		if same and same:getSuit()==sgs.Card_Diamond
		then return false end
	end
end

sgs.ai_use_revises.jijiu = function(self,card,use)
	if card:isKindOf("EquipCard") and card:isRed() then
		local same = self:getSameEquip(card)
		if same and same:isRed() then return false end
	end
end

sgs.ai_use_revises.guidao = function(self,card,use)
	if card:isKindOf("EquipCard")
	and card:isBlack()
	then
		local same = self:getSameEquip(card)
		if same and same:isBlack()
		then return false end
	end
end

sgs.ai_use_revises.junxing = function(self,card,use)
	if card:isKindOf("EquipCard")
	and self:getSameEquip(card)
	then return false end
end

sgs.ai_use_revises.jiehuo = function(self,card,use)
	if (card:isKindOf("Weapon") or card:isKindOf("OffensiveHorse"))
	and self.player:getMark("jiehuo")<0 and card:isRed()
	then return false end
end

sgs.ai_use_revises.zhulou = function(self,card,use)
	if card:isKindOf("Weapon") and self:getSameEquip(card)
	then return false end
end

sgs.ai_use_revises.taichen = function(self,card,use)
	if card:isKindOf("Weapon")
	then
		local same = self:getSameEquip(card)
		if same
		then
			same = sgs.Card_Parse("@TaichenCard="..same:getEffectiveId())
			if self:aiUseCard(same).card
			then return false end
		end
	end
end

sgs.ai_use_revises.qiangxi = function(self,card,use)
	if card:isKindOf("Weapon")
	and not self.player:hasUsed("QiangxiCard")
	then
		local same = self:getSameEquip(card)
		if same
		then
			same = sgs.Card_Parse("@QiangxiCard="..same:getEffectiveId())
			same = self:aiUseCard(same)
			if same.card and same.card:subcardsLength()==1
			then return false end
		end
	end
end

sgs.ai_use_revises.paoxiao = function(self,card,use)
	if card:isKindOf("Crossbow")
	then return false end
end

sgs.ai_use_revises.tenyearpaoxiao = function(self,card,use)
	if card:isKindOf("Crossbow")
	then return false end
end

sgs.ai_use_revises.olpaoxiao = function(self,card,use)
	if card:isKindOf("Crossbow")
	then return false end
end

sgs.ai_use_revises.nosfuhun = function(self,card,use)
	if card:isKindOf("Crossbow")
	then return false end
end

sgs.ai_use_revises.zhiheng = function(self,card,use)
	if card:isKindOf("Weapon")
	and not card:isKindOf("Crossbow")
	and self:getSameEquip(card)
	and not self.player:hasUsed("ZhihengCard")
	then return false end
end

sgs.ai_use_revises.jilve = function(self,card,use)
	if card:isKindOf("Weapon")
	and self.player:getMark("&bear")>0
	and not card:isKindOf("Crossbow")
	and self:getSameEquip(card)
	and not self.player:hasUsed("ZhihengCard")
	then return false end
end

sgs.ai_use_revises.tiaoxin = function(self,card,use)
	if card:isKindOf("DefensiveHorse") then
		local dummy = dummy()
		dummy.defHorse = true
		if self:aiUseCard(sgs.Card_Parse("@TiaoxinCard=."),dummy).card
		then return false end
	end
end

end



-- ============================================
-- 新 API：getBestTarget（積分制目標選擇）
-- ============================================

--[[
	輔助函數：檢查卡牌是否為傷害類卡牌
	參數：card: 可以是 nil、卡牌對象 或字符串 "damage"
	返回值：true - 是傷害牌, false - 不是傷害牌
	用途：在 ai_target_recommend 中判斷是否需要考慮賣血技能
]]
function SmartAI:checkIsDamageCard(card)
	if type(card) == "string" then
		if card == "damage" then
			return true
		end
		if table.contains(sgs.damageSkillsList, card) then
			return true
		end
		return false
	elseif card and type(card) ~= "string" then
		return card:isDamageCard()
	end
	return false
end

--[[
	輔助函數：檢查是否為讓別人獲得牌的行為
	參數：card: 可以是 nil、卡牌對象 或字符串 "draw"
	返回值：true - 是獲得牌的行為, false - 不是
	用途：在 ai_target_recommend 中判斷是否需要考慮獲得牌相關技能
]]
function SmartAI:checkIsDrawCard(card)
	if type(card) == "string" then
		if card == "draw" then
			return true
		end
		if table.contains(sgs.drawSkillsList, card) then
			return true
		end
		return false
	elseif card and type(card) ~= "string" then
		if card:isKindOf("ExNihilo")
		or card:isKindOf("AmazingGrace")
		or card:isKindOf("IronChain")
		or card:isKindOf("Dongzhuxianji")
		then
			return true
		end
		return false
	end
	return false
end

--[[
	輔助函數：檢查是否為增益效果
	參數：card: 可以是 nil、卡牌對象 或字符串 "buff"
	用途：在 ai_target_recommend 中判斷是否需要考慮增益相關技能
]]
function SmartAI:checkIsBuff(card)
	if type(card) == "string" then
		if card == "buff" then
			return true
		end
		if table.contains(sgs.buffSkillsList, card) then
			return true
		end
		return false
	elseif card and type(card) ~= "string" then
		if card:isKindOf("Peach") then
			return true
		end
		return false
	end
	return false
end

--[[
	輔助函數：檢查是否為減益效果
	參數：card: 可以是 nil、卡牌對象 或字符串 "debuff"
	用途：在 ai_target_recommend 中判斷是否需要考慮減益相關技能
]]
function SmartAI:checkIsDebuff(card)
	if type(card) == "string" then
		if card == "debuff" then
			return true
		end
		if table.contains(sgs.debuffSkillsList, card) then
			return true
		end
		return false
	elseif card and type(card) ~= "string" then
		if card:isKindOf("Dismantlement")
		or card:isKindOf("Snatch")
		or card:isKindOf("Indulgence")
		or card:isKindOf("SupplyShortage")
		or card:isKindOf("IronChain")
		or card:isDamageCard()
		then
			return true
		end
		return false
	end
	return false
end

--[[
	輔助函數：檢查是否為回復效果
	參數：card: 可以是 nil、卡牌對象 或字符串 "recover"
	用途：在 ai_target_recommend 中判斷是否需要考慮回復相關技能
]]
function SmartAI:checkIsRecover(card)
	if type(card) == "string" then
		if card == "recover" then
			return true
		end
		if table.contains(sgs.recoverSkillsList, card) then
			return true
		end
		if sgs.recover_skill and sgs.recover_skill:match(card) then
			return true
		end
		if sgs.recover_hp_skill and sgs.recover_hp_skill:match(card) then
			return true
		end
		if sgs.save_skill and sgs.save_skill:match(card) then
			return true
		end
		return false
	elseif card and type(card) ~= "string" then
		if card:isKindOf("Peach")
		or card:isKindOf("Analeptic")
		or card:isKindOf("GodSalvation")
		then
			return true
		end
		return false
	end
	return false
end

--[[
	輔助函數：檢查是否為翻面效果
	參數：card: 可以是 nil、卡牌對象 或字符串 "turnOver"
	用途：在 AI 決策中判斷是否涉及翻面行為
]]
function SmartAI:checkIsTurnOver(card)
	if type(card) == "string" then
		if card == "turnOver" then
			return true
		end
		if table.contains(sgs.turnOverSkillsList, card) then
			return true
		end
		return false
	elseif card and type(card) ~= "string" then
		return false
	end
	return false
end

--[[
	輔助函數：檢查是否為減少手牌/裝備的卡牌
	參數：card: 可以是 nil、卡牌對象 或字符串 "decrease"
	用途：在 ai_target_recommend 中判斷是否需要考慮失去牌相關技能
]]
function SmartAI:checkIsDecreaseCard(card)
	if type(card) == "string" then
		if card == "decrease" then
			return true
		end
		if table.contains(sgs.decreaseSkillsList, card) then
			return true
		end
		return false
	elseif card and type(card) ~= "string" then
		if card:isKindOf("Dismantlement")
		or card:isKindOf("Snatch")
		or card:isKindOf("Collateral")
		then
			return true
		end
		return false
	end
	return false
end

-- 判斷角色是否擁有翻面類技能
function SmartAI:hasTurnOverSkill(player)
	if not player then return false end
	
	for _,ac in ipairs(aiConnect(player))do
		if self:checkIsTurnOver(ac:objectName()) then
			return true
		end
	end
	return false
end

-- 判斷角色是否擁有回復類技能
function SmartAI:hasRecoverSkill(player)
	if not player then return false end
	for _, skill in sgs.qlist(aiConnect(player)) do
		if self:checkIsRecover(skill:objectName()) then
			return true
		end
	end
	return false
end

-- 判斷角色是否擁有救人類技能（瀕死時救人）
function SmartAI:hasSaveSkill(player)
	if not player then return false end
	for _, skill in sgs.qlist(aiConnect(player)) do
		local skill_name = skill:objectName()
		if sgs.save_skill and sgs.save_skill:match(skill_name) then
			return true
		end
	end
	return false
end

--[[
	函數名：buildTargetRecommendContext
	功能：建立目標推薦系統的卡牌上下文（ctx），供 ai_target_recommend 評估函數使用
	參數：
		card:  卡牌對象 或 技能名字符串（虛擬牌上下文）
		flags: 可選標記（如棄牌判定的 "he" 等）
	返回值：ctx 表，欄位：
		isDamage / isDebuff / isTurnOver / isRecovery / isDraw / isBuff / isDecrease / flags
]]
function SmartAI:buildTargetRecommendContext(card, flags)
	return {
		isDamage = self:checkIsDamageCard(card),
		isDebuff = self:checkIsDebuff(card),
		isTurnOver = self:checkIsTurnOver(card),
		isRecovery = self:checkIsRecover(card),
		isDraw = self:checkIsDrawCard(card),
		isBuff = self:checkIsBuff(card),
		isDecrease = self:checkIsDecreaseCard(card),
		isVirtual = type(card) == "string",
		flags = flags
	}
end

--[[
	函數名：getBestTarget
	功能：從目標列表中選出目標（加權隨機制）
	
	分數 > 0 的目標按分數比例進行加權隨機選擇
	（類似 Pokémon Run and Bun 的選擇機制）
	分數 <= 0 的目標完全排除 /由 findPlayerToDamage 剃除 -999 目標並提供物理排序
	效能防線：外層建立 ctx 緩存，避免迴圈內重複
	
	參數：
		targets: 候選目標列表（數組）
		card:    將要使用的卡牌
		from:    攻擊來源（默認 self.player）
	
	返回值：
		選中的目標（ServerPlayer），如果沒有合適目標則返回 nil
]]
function SmartAI:getBestTarget(targets, card, from, flags)
    if not targets or #targets == 0 then return nil end
    from = from or self.player
    
    local ctx = self:buildTargetRecommendContext(card, flags)
    
    local target_list = targets
    local rank_map = {}
    
    -- [2] 路由分支：傷害牌走核心精算引擎
    if ctx.isDamage then
        -- 獲取過濾與排序後的目標陣列
        target_list = self:findPlayerToDamage(1, from, nil, targets, 0, card)
        if not target_list or #target_list == 0 then return nil end
        
        -- 預先計算排名分數映射
        local max_rank = #target_list
        for index, target in ipairs(target_list) do
            local score = 1
            if max_rank > 1 then
                score = 1 + (max_rank - index) * (4 / (max_rank - 1))
            else
                score = 5
            end
            rank_map[target:objectName()] = score
        end
    end

	local active_recommends
    if sgs.ai_active_recommends_cache then
        active_recommends = sgs.ai_active_recommends_cache
    else
        active_recommends = {}
        local all_players = sgs.getCachedAlivePlayers()
        
        for _, p in ipairs(all_players) do
            for _, skill_name in ipairs(aiConnect(p)) do
                local func = sgs.ai_target_recommend[skill_name]
                if func then
                    table.insert(active_recommends, {
                        owner = p,
                        eval = func
                    })
                end
            end
        end
        
        sgs.ai_active_recommends_cache = active_recommends
    end
    
    local scored_targets = {}
    for _, target in ipairs(target_list) do
        local final_score = 0
        
        if ctx.isDamage then
            final_score = rank_map[target:objectName()] or 0
        else
            final_score = self:getTargetBaseScore(target, card, from, flags)
        end

        if final_score > 0 then
            local vetoed = false
            
            -- O(K) 遍歷：僅執行場上實際存在的 recommend 邏輯
            for _, rec in ipairs(active_recommends) do
                local adjust = rec.eval(self, from, target, card, rec.owner, ctx)
                if type(adjust) == "number" then
                    final_score = final_score + adjust
                elseif adjust == false then
                    vetoed = true -- 一票否決 (Veto)
                    break
                end
            end
            
            -- 全局 recommend：不依賴技能持有，固定執行
            if not vetoed then
                for _, rec in ipairs(sgs.ai_target_recommend_global) do
                    local adjust = rec.eval(self, from, target, card, nil, ctx)
                    if type(adjust) == "number" then
                        final_score = final_score + adjust
                    elseif adjust == false then
                        vetoed = true -- 一票否決 (Veto)
                        break
                    end
                end
            end
            
            if vetoed then final_score = -100 end
            if final_score > 0 then
                table.insert(scored_targets, { target = target, score = final_score })
            end
            
        end
    end
    
    -- [4] 容錯與加權隨機 (Weighted Random)

    if #scored_targets == 1 then 
        return scored_targets[1].target
    end
	if #scored_targets == 0 then 
        return nil
    end

    
    local total_score = 0
    for _, st in ipairs(scored_targets) do
        total_score = total_score + st.score
    end
    
    local rand = math.random() * total_score
    local cumulative = 0
    for _, st in ipairs(scored_targets) do
        cumulative = cumulative + st.score
        if rand <= cumulative then return st.target end
    end
    
    return scored_targets[#scored_targets].target
end

--[[
	函數名：getBestTargetOr（opt-in 適配器）
	功能：getBestTarget 的封裝 — 推薦系統無結果時執行 fallback
	用途：讓 ai_skill_playerchosen 等選人回調一行接入目標推薦系統
	參數：
		targets:  候選目標（數組或 QList，QList 會自動轉換）
		card:     卡牌對象 或 技能名字符串（虛擬牌上下文）
		from:     來源（默認 self.player）
		fallback: 可選函數 function(self, targets, card, from)，無推薦結果時調用
		flags:    可選區域標記，傳給 getBestTarget
	返回值：選中的目標（ServerPlayer），無合適目標且無 fallback 時返回 nil
	示例：
		sgs.ai_skill_playerchosen.some_skill = function(self, targets)
			return self:getBestTargetOr(targets, "some_skill", self.player, function(self, victims)
				return victims[1]
			end)
		end
]]
function SmartAI:getBestTargetOr(targets, card, from, fallback, flags)
    if targets and type(targets) ~= "table" then
        targets = sgs.QList2Table(targets)
    end
    local target = self:getBestTarget(targets, card, from, flags)
    if target then return target end
    if type(fallback) == "function" then
        return fallback(self, targets, card, from)
    end
    return nil
end

--[[
	函數名：getTargetBaseScore
	功能：計算目標的基礎評分（不包含 recommend 修正）
	
	參數：
		target: 要評分的目標
		card:   將要使用的卡牌
		from:   攻擊來源
	
	返回值：
		基礎分（數值，越高越優先）
	
	【基礎分數體系】（基礎分 = 0）
	1. 傷害類/減益類牌：敵人 +2，友方 -3
	2. 威脅等級修正（僅敵人）：objectiveLevel > 3 → +1 ~ +2
	3. 血量修正（僅敵人）：瀕死 +3，低血量 +1 ~ +2
	4. 增益類牌：友方 +3，敵人 -3
]]
function SmartAI:getTargetBaseScore(target, card, from, flags)
    from = from or self.player
    local score = 0
    local isFriend = self:isFriend(target, from)
    local isEnemy = self:isEnemy(target, from)
    
    if not (isFriend or isEnemy) then return 0 end

    -- [1] 傷害牌評分
    if self:checkIsDamageCard(card) then
        if self:damageIsEffective(target, card, from) then
            local damage = self:ajustDamage(from, target, 1, card)
            if damage > 0 then
                if isEnemy then
                    if not self:needToLoseHp(target, from, card) then
                        score = score + 2
                        if target:getHp() <= damage then
                            score = score + 3  -- 斬殺
                        elseif self:isWeak(target) then
                            score = score + 1
                        end
                    end
                else
                    if not self:needToLoseHp(target, from, card) then
                        score = score - 3
                    end
                end
            end
        end
    end

    -- [2] 回復牌評分
    if self:checkIsRecover(card) then
        if target:isWounded() then
            score = score + (isFriend and 2 or -2)
        end
		if self:hasRecoverSkill(target) or self:hasSaveSkill(target) then
			score = score + (isFriend and 2 or -2)
		end
    end

    -- [3] 摸牌類評分
    if self:checkIsDrawCard(card) then
        if self:canDraw(target, from) then
            if not self:needKongcheng(target) then
                score = score + (isFriend and 2 or -2)
            end
			local notDraw = type(flags)=="table" and flags.notDraw==true
			if self:needDraw(target,notDraw) then
				score = score + (isFriend and 2 or -2)
			end
        else
            score = score - 1  -- 無效目標扣分
        end
    end

    -- [4] 棄牌/破壞類評分
    if self:checkIsDecreaseCard(card) then
		-- 突襲的候選已由引擎按 canGet("h") 過濾。
		local isNosTuxi = card == "nostuxi"
		if not isNosTuxi and not from:canDiscard(target, flags) then
			return -5  -- 無效目標
		end
		
		-- 判定是拆牌(不獲得)還是順牌(獲得)
		local isObtain = isNosTuxi or (card and type(card) ~= "string" and card:isKindOf("Snatch"))
		
		if isEnemy then
			if self:doDisCard(target, flags, isObtain) then
				local dangerous = self:getDangerousCard(target)
				local valuable = self:getValuableCard(target)
				score = score + 2  -- 基礎分
				if dangerous then score = score + 2 end
				if valuable then score = score + 1 end
			else
				score = score - 1  -- 不適合棄牌
			end
		elseif isFriend then
			if self:doDisCard(target, flags, isObtain) then
				score = score + 1  -- 友軍需要棄牌
			else
				score = score - 2  -- 友軍不想被棄牌
			end
		end
	end
	

    -- [5] 身份與威脅修正
    if target:isLord() then score = score + 1 end
    if isEnemy then
        local objLevel = self:objectiveLevel(target)
        if objLevel > 3 then
            score = score + math.min(objLevel - 3, 2)
        end
    end

    return score
end

--[[============================================
	目標推薦系統（ai_target_recommend）
	
	用於各技能對目標選擇的影響評估，由 SmartAI:getBestTarget 驅動（加權隨機選擇）

	【註冊方式】
	1. 技能持有型（目標持有該技能時才生效，helper 已自動處理 to:hasSkill 樣板）：
		sgs.registerTargetRecommend("skill_name", function(self, from, to, card, skill_owner, ctx)
			...
		end)
		（特殊邏輯可直接賦值 sgs.ai_target_recommend[name]，如 guagu 判斷 from 持有技能）
	2. 全局型（不依賴技能持有，固定對所有目標執行，如鐵索/求援配合）：
		sgs.registerGlobalTargetRecommend("name", function(self, from, to, card, skill_owner, ctx)
			...
		end)

	【評估函數參數】
		self:        SmartAI 實例
		from:        行動來源
		to:          被評估的目標
		card:        卡牌對象 或 技能名字符串（虛擬牌上下文）
		skill_owner: 技能持有者（全局型為 nil）
		ctx:         buildTargetRecommendContext 的結果，欄位：
		             isDamage / isDebuff / isTurnOver / isRecovery / isDraw / isBuff / isDecrease / flags

	【返回值協議】
		數值修正（-5 ~ +5）：
		-5：極度不推薦（嚴重危險）
		-3：中度不推薦（較強反制）
		-2：輕度不推薦（普通反制）
			0： 中性
		+2：輕度推薦
		+3：中度推薦
		+5：強烈推薦
		false：一票否決（Veto），目標直接排除

	【使用方式（opt-in）】
		在 ai_skill_playerchosen 等選人回調中：
			return self:getBestTargetOr(targets, "skill_name", self.player, fallback_fn)
		若技能以字符串作為虛擬牌上下文，需先用 sgs.registerSkillCardType 登記類型：
			sgs.registerSkillCardType("skill_name", "draw")
			（可選類型：damage / draw / buff / debuff / recover / decrease / turnOver）
============================================]]

-- 技能類型登記表（供 sgs.registerSkillCardType 使用）
local skill_card_type_lists = {
	damage = sgs.damageSkillsList,
	draw = sgs.drawSkillsList,
	buff = sgs.buffSkillsList,
	debuff = sgs.debuffSkillsList,
	recover = sgs.recoverSkillsList,
	decrease = sgs.decreaseSkillsList,
	turnOver = sgs.turnOverSkillsList,
}

-- 登記技能的卡牌類型（虛擬牌上下文用），防重複
function sgs.registerSkillCardType(skill_name, type_name)
	local list = skill_card_type_lists[type_name]
	assert(list, "sgs.registerSkillCardType: unknown type " .. tostring(type_name))
	if not table.contains(list, skill_name) then
		table.insert(list, skill_name)
	end
end

-- 註冊技能持有型目標推薦（自動處理 to:hasSkill 樣板與 ctx 補全）
function sgs.registerTargetRecommend(skill_name, fn)
	sgs.ai_target_recommend[skill_name] = function(self, from, to, card, skill_owner, ctx)
		if not to or not to:hasSkill(skill_name) then
			return 0
		end
		ctx = ctx or self:buildTargetRecommendContext(card)
		return fn(self, from, to, card, skill_owner, ctx)
	end
end

-- 註冊全局目標推薦（不依賴技能持有，固定對所有目標執行），同名重複註冊會覆蓋
function sgs.registerGlobalTargetRecommend(name, fn)
	for _, entry in ipairs(sgs.ai_target_recommend_global) do
		if entry.name == name then
			entry.eval = fn
			return
		end
	end
	table.insert(sgs.ai_target_recommend_global, { name = name, eval = fn })
end

-- 註冊賣血/受傷害反應型 recommend（自動處理 ctx.isDamage 與 checkMasochismInvalid）
-- spec:
--   invalid: 數字，可選 — 賣血技被失效（絕情/潛襲）時的分數；不設則跳過此檢查
--   rules:   數組，可選 — { when = function(self, from, to, card) return bool end, score = 數字 }
--            按順序評估，第一個成立的返回其分數；全不成立返回 0
function sgs.registerMasochismRecommend(skill_name, spec)
	sgs.registerTargetRecommend(skill_name, function(self, from, to, card, skill_owner, ctx)
		if not ctx.isDamage then
			return 0
		end
		if spec.invalid ~= nil and checkMasochismInvalid(from, to, card) then
			return spec.invalid
		end
		if spec.rules then
			for _, rule in ipairs(spec.rules) do
				if rule.when(self, from, to, card) then
					return rule.score
				end
			end
		end
		return 0
	end)
end

-- 輔助函數：檢查攻擊者是否會使目標的受到傷害技能失效
function checkMasochismInvalid(from, to, card)
	if not from then
		return false
	end
	
	-- 絕情：傷害視為失去體力
	if hasJueqingEffect(from,to, type(card) ~= "string" and card and sgs.card_damage_nature[card:getClassName()] or nil) then
		return true
	end

	-- 潛襲：距離為1時，非鎖定技失效（僅對殺有效）
	if to and from:hasSkill("nosqianxi") and from:distanceTo(to) == 1 and type(card) ~= "string" and card and card:isKindOf("Slash") then
		return true
	end
	
	-- 通用判斷：遍歷攻擊者的所有技能，檢查技能描述
	local general = from:getGeneral()
	if general then
		local desc = general:getSkillDescription(true) or ""
		if string.find(desc, "技能失效") or string.find(desc, "技失效") then
			return true
		end
	end
	
	local general2 = from:getGeneral2()
	if general2 then
		local desc2 = general2:getSkillDescription(true) or ""
		if string.find(desc2, "技能失效") or string.find(desc2, "技失效") then
			return true
		end
	end
	
	return false
end

-- 剛烈（新版）
sgs.registerMasochismRecommend("ganglie", {
	invalid = 3,
	rules = {
		{ when = function(self, from, to, card) return from:getHp() < 2 end, score = -3 },
	},
})

-- nosganglie（舊版剛烈）
sgs.registerMasochismRecommend("nosganglie", {
	invalid = 2,
	rules = {
		{ when = function(self, from, to, card) return from:getHp() < 2 end, score = -2 },
	},
})

-- 節命
sgs.registerMasochismRecommend("jieming", {
	invalid = 2,
	rules = {
		{
			when = function(self, from, to, card)
	local apn = self:getAllPeachNum(to)
	local damageNum = self:ajustDamage(from, to, 1, card)
				return apn + to:getHp() > damageNum
					and self.getJiemingChaofeng and self:getJiemingChaofeng(to) > -4
			end,
			score = -2
		},
	},
})

-- 遺計
sgs.registerMasochismRecommend("yiji", {
	invalid = 2,
	rules = {
		{
			when = function(self, from, to, card)
	local apn = self:getAllPeachNum(to)
	local damageNum = self:ajustDamage(from, to, 1, card)
				return apn + to:getHp() > damageNum
					and self.findFriendsByType and not self:findFriendsByType(sgs.Friend_Draw, to)
			end,
			score = -2
		},
	},
})

-- 秘計
sgs.registerMasochismRecommend("miji", {
	invalid = 2,
	rules = {
		{ when = function() return true end, score = -2 },
	},
})

sgs.registerMasochismRecommend("nosmiji", {
	invalid = 2,
	rules = {
		{ when = function() return true end, score = -2 },
	},
})

-- 歸心
sgs.registerMasochismRecommend("guixin", {
	invalid = 2,
	rules = {
		{ when = function(self, from, to, card) return to:aliveCount() > 2 end, score = -2 },
	},
})

-- 放逐
sgs.registerMasochismRecommend("fangzhu", {
	invalid = 4,
	rules = {
		{
			when = function(self, from, to, card)
	local apn = self:getAllPeachNum(to)
	local damageNum = self:ajustDamage(from, to, 1, card)
				return to:getLostHp() < 2 or (apn + to:getHp() > damageNum and #self:getFriends(to) > 1)
			end,
			score = -4
		},
	},
})

-- 揮淚
sgs.registerMasochismRecommend("huilei", {
	invalid = 3,
	rules = {
		{
			when = function(self, from, to, card)
	local damageNum = self:ajustDamage(from, to, 1, card)
				return not to:isLord() and to:getHp() <= damageNum and from:getHandcardNum() >= 4
			end,
			score = -3
		},
		{
			when = function(self, from, to, card)
				local damageNum = self:ajustDamage(from, to, 1, card)
				return not to:isLord() and to:getHp() <= damageNum
					and self.compareRoleEvaluation and self:compareRoleEvaluation(to, "rebel", "loyalist") == "rebel"
			end,
			score = 0
		},
		{
			when = function(self, from, to, card)
				local damageNum = self:ajustDamage(from, to, 1, card)
				return not to:isLord() and to:getHp() <= damageNum
			end,
			score = -2
		},
	},
})

-- 天香
sgs.registerMasochismRecommend("tianxiang", {
	invalid = 2,
	rules = {
		{
			when = function(self, from, to, card)
				if not getKnownCard or getKnownCard(to, from, "diamond,club") >= to:getHandcardNum() then
					return false
				end
		local damageNum = self:ajustDamage(from, to, 1, card)
		for _, friend in ipairs(self.friends or {}) do
			if friend:getHp() + self:getCardsNum("Peach") - damageNum < 2 then
						return true
			end
		end
				return false
			end,
			score = -2
		},
	},
})

-- 武魂
sgs.registerMasochismRecommend("wuhun", {
	invalid = 5,
	rules = {
		{
			when = function(self, from, to, card)
				if to:isLord() or #self:getFriends(to, true) == 0 then return false end
		local maxfriendmark, maxenemymark = 0, 0
		for _, friend in ipairs(self.friends or {}) do
			local friendmark = friend:getMark("&nightmare+#" .. to:objectName())
					if friendmark > maxfriendmark then maxfriendmark = friendmark end
		end
		for _, enemy in ipairs(self.enemies or {}) do
			local enemymark = enemy:getMark("&nightmare+#" .. to:objectName())
					if enemymark > maxenemymark and enemy ~= to then maxenemymark = enemymark end
		end
		local damageNum = self:ajustDamage(from, to, 1, card)
		if self:isEnemy(to) then
					return maxfriendmark + damageNum - to:getHp() / 2 >= maxenemymark
						and not (#self.enemies == 1 and #self.friends + #self.enemies == self.room:alivePlayerCount())
				else
					return maxfriendmark + damageNum - to:getHp() / 2 > maxenemymark
			end
			end,
			score = -5
		},
	},
})

-- 斷腸
sgs.registerTargetRecommend("duanchang", function(self, from, to, card, skill_owner, ctx)
	if not ctx.isDamage then
		return 0
	end
	local damageNum = self:ajustDamage(from, to, 1, card)
	if to:getHp() <= damageNum and from:getMaxHp() < 6 and not to:isLord() and #self:getFriends(to, true) > 0 then
		if not (from:getMaxHp() >= 3 and from:getArmor() and from:getDefensiveHorse()) then
			if from:isLord() and self:isWeak() or (self.room:getLord() and from:getRole() == "renegade") then
				return -5
			end
		end
	end
	return 0
end)

-- 雪恨/血集/新剛烈
sgs.registerTargetRecommend("xuehen", function(self, from, to, card, skill_owner, ctx)
	if not ctx.isDamage then
		return 0
	end
	if self.isWeak and self:isWeak(self.friends) then
		return -2
	end
	return 0
end)

sgs.ai_target_recommend["xueji"] = function(self, from, to, card, skill_owner, ctx)
	if not to:hasSkill("xueji") then
		return 0
	end
	return sgs.ai_target_recommend["xuehen"](self, from, to, card, skill_owner, ctx)
end

sgs.ai_target_recommend["neoganglie"] = function(self, from, to, card, skill_owner, ctx)
	if not to:hasSkill("neoganglie") then
		return 0
	end
	return sgs.ai_target_recommend["xuehen"](self, from, to, card, skill_owner, ctx)
end

-- 魂姿
sgs.registerTargetRecommend("hunzi", function(self, from, to, card, skill_owner, ctx)
	if not ctx.isDamage then
		return 0
	end
	if self:isFriend(from, to) and to:getHp() == 2 and to:getMark("hunzi") < 1 then
		local damageNum = self:ajustDamage(from, to, 1, card)
		if math.abs(damageNum) == 1 and not ctx.isVirtual and card:isKindOf("Slash") and card:getSkillName() ~= "lihuo" then
			return 10
		end
	end
	if to:getMark("hunzi") < 1 and to:isLord() and to:getHp() >= 2 then
		local damageNum = self:ajustDamage(from, to, 1, card)
		if math.abs(damageNum) == 1 and sgs.playerRoles and sgs.playerRoles["loyalist"] and sgs.playerRoles["loyalist"] > 0 then
			return -2
		end
	end
	return 0
end)

-- 固穀（特殊：判斷 from 持有技能，直接賦值）
sgs.ai_target_recommend["guagu"] = function(self, from, to, card, skill_owner, ctx)
	if not card or ctx.isVirtual or not card:isKindOf("Slash") then
		return 0
	end
	if to:isLord() and from:hasSkill("guagu") then
		if to:getLostHp() >= 1 and getCardsNum("Jink", to, from) < 1 then
			if self:isFriend(from, to) then
				local damageNum = self:ajustDamage(from, to, 1, card)
				if math.abs(damageNum) == 1 and card:getSkillName() ~= "lihuo" then
					return 10
				end
			end
		end
	end
	return 0
end

-- 連鎖配合（全局型）
sgs.registerGlobalTargetRecommend("chain_slash_friend", function(self, from, to, card, skill_owner, ctx)
	if not card or ctx.isVirtual or not card:isKindOf("NatureSlash") then
		return 0
	end
	if self:isFriend(from, to) and hasChainEffect(to, from) then
		if self:isGoodChainTarget(to, card, from) then
			return 10
		end
	end
	return 0
end)

-- 求援效果（全局型）
sgs.registerGlobalTargetRecommend("qiuyuan_effect", function(self, from, to, card, skill_owner, ctx)
	if not card or ctx.isVirtual or not card:isKindOf("Slash") then
		return 0
	end
	if self:hasQiuyuanEffect(from, to) then
		return 10
	end
	return 0
end)

-- 雷擊配合（全局型）
sgs.registerGlobalTargetRecommend("leiji_slash_friend", function(self, from, to, card, skill_owner, ctx)
	if not card or ctx.isVirtual or not card:isKindOf("Slash") then
		return 0
	end
	if self:isFriend(from, to) then
		if (to:isWounded() and self:findLeijiTarget(to, 50, from, 1))
		   or self:findLeijiTarget(to, 50, from, -1) then
			local damageNum = self:ajustDamage(from, to, 1, card)
			if math.abs(damageNum) == 1 and card:getSkillName() ~= "lihuo" then
				return 10
			end
		end
	end
	return 0
end)

-- 激昂
sgs.registerTargetRecommend("jiang", function(self, from, to, card, skill_owner, ctx)
	if not card or ctx.isVirtual then
		return 0
	end
	local is_duel = card:isKindOf("Duel")
	local is_red_slash = card:isKindOf("Slash") and card:isRed()
	if is_duel or is_red_slash then
		return -1
	end
	return 0
end)


dofile"lua/ai/debug-ai.lua"
dofile"lua/ai/imagine-ai.lua"
dofile"lua/ai/standard_cards-ai.lua"
dofile"lua/ai/maneuvering-ai.lua"
dofile"lua/ai/classical-ai.lua"
dofile"lua/ai/standard-ai.lua"
dofile"lua/ai/chat-ai.lua"
dofile"lua/ai/basara-ai.lua"
dofile"lua/ai/hegemony-ai.lua"
dofile"lua/ai/hulaoguan-ai.lua"
dofile"lua/ai/jiange-defense-ai.lua"
dofile"lua/ai/boss-ai.lua"
dofile"lua/ai/pindian-ai.lua"

local loaded = "standard|standard_cards|maneuvering|sp"

local ai_files = sgs.GetFileNames("lua/ai")

for _,aextension in ipairs(sgs.Sanguosha:getExtensions())do
	if loaded:match(aextension) then continue end
	local sl = string.lower(aextension).."-ai.lua"
	for _,ai_file in ipairs(ai_files)do
		if sl==string.lower(ai_file)
		then
			-- 單一套件 AI 檔載入失敗 (檔案損壞/半寫) 只跳過該套件,
			-- 不讓整個 smart-ai 載入失敗 (否則 Room 的 m_lua 會被清空)
			-- 用磁碟實際檔名 ai_file (而非全小寫 sl) 以相容 case-sensitive 檔案系統
			local ok, err = pcall(dofile, "lua/ai/"..ai_file)
			if not ok then print("AI script load failed: "..tostring(err)) end
			break
		end
	end
end

dofile"lua/ai/sp-ai.lua"
dofile"lua/ai/special3v3-ai.lua"

for _,ascenario in ipairs(sgs.Sanguosha:getModScenarioNames())do
	if loaded:match(ascenario) then continue end
	local sl = string.lower(ascenario).."-ai.lua"
	for _,ai_file in ipairs(ai_files)do
		if sl==string.lower(ai_file)
		then
			local ok, err = pcall(dofile, "lua/ai/"..ai_file)
			if not ok then print("Scenario AI load failed: "..tostring(err)) end
			break
		end
	end
end

for _,skill in ipairs(sgs.ai_skills)do
	sgs.ai_fill_skill[skill.name] = skill.getTurnUseCard
end

-- Automatically set ai_cardneed for all liegong-like skills
for skill_name, _ in pairs(sgs.ai_canliegong_skill) do
	if not sgs.ai_cardneed[skill_name] then
		sgs.ai_cardneed[skill_name] = sgs.ai_cardneed.slash
	end
end

-- =========================================================
-- 診斷插樁: 純 Lua 取樣分析器
-- 用 debug.sethook 的 count 遮罩取樣, 把 VM 指令歸給當下執行的 Lua 行,
-- 只反映 Lua 指令取樣比例，不計 C++ (SWIG wrapper) 的耗時；不是牆鐘時間分析。
-- 預設關閉; QSAN_LUA_PROFILE=1 開啟, QSAN_LUA_PROFILE_SEC 設定回報間隔 (預設 2 秒)。
-- =========================================================
if os and os.getenv and (os.getenv("QSAN_LUA_PROFILE") or "") ~= "" then
	local samples = {}
	local sample_count = 0
	local period = tonumber(os.getenv("QSAN_LUA_PROFILE_SEC") or "") or 2
	local step = tonumber(os.getenv("QSAN_LUA_PROFILE_STEP") or "") or 50000
	local last_dump = os.clock()
	local getinfo = debug.getinfo

	local function dump()
		local keys = {}
		for k in pairs(samples) do keys[#keys + 1] = k end
		table.sort(keys, function(a, b) return samples[a] > samples[b] end)
		local parts = {}
		for i = 1, math.min(#keys, 10) do
			parts[#parts + 1] = string.format("%s=%d(%.0f%%)", keys[i], samples[keys[i]],
				samples[keys[i]] * 100 / sample_count)
		end
		print(string.format("[LUA_PROFILE] samples=%d %s", sample_count,
			table.concat(parts, " ")))
		samples = {}
		sample_count = 0
	end

	debug.sethook(function()
		local info = getinfo(2, "Sln")
		if info then
			local key = string.format("%s:%d(%s)", info.short_src or "?",
				info.currentline or 0, info.name or "?")
			samples[key] = (samples[key] or 0) + 1
			sample_count = sample_count + 1
		end
		local now = os.clock()
		if now - last_dump >= period then
			last_dump = now
			if sample_count > 0 then dump() end
		end
	end, "", step)
end

-- Install after legacy/scenario definitions; unregistered old modes retain their strategy.
local base_relations = SmartAI.isFriend==base_friend and SmartAI.isEnemy==base_enemy
sgs.installModeAI(SmartAI)
if base_relations then
	installed_friend,installed_enemy=SmartAI.isFriend,SmartAI.isEnemy
	installed_friends=SmartAI.getFriends
	installed_mode,installed_controller=sgs.modeAIEnabled,sgs.ControllerTagInUse
end
