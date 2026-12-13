-- Shared by the extension callbacks in this rules VM. Only cache mode
-- membership and the existing opt-outs. Owners, flags and seat order stay live.
do
    local modes = {["20p"]=true, ["50p"]=true, ["100p"]=true, ["1000p"]=true}
    local function enabled(option, environment)
        return sgs.GetConfig(option, true) and not (os and os.getenv and os.getenv(environment) == "0")
    end
    local skill_scan = enabled("50PNativeSkillScan", "QSAN_50P_NATIVE_SKILL_SCAN")
    local flag_scan = enabled("50PNativeFlagScan", "QSAN_50P_NATIVE_FLAG_SCAN")

    function sgs.isLargeIdentityMode(mode)
        return modes[mode] == true
    end

    function sgs.useLargeRoomSkillScan(mode)
        return skill_scan and modes[mode] == true
    end

    function sgs.largeRoomMayHaveSkillOwner(player, skill_name)
        if not skill_scan or not player then return true end
        local mode = player:getGameMode()
        if not modes[mode] then return true end
        -- A correction can refer to a dead source or a player outside this room.
        local room = sgs.Sanguosha:currentRoom()
        if not room or room:getMode() ~= mode or not room.findPlayerBySkillName then return true end
        if room:findPlayerByObjectName(player:objectName(), true) ~= player then return true end
        if player:hasSkill(skill_name, true) then return true end
        if room:getPlayers():length() ~= player:getSiblings(true):length() then return true end
        return room:findPlayerBySkillName(skill_name, true) ~= nil
    end

    function sgs.largeRoomHasFlag(room, flag)
        if flag_scan and modes[room:getMode()] and room.findPlayerWithFlag then
            return room:findPlayerWithFlag(flag) ~= nil
        end
        for _, p in sgs.qlist(room:getAllPlayers()) do
            if p:hasFlag(flag) then return true end
        end
        return false
    end
end

sgs.shifa_skills = {}
sgs.wangxing_skills = {}
function addToSkills(...)
	local skills = sgs.SkillList()
	for _, s in ipairs({ ... }) do
		if sgs.Sanguosha:getSkill(s:objectName()) then
			continue
		end
		skills:append(s)
	end
	sgs.Sanguosha:addSkills(skills)
end
function CardIsAvailable(player, name, sn, suit, num)
	local dc = sgs.Sanguosha:cloneCard(name or "slash", suit or 6, num or 0)
	if dc then
		if sn then
			dc:setSkillName(sn)
		end
		dc:deleteLater()
		if dc:isAvailable(player) then
			return dc
		end
	end
end
function string:cardAvailable(player, sn, suit, num)
	return CardIsAvailable(player, self, sn, suit, num)
end
function AgCardsToName(player, type_ids, NODT, no_names)
	no_names = no_names or {}
	local tocs, toids = {}, sgs.IntList()
	type_ids = type_ids or "basic+trick"
	for _, id in sgs.qlist(sgs.Sanguosha:getRandomCards()) do
		local c = sgs.Sanguosha:getEngineCard(id)
		if NODT and c:isKindOf("DelayedTrick") or table.contains(tocs, c:objectName()) or table.contains(no_names, c:objectName()) then
			continue
		end
		if c:isAvailable(player) and string.find(type_ids, c:getType()) then
			table.insert(tocs, c:objectName())
			toids:append(c:getId())
		end
	end
	if toids:isEmpty() then
		return
	end
	local room = player:getRoom()
	room:fillAG(toids, player)
	toids = room:askForAG(player, toids, false, "AgCardsToName")
	room:clearAG(player)
	return sgs.Sanguosha:getEngineCard(toids):objectName()
end
function ShimingSkillDoAnimate(self, player, success, gn)
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	success = success and "Successful" or "Fail"
	local msg = sgs.LogMessage()
	msg.type = "#ShimingSkillDoAnimate"
	msg.from = player
	msg.arg = self
	msg.arg2 = success
	local room = player:getRoom()
	room:sendLog(msg)
	msg = player:getGeneral2()
	if msg and msg:hasSkill(self) then
		gn = gn or player:getGeneral2Name()
	end
	gn = gn or player:getGeneralName()
	room:doSuperLightbox(gn, success)
end
function SkillWakeTrigger(self, player, n, gn)
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local room = player:getRoom()
	local log = sgs.LogMessage()
	log.type = "$SkillWakeTrigger"
	log.from = player
	log.arg = self
	room:sendLog(log)
	n = n or -1
	room:sendCompulsoryTriggerLog(player, self, true, true)
	room:addPlayerMark(player, self)
	log = player:getGeneral2()
	if log and log:hasSkill(self) then
		gn = gn or player:getGeneral2Name()
	end
	gn = gn or player:getGeneralName()
	room:doSuperLightbox(gn, self)
	room:changeMaxHpForAwakenSkill(player, n, self)
	player:setTag(self, sgs.QVariant(true))
end
function NotifySkillInvoked(self, player, tos, num)
	local room = player:getRoom()
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	room:broadcastSkillInvoke(self, num or -1, player)
	local msg = sgs.LogMessage()
	msg.type = "#InvokeSkill"
	if tos and tos:length() > 0 then
		msg.type = "#ChoosePlayerWithSkill"
		for _, p in sgs.qlist(tos) do
			room:doAnimate(1, player:objectName(), p:objectName())
			msg.to:append(p)
		end
	end
	msg.from = player
	msg.arg = self
	room:sendLog(msg)
	room:notifySkillInvoked(player, self)
end
function PlayerChosen(self, player, tos, prompt, optional)
	local room = player:getRoom()
	optional = optional == true
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	tos = tos or room:getAlivePlayers()
	if not prompt then
		prompt = "PlayerChosen0:" .. self
		if optional then
			prompt = "PlayerChosen1:" .. self
		end
	end
	local to = room:askForPlayerChosen(player, tos, self, prompt, optional)
	local msg = sgs.LogMessage()
	msg.type = "$PlayerChosen"
	msg.from = player
	msg.arg = self
	if to then
		msg.to:append(to)
		room:sendLog(msg)
		room:doAnimate(1, player:objectName(), to:objectName())
		return to
	end
end
function hasCard(player, name, he)
	local cs = sgs.CardList()
	if name:match(",") then
		for _, n in ipairs(name:split(",")) do
			n = hasCard(player, n, he)
			if n then
				InsertList(cs, n)
			end
		end
		return cs:length() > 0 and cs
	end
	he = he or "he"
	local hes = sgs.CardList()
	if he:match("h") then
		hes = player:getHandcards()
	end
	if he:match("e") then
		for _, c in sgs.qlist(player:getEquips()) do
			hes:append(c)
		end
	end
	if he:match("j") then
		for _, c in sgs.qlist(player:getJudgingArea()) do
			hes:append(c)
		end
	end
	if he:match("&") then
		for _, key in ipairs(player:getPileNames()) do
			if key:match("&") or key == "wooden_ox" then
				for _, id in sgs.list(player:getPile(key)) do
					hes:append(sgs.Sanguosha:getCard(id))
				end
			end
		end
	end
	for _, c in sgs.qlist(hes) do
		if c:isKindOf(name) or c:objectName() == name then
			cs:append(c)
		end
	end
	return cs:length() > 0 and cs
end
function getKingdoms(player)
	local kingdoms = { player:getKingdom() }
	for _, p in sgs.qlist(player:getAliveSiblings()) do
		if table.contains(kingdoms, p:getKingdom()) then
			continue
		end
		table.insert(kingdoms, p:getKingdom())
	end
	return #kingdoms
end
function BfFire(player, to, n, struct)
	local damage = sgs.DamageStruct()
	damage.from = player or nil
	damage.to = to
	damage.damage = n or 1
	damage.nature = struct or sgs.DamageStruct_Fire
	to:getRoom():damage(damage)
end
function UseCardRecast(player, card, reason, n)
	card = type(card) == "number" and sgs.Sanguosha:getCard(card) or card
	local log = sgs.LogMessage()
	log.arg = reason or ""
	log.type = "$RecastCard"
	log.from = player
	log.card_str = table.concat(sgs.QList2Table(card:getSubcards()), "+")
	local r = string.sub(log.arg, 1, 1)
	if r == "_" or r == "@" then
		log.type = "$RecastCard" .. r
		log.arg = string.sub(reason, 2, -1)
	end
	local room = player:getRoom()
	room:broadcastSkillInvoke("@recast")
	if r ~= "#" then
		room:sendLog(log)
	end
	if player:hasSkill(log.arg, true) then
		room:notifySkillInvoked(player, log.arg)
	end
	r = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_RECAST, player:objectName(), log.arg, "")
	room:moveCardTo(card, player, nil, sgs.Player_DiscardPile, r, true)
	return player:drawCardsList(n or card:subcardsLength(), "recast")
end
function RandomList(rl)
	local tolist = {}
	if type(rl) == "table" then
		for _, t in ipairs(rl) do
			table.insert(tolist, t)
		end
		while #tolist > 0 do
			local t = tolist[math.random(1, #tolist)]
			table.removeOne(tolist, t)
			table.removeOne(rl, t)
			table.insert(rl, t)
		end
	else
		for _, t in sgs.qlist(rl) do
			table.insert(tolist, t)
		end
		while #tolist > 0 do
			local t = tolist[math.random(1, #tolist)]
			table.removeOne(tolist, t)
			rl:removeOne(t)
			rl:append(t)
		end
	end
	return rl
end
function BeMan(room, owner, dead)
	-- A draw from the pile has no source player or object name to resolve.
	if owner == nil then return nil end
	if type(owner) == "userdata" then
		owner = owner:objectName()
	end
	for _, p in sgs.qlist(room:getPlayers()) do
		if
			p:objectName() == owner -- and (dead~=true or p:isAlive())
		then
			return p
		end
	end
	return nil
end
function dummyCard(name, suit, number, sn)
	if type(suit) == "string" then
		sn = suit
		suit = 6
	end
	local dc = sgs.Sanguosha:cloneCard(name or "slash", suit or 6, number or 0)
	if dc then
		if sn then
			dc:setSkillName(sn)
		end
		dc:deleteLater()
		return dc
	end
end
function ToData(self)
	if type(self) == "boolean" then
		return sgs.QVariant(self)
	end
	local data = sgs.QVariant()
	data:setValue(self or "")
	return data
end

--- 執行「遺計」風格的卡牌預覽（高度自定義化）
--- 
--- **核心功能**：
--- 1. **偽移動控制**：透過 `bool` 參數決定是「將牌從手牌移出預覽」還是「將桌面上的牌移入手牌預覽」。
--- 2. **位置校驗**：在預覽前檢查卡牌是否已在桌面或摸牌堆，避免重複移動導致的 UI 錯誤。
--- 3. **隱私控制**：僅對 `player` 本人發送 `notifyMoveCards` 訊息。
---
---@param self any 技能對象或名稱
---@param player ServerPlayer 操作玩家
---@param cards sgs.IntList 待預覽的卡牌 ID 列表
---@param bool boolean 預覽方向切換（true: 移入手牌預覽；false: 移出手牌預覽）
---@param reason? integer (可選) 移動理由，預設為 S_REASON_PREVIEW
function YijiPreview(self, player, cards, bool, reason)
	reason = reason or sgs.CardMoveReason_S_REASON_PREVIEW
	self = type(self) == "string" and self or self:objectName()
	local move = sgs.CardsMoveStruct(cards, player, nil, sgs.Player_PlaceHand, sgs.Player_PlaceTable, sgs.CardMoveReason(reason, player:objectName(), self, nil))
	local room = player:getRoom()
	if bool then
		local slash = dummyCard()
		for _, id in sgs.qlist(cards) do
			if room:getCardPlace(id) ~= sgs.Player_PlaceTable and room:getCardPlace(id) ~= sgs.Player_DrawPile then
				slash:addSubcard(id)
			end
		end
		room:moveCardTo(slash, nil, sgs.Player_PlaceTable)
		move = sgs.CardsMoveStruct(cards, nil, player, sgs.Player_PlaceTable, sgs.Player_PlaceHand, sgs.CardMoveReason(reason, player:objectName(), self, nil))
	end
	local moves = sgs.CardsMoveList()
	moves:append(move)
	local guojia = sgs.SPlayerList()
	guojia:append(player)
	room:notifyMoveCards(true, moves, false, guojia)
	room:notifyMoveCards(false, moves, false, guojia)
end
function PlayerHandcardNum(player, self, num)
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local room = player:getRoom()
	local n = player:getHandcardNum()
	local msg = sgs.LogMessage()
	msg.type = "$PlayerHandcardNum"
	msg.from = player
	msg.arg = n
	msg.arg2 = num
	room:sendLog(msg)
	if n > num then
		room:askForDiscard(player, self, n - num, n - num)
	elseif num > n then
		room:drawCards(player, num - n, self)
	end
end
function Skill_msg(self, player, num)
	local room = player:getRoom()
	if type(self) ~= "string" then
		self = self:objectName()
	end
	room:broadcastSkillInvoke(self, num or 0, player)
	room:notifySkillInvoked(player, self)
	local msg = sgs.LogMessage()
	msg.type = "#Skill_msg"
	msg.from = player
	msg.arg = self
	room:sendLog(msg)
end

--- 將指定的武將牌堆 (Pile) 卡牌棄置
--- 
--- **機制描述**：
--- 使用 `S_REASON_REMOVE_FROM_PILE` 理由將卡牌移入棄牌堆。
--- 這通常用於處理如武將牌堆 (Pile) 卡牌標記被消耗並棄置的時機。
---
---@param player ServerPlayer 擁有該牌堆的角色
---@param card_id integer 要棄置的卡牌 ID
---@param skillName string 關聯的技能名稱
function throwCardFromPile(player, card_id, skillName)
	local room = player:getRoom()
	local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_REMOVE_FROM_PILE, player:objectName(), nil, skillName, "")
	room:throwCard(card_id, reason, nil)
end


--- 判斷當前角色死亡後，是否觸發遊戲結束並回傳勝利陣營。
---@param victim ServerPlayer 陣亡角色
---@return string winner 勝利陣營字串 (如 "rebel", "lord+loyalist")，若遊戲未結束則回傳空字串 ""
function getWinner(victim)
    if type(victim) ~= "userdata" then return "" end
    
    local room = victim:getRoom()
    local winner = ""
    local mode = room:getMode()

    -- 1. 3v3 模式
    if mode == "06_3v3" then
        local role = victim:getRoleEnum()
        if role == sgs.Player_Lord then
            winner = "renegade+rebel"
        elseif role == sgs.Player_Renegade then
            winner = "lord+loyalist"
        end

    -- 2. 血戰到底 (XMode)
    elseif mode == "06_XMode" then
        local role = victim:getRole()
        local leader = victim:getTag("XModeLeader"):toPlayer()
        if leader and leader:getTag("XModeBackup"):toStringList():isEmpty() then
            winner = role:startsWith("r") and "lord+loyalist" or "renegade+rebel"
        end

    -- 3. 守衛模式 (Defense)
    elseif mode == "08_defense" then
        local alive_roles = room:aliveRoles(victim)
        if not table.contains(alive_roles, "loyalist") then
            winner = "rebel"
        elseif not table.contains(alive_roles, "rebel") then
            winner = "loyalist"
        end

    -- 4. 國戰模式 (Hegemony)
    elseif sgs.GetConfig("EnableHegemony", false) then
        local has_anjiang, has_diff_kingdoms = false, false
        local init_kingdom = ""
        
        for _, p in sgs.qlist(room:getAlivePlayers()) do
            if p:property("basara_generals"):toString() ~= "" then
                has_anjiang = true
            end
            if init_kingdom == "" then
                init_kingdom = p:getKingdom()
            elseif init_kingdom ~= p:getKingdom() then
                has_diff_kingdoms = true
            end
        end

        if not has_anjiang and not has_diff_kingdoms then
            local winners = {}
            local aliveKingdom = room:getAlivePlayers():first():getKingdom()
            
            for _, p in sgs.qlist(room:getPlayers()) do
                if p:isAlive() then
                    table.insert(winners, p:objectName())
                end
                
                if p:getKingdom() == aliveKingdom then
                    local generals = p:property("basara_generals"):toString():split("+")
                    local has_second_gen = sgs.GetConfig("Enable2ndGeneral", false)
                    -- 若啟用了雙將且未明置，或主將數量大於1，則略過
                    if not (#generals > 0 and has_second_gen) and #generals <= 1 then
                        -- 如果某人死前明置了勢力，且其勢力最終存活，也視為勝利者
                        if not table.contains(winners, p:objectName()) then
                            table.insert(winners, p:objectName())
                        end
                    end
                end
            end
            winner = table.concat(winners, "+")
        end

    -- 5. 標準身份局 (Standard Mode)
    else
        local alive_roles = room:aliveRoles(victim)
        local role = victim:getRoleEnum()
        
        if role == sgs.Player_Lord then
            -- 主公陣亡：若全場僅剩一名角色且為內奸，則內奸單獨獲勝 (回傳物件名稱)，否則反賊獲勝
            if #alive_roles == 1 and alive_roles[1] == "renegade" then
                winner = room:getAlivePlayers():first():objectName()
            else
                winner = "rebel"
            end
        elseif role == sgs.Player_Rebel or role == sgs.Player_Renegade then
            -- 反賊或內奸陣亡：檢查場上是否還有反賊或內奸
            if not table.contains(alive_roles, "rebel") and not table.contains(alive_roles, "renegade") then
                winner = "lord+loyalist"
            end
        end
    end

    return winner
end


sgs.LoadTranslationTable {
	["$TransferMark"] = "%from 将 %arg2 枚 %arg 转移给 %to",
	["$DamageRevises1"] = "%from 受到的 %arg 点伤害%arg3至 %arg2 点",
	["$DamageRevises2"] = "%from 造成的 %arg 点伤害%arg3至 %arg2 点",
	["$DamageRevises0"] = "%from 防止了此次 %arg 点伤害",
	["Damage+"] = "增加",
	["Damage-"] = "减少",
	["$PlayerHandcardNum"] = "%from 将手牌数从 %arg 张调整为 %arg2 张",
	["$RecastCard_"] = "%from 执行“%arg”的效果，重铸了 %card",
	["$RecastCard@"] = "%from 发动“%arg”，重铸了 %card",
	["#Skill_msg"] = "%from 的“%arg”效果触发",
	["$SkillWakeTrigger"] = "%from 的 %arg 觉醒条件达成",
	["$PlayerChosen"] = "%from 执行“%arg”的效果，选择了 %to",
	["PlayerChosen0"] = "%src：请选择一名角色",
	["PlayerChosen1"] = "%src：你可以选择一名角色",
	["#ShimingSkillDoAnimate"] = "%from 的 %arg %arg2",
	["Successful"] = "使命成功",
	["Fail"] = "使命失败",
	["BreakCard"] = "销毁",
	["#PhaseExtra"] = "%from 将执行一个额外的 %arg",
	["$BreakCard"] = "%from 销毁了 %card",
	["$zhengsu0"] = "%from 执行 %arg 的结果为 %arg2",
	["$shifa"] = "%from 选择了“%arg3”的 %arg 回合为 %arg2 ，“%arg3”的效果将于第 %arg2 个回合结束后生效",
	["shifa"] = "施法",
	["$shifa0"] = "%from“%arg”的 %arg2 效果生效",
	["$bf_huangtian0"] = "%from 发动 %arg 的“%arg2”",
	["@Equip0lose"] = "武器栏",
	["@Equip1lose"] = "防具栏",
	["@Equip2lose"] = "+马 ",
	["@Equip3lose"] = "-马 ",
	["@Equip4lose"] = "宝物栏",
	["Player_Start"] = "准备阶段",
	["Player_Judge"] = "判定阶段",
	["Player_Draw"] = "摸牌阶段",
	["Player_Play"] = "出牌阶段",
	["Player_Discard"] = "弃牌阶段",
	["Player_Finish"] = "结束阶段",
	["basic_char"] = "基",
	["trick_char"] = "锦",
	["equip_char"] = "装",
	["zhengsu"] = "整肃",
	["zhengsu1"] = "擂进",
	["zhengsu2"] = "变阵",
	["zhengsu3"] = "鸣止",
	["zhengsu_successful"] = "成功",
	["zhengsu_fail"] = "失败",
	[":zhengsu1"] = "出牌阶段内，使用的牌点数递增且至少使用三张牌。",
	[":zhengsu2"] = "出牌阶段内，使用的牌花色均相同且至少使用两张牌。",
	[":zhengsu3"] = "弃牌阶段内，弃置的牌花色各不同且至少弃置两张牌。",
	[":&zhengsu+-+zhengsu1"] = "出牌阶段内，使用的牌点数递增且至少使用三张牌。",
	[":&zhengsu+-+zhengsu2"] = "出牌阶段内，使用的牌花色均相同且至少使用两张牌。",
	[":&zhengsu+-+zhengsu3"] = "弃牌阶段内，弃置的牌花色各不同且至少弃置两张牌。",
	["drawCards_2"] = "摸两张牌",
	["recover_1"] = "回复1点体力",
	["$zhengsu"] = "%from 选择执行 %arg 的 %arg2",
	["$jl_zhendian0"] = "%from 在“%arg”中选择了 %arg2",
	["bieshui"] = "背水",
	["Exchange:Exchange"] = "%src：是否与“%dest”中进行交换牌？",
	["Exchange0"] = "请选择牌交换至“%src”",
	["ExNihilo"] = "无中生有",
	["Dismantlement"] = "过河拆桥",
	["Nullification"] = "无懈可击",
	["Qizhengxiangsheng"] = "奇正相生",
	["Mantianguohai"] = "瞒天过海",
	["Tiaojiyanmei"] = "调剂盐梅",
	["Binglinchengxia"] = "兵临城下",
	["beishui_choice"] = "背水 %src",
	[":beishui_choice"] = "依次执行上面所有的选项",
	["shifa1"] = "X为1且于1个回合结束时执行",
	["shifa2"] = "X为2且于2个回合结束时执行",
	["shifa3"] = "X为3且于3个回合结束时执行",
	["$ov_baonieNum0"] = "%from 获得了 %arg 点 %arg2",
	["$ov_baonieNum1"] = "%from 消耗了 %arg 点 %arg2",
	["ov_baonieNum"] = "暴虐值",
	["$PlaceSpecial0"] = "%from 从 %to 的“%arg”中获得 %arg2 张牌 %card",
	["$PlaceSpecial1"] = "%from 从 %to 的“%arg”中获得 %arg2 张牌",
	["$wangxing"] = "%from“%arg3”选择“%arg”的值为 %arg2",
	["$wangxing0"] = "%from“%arg3”的“%arg2”效果触发，需弃置 %arg 张牌，否则扣减1点体力上限",
	["wangxing0"] = "%dest-妄行：请弃置%src张牌，否则将扣减1点体力上限",
	["wangxing"] = "妄行",
	["$targetsPindian0"] = "%from 为此次%arg2中唯一最大点数 %arg ，%from获得%arg2胜利",
	["$targetsPindian1"] = "此次%arg2中最大点数 %arg 重复，无人获得%arg2胜利",
	["MoveField0"] = "%src：请选择一名角色转移牌",
	["MoveField1"] = "%src：请选择一名角色成为此【%dest】转移的目标",
	["rebelish"] = "叛逆",
	["loyalish"] = "忠诚",
	["dilemma"] = "两难",
	["neutral"] = "未知",
	["DTjudge"] = "开始判定",
	["basic_card"] = "基本牌",
	["trick_card"] = "锦囊牌",
	["equip_card"] = "装备牌",
}

function ListI2C(intlist)
	local cs = sgs.CardList()
	for _, id in sgs.list(intlist) do
		cs:append(sgs.Sanguosha:getCard(id))
	end
	return cs
end
function ListC2I(cardlist)
	local ids = sgs.IntList()
	for _, c in sgs.list(cardlist) do
		ids:append(c:getEffectiveId())
	end
	return ids
end
function getPileSuitNum(Pile, suit)
	local suits = {}
	for _, c in sgs.list(Pile) do
		local s = c:getSuitString()
		if suit then
			if s == suit then
				table.insert(suits, c)
			end
		elseif not table.contains(suits, s) then
			table.insert(suits, s)
		end
	end
	return #suits
end
function MovePlayerCard(player, players, Pile, reason, prompt)
	local room = player:getRoom()
	local totos = sgs.SPlayerList()
	for _, p in sgs.list(players) do
		local can = player:canMove(p, Pile)
		if can then
			totos:append(p)
		end
	end
	totos = room:askForPlayerChosen(player, totos, reason, prompt)
	local id = room:askForCardChosen(player, totos, Pile, reason, false, sgs.Card_MethodMove)
	if id < 0 or not player:canMove(totos, id) then return end
	local card = sgs.Sanguosha:getCard(id)
	local place = room:getCardPlace(id)
	local index = -1
	if place == sgs.Player_PlaceEquip then
		index = card:getRealCard():toEquipCard():location()
	end
	local tos = sgs.SPlayerList()
	for _, p in sgs.qlist(room:getAlivePlayers()) do
		if player:isProhibited(p, card) then
			continue
		end
		if index > -1 then
			if p:getEquip(index) then
				continue
			end
		end
		tos:append(p)
	end
	room:setTag("QiaobianTarget", ToData(totos))
	local to1 = room:askForPlayerChosen(player, tos, reason, prompt)
	local mx = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_TRANSFER, player:objectName(), reason, "")
	if to1 then
		room:moveCardTo(card, totos, to1, place, mx)
	end
	room:removeTag("QiaobianTarget")
end
function Log_message(msg_type, from, to, cid, arg, arg2, arg3, arg4, arg5)
	local room = from and from:getRoom() or to and to:length() > 0 and to:at(0):getRoom()
	local msg = sgs.LogMessage()
	msg.type = msg_type
	msg.from = from or nil
	msg.to = to or sgs.SPlayerList()
	msg.card_str = type(cid) == "userdata" and cid:toString() or cid or "."
	msg.arg = arg or ""
	msg.arg2 = arg2 or ""
	msg.arg3 = arg3 or ""
	msg.arg4 = arg4 or ""
	msg.arg5 = arg5 or ""
	room:sendLog(msg)
end
function BreakCard(player, card)
	card = type(card) == "number" and sgs.Sanguosha:getCard(card) or card
	if card:getEffectiveId() < 0 then
		return
	end
	local toids = sgs.IntList()
	for _, id in sgs.qlist(card:getSubcards()) do
		toids:append(id)
	end
	local room = player:getRoom()
	local msg = sgs.LogMessage()
	msg.type = "$BreakCard"
	msg.from = player
	msg.card_str = table.concat(sgs.QList2Table(toids, "+"))
	room:sendLog(msg)
	for _, id in sgs.qlist(room:getTag("BreakCard"):toIntList()) do
		if room:getCardPlace(id) == sgs.Player_PlaceTable then
			toids:append(id)
		end
	end
	room:setTag("BreakCard", ToData(toids))
	msg = sgs.CardMoveReason(sgs.CardMoveReason_S_MASK_BASIC_REASON, player:objectName(), "BreakCard", "")
	room:moveCardTo(card, nil, sgs.Player_PlaceTable, msg, true)
end
function SearchCard(player, card_names)
	local cs = sgs.CardList()
	local function SearchCardNames(c)
		if type(card_names) == "table" then
			if table.contains(card_names, c:objectName()) or table.contains(card_names, c:getClassName()) then
				return true
			end
		elseif string.find(card_names, c:objectName()) or string.find(card_names, c:getClassName()) then
			return true
		end
	end
	local room = player:getRoom()
	for _, id in sgs.qlist(room:getDiscardPile()) do
		local c = sgs.Sanguosha:getCard(id)
		if SearchCardNames(c) then
			cs:append(c)
		end
	end
	for _, p in sgs.qlist(room:getAlivePlayers()) do
		for _, c in sgs.list(p:getCards("ej")) do
			if SearchCardNames(c) then
				cs:append(c)
			end
		end
	end
	return cs
end
function ThrowEquipArea(self, player, cancel, invoke, n, x)
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local choices = {}
	n = n or 0
	x = x or 4
	for i = n, x do
		if player:hasEquipArea(i) then
			table.insert(choices, "@Equip" .. i .. "lose")
		end
	end
	if #choices > 0 and (not invoke or player:askForSkillInvoke(self)) then
		if cancel then
			table.insert(choices, "cancel")
		end
		choices = player:getRoom():askForChoice(player, self, table.concat(choices, "+"))
		if choices ~= "cancel" then
			choices = tonumber(string.sub(choices, 7, 7))
			player:throwEquipArea(choices)
			return choices
		end
	end
	return -1
end
function ObtainEquipArea(self, player, cancel, invoke, n, x)
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local choices = {}
	n = n or 0
	x = x or 4
	for i = n, x do
		if player:hasEquipArea(i) then
			continue
		end
		table.insert(choices, "@Equip" .. i .. "lose")
	end
	if #choices > 0 and (not invoke or player:askForSkillInvoke(self)) then
		if cancel then
			table.insert(choices, "cancel")
		end
		choices = player:getRoom():askForChoice(player, self, table.concat(choices, "+"))
		if choices ~= "cancel" then
			choices = tonumber(string.sub(choices, 7, 7))
			player:obtainEquipArea(choices)
			return choices
		end
	end
	return -1
end
function GetCardPlace(source, to_select)
	if source:getHandcards():contains(to_select) then
		return 1
	end
	if source:getEquips():contains(to_select) then
		return 2
	end
	if source:getJudgingArea():contains(to_select) then
		return 3
	end
	return -1
end
function PatternsCard(name, islist, derivative)
	local cards = {}
	if type(name) == "table" then
		for _, n in ipairs(name) do
			local c = PatternsCard(n, islist, derivative)
			if type(c) == "table" then
				InsertList(cards, c)
			elseif c then
				return c
			end
		end
		return islist and cards
	elseif name:match(",") then
		for _, n in ipairs(name:split(",")) do
			local c = PatternsCard(n, islist, derivative)
			if type(c) == "table" then
				InsertList(cards, c)
			else
				return c
			end
		end
		return islist and cards
	end
	for _, id in sgs.qlist(sgs.Sanguosha:getRandomCards(derivative == true)) do
		local c = sgs.Sanguosha:getEngineCard(id)
		if c:objectName() == name or c:isKindOf(name) then
			if islist then
				table.insert(cards, c)
			else
				return c
			end
		end
	end
	return islist and cards
end

--- 修正或替換玩家身上的動態標記名稱
--- 
--- **邏輯核心**：
--- 1. **後綴處理**：支援 `_lun`（輪次標記）與 `-`（狀態標記）兩種命名規則。
--- 2. **動態更換**：遍歷玩家標記，尋找與 `mark1` 前綴相同的標記，將其舊標籤替換為包含 `mark2` 的新標籤，同時保持標記數量 `n` 不變。
--- 3. **用途**：例如將「蓄力+等級1」修正為「蓄力+等級2」。
---
---@param player ServerPlayer 
---@param mark1 string 舊標記前綴或範本
---@param mark2 string 要插入的新標籤內容
---@return boolean 是否成功執行
function MarkRevises(player, mark1, mark2)
	local room = player:getRoom()
	if mark1:endsWith("_lun") then
		local mark = mark1:split("_lun")
		local c_m = mark[1] .. "+" .. mark2
		for _, m in ipairs(player:getMarkNames()) do
			local n = player:getMark(m)
			if n < 1 then
				continue
			end
			local to_m = m:split("_lun")
			if m:startsWith(mark[1]) and m:endsWith("_lun") then
				c_m = to_m[1] .. "+" .. mark2
				room:setPlayerMark(player, m, 0)
				room:setPlayerMark(player, c_m .. "_lun", n)
				return true
			end
		end
		room:addPlayerMark(player, c_m .. "_lun")
		return true
	end
	local mark = mark1:split("-")
	local c_m = mark[1] .. "+" .. mark2
	for _, m in ipairs(player:getMarkNames()) do
		local n = player:getMark(m)
		if n < 1 then
			continue
		end
		local to_m = m:split("-")
		if m:startsWith(mark[1]) and (#mark < 2 or to_m[#to_m] == mark[#mark]) then
			c_m = to_m[1] .. "+" .. mark2
			if #mark > 1 then
				c_m = c_m .. "-" .. mark[#mark]
			end
			room:setPlayerMark(player, m, 0)
			room:setPlayerMark(player, c_m, n)
			return true
		end
	end
	if #mark > 1 then
		c_m = c_m .. "-" .. mark[#mark]
	end
	room:addPlayerMark(player, c_m)
	return true
end

--- 在兩名玩家之間轉移指定數量的標記
--- 
--- **處理細節**：
--- - **自動限額**：轉移數量 `n` 不會超過玩家持有的總數。
--- - **日誌優化**：自動處理包含 `&`（私有）或 `+`（複合）符號的標記名，使日誌顯示更美觀。
---
---@param player ServerPlayer 轉出者
---@param target ServerPlayer 轉入者
---@param name string 標記名稱
---@param n? integer 轉移數量（預設為 1）
function TransferMark(player, target, name, n)
	n = math.min(n or 1, player:getMark(name))
	if n < 1 then
		return
	end
	local log = sgs.LogMessage()
	log.type = "$TransferMark"
	log.from = player
	log.to:append(target)
	log.arg = name
	if name:match("&") then
		log.arg = string.gsub(name, "&", "")
	end
	if log.arg:match("+") then
		log.arg = log.arg:split("+")[1]
	end
	log.arg2 = n
	local room = player:getRoom()
	room:sendLog(log)
	room:removePlayerMark(player, name, n)
	room:addPlayerMark(target, name, n)
end

--- 執行「武將牌堆」與「手牌」的精準交換
--- 
--- **視覺邏輯**：
--- 1. 使用 `S_REASON_PREVIEW` 偽移動：讓牌堆牌暫時在 UI 上呈現為玩家手牌（僅自己可見）。
--- 2. 呼叫 `askForExchange` 進行選擇。
--- 3. 結算：選中的手牌進入武將牌堆，選中的牌堆牌真正進入手牌（獲得）。
---
---@param self any 技能對象或名稱
---@param player ServerPlayer 操作玩家
---@param name string 武將牌堆名稱 (如 "field")
---@param n integer 交換的張數
---@param can_equipped? boolean 是否包含裝備區（預設 false）
---@param will? boolean 是否可少於 n 張（預設 false）
---@param compulsory? boolean 是否強制發動
function ExchangePileCard(self, player, name, n, can_equipped, will, compulsory)
	local can_equipped, compulsory = can_equipped or false, compulsory or false
	if can_equipped and player:getCardCount() < 1 or player:getHandcardNum() < 1 then
		return
	end
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local room = player:getRoom()
	if compulsory or player:askForSkillInvoke("Exchange", sgs.QVariant("Exchange:" .. self .. ":" .. name), false) then
		local cids = player:getPile(name)
		local c, ids = dummyCard(), sgs.IntList()
		local guojia = sgs.SPlayerList()
		guojia:append(player)
		local reason = sgs.CardMoveReason_S_REASON_PREVIEW
		local move = sgs.CardsMoveStruct(cids, player, player, sgs.Player_PlaceSpecial, sgs.Player_PlaceHand, sgs.CardMoveReason(reason, player:objectName(), self, nil))
		local moves = sgs.CardsMoveList()
		moves:append(move)
		room:notifyMoveCards(true, moves, false, guojia)
		room:notifyMoveCards(false, moves, false, guojia)
		local x = n
		if will then
			x = 1
		end
		local ns = room:askForExchange(player, self, n, x, can_equipped, "Exchange0:" .. name, compulsory)
		move = sgs.CardsMoveStruct(cids, player, nil, sgs.Player_PlaceHand, sgs.Player_PlaceTable, sgs.CardMoveReason(reason, player:objectName(), self, nil))
		moves = sgs.CardsMoveList()
		moves:append(move)
		room:notifyMoveCards(true, moves, false, guojia)
		room:notifyMoveCards(false, moves, false, guojia)
		if ns and ns:subcardsLength() > 0 then
			ids = dummyCard()
			for i, id in sgs.list(ns:getSubcards()) do
				if cids:contains(id) then
					continue
				end
				ids:addSubcard(id)
			end
			for i, id in sgs.qlist(cids) do
				if ns:getSubcards():contains(id) then
					continue
				end
				c:addSubcard(id)
			end
			player:addToPile(name, ids)
			room:obtainCard(player, c, self)
		end
	end
end

--- 執行「特定卡牌集」的預覽並選擇
--- 
--- **用途**：讓玩家查看一組牌（如底牌、他人手牌、判定牌），並決定棄置或交換。
---@param self any 技能名稱
---@param player ServerPlayer
---@param cards sgs.IntList 待預覽的卡牌 ID 列表
---@param x integer 最小選擇張數
---@param n integer 最大選擇張數
---@param optional? boolean 是否可跳過（預設 false）
---@param prompt? string 提示語
---@param throw? boolean 是否為棄置（true 呼叫 askForDiscard；false 呼叫 askForExchange）
---@return Card|nil 返回選中的虛擬卡牌物件
function PreviewCards(self, player, cards, x, n, optional, prompt, throw)
	if cards:length() < 1 then
		return
	end
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local room, optional = player:getRoom(), optional or false
	local guojia = sgs.SPlayerList()
	guojia:append(player)
	local prompt = prompt or self
	local reason = sgs.CardMoveReason_S_REASON_PREVIEW
	local owner, place = room:getCardOwner(cards:at(0)), room:getCardPlace(cards:at(0))
	local move = sgs.CardsMoveStruct(cards, owner, player, place, sgs.Player_PlaceHand, sgs.CardMoveReason(reason, player:objectName(), self, nil))
	local moves = sgs.CardsMoveList()
	moves:append(move)
	room:notifyMoveCards(true, moves, false, guojia)
	room:notifyMoveCards(false, moves, false, guojia)
	local ns = table.concat(sgs.QList2Table(cards), ",")
	player:setTag("PreviewCards", ToData(ns))
	if throw then
		ns = room:askForDiscard(player, self, x, n, true, optional, prompt, ns, self)
	else
		ns = room:askForExchange(player, self, x, n, true, prompt, optional, ns)
	end
	player:removeTag("PreviewCards")
	move = sgs.CardsMoveStruct(cards, player, nil, sgs.Player_PlaceHand, sgs.Player_PlaceTable, sgs.CardMoveReason(reason, player:objectName(), self, nil))
	moves = sgs.CardsMoveList()
	moves:append(move)
	room:notifyMoveCards(true, moves, false, guojia)
	room:notifyMoveCards(false, moves, false, guojia)
	return ns and ns:subcardsLength() > 0 and ns
end
function CanToCard(card, from, to, tos)
	local plist = sgs.PlayerList()
	for _, p in sgs.list(tos or {}) do
		plist:append(p)
	end
	return card:targetFilter(plist, to, from)
end
function CardVisible(player, id, special)
	if type(id) ~= "number" then
		id = id:getEffectiveId()
	end
	local place = player:getRoom():getCardPlace(id)
	if place == sgs.Player_PlaceEquip or place == sgs.Player_PlaceJudge or place == sgs.Player_PlaceTable or place == sgs.Player_DiscardPile or place == sgs.Player_PlaceDelayedTrick then
		return true
	elseif special and place == sgs.Player_PlaceSpecial then
		place = player:getRoom():getCardOwner(id)
		return place:pileOpen(place:getPileName(id), player:objectName())
	end
end
--- 移除（拋棄）玩家指定區域的所有卡牌
--- 
--- **區域編號 n**：
--- 1. **手牌區**：拋棄所有手牌，並設定 `ThrowArea_1` 標記與 `@Handlose` 視覺標記。
--- 2. **判定區**：拋棄所有判定牌。
--- 3. **裝備區**：拋棄所有裝備牌。
---
---@param player ServerPlayer 目標玩家
---@param n integer 區域編號 (1:手牌, 2:判定, 3:裝備)
---@return boolean 是否成功執行
function ThrowArea(player, n)
	if n == 1 then
		local room = player:getRoom()
		local log = sgs.LogMessage()
		log.type = "#ThrowArea"
		log.from = player
		log.arg = "hand_area"
		room:sendLog(log)
		log = dummyCard()
		log:addSubcards(player:handCards())
		room:throwCard(log, nil)
		player:setTag("ThrowArea_" .. n, sgs.QVariant(true))
		room:setPlayerMark(player, "@Handlose", 1)
		return true
	elseif n == 2 then
		player:throwJudgeArea()
		return true
	elseif n == 3 then
		player:throwEquipArea()
		return true
	end
end
--- 恢復（啟用）玩家指定區域（主要用於清除移除標記）
--- 
--- **邏輯特點**：
--- - 對於手牌區 (n=1)，此函數會清除移除標記，代表該區域「恢復正常」。
--- - 對於判定區與裝備區，調用底層的 `obtain` 系列函數。
---
---@param player ServerPlayer 目標玩家
---@param n integer 區域編號 (1:手牌, 2:判定, 3:裝備)
---@return boolean 是否成功執行
function ObtainArea(player, n)
	if n == 1 then
		local room = player:getRoom()
		local log = sgs.LogMessage()
		log.type = "#ObtainArea"
		log.from = player
		log.arg = "hand_area"
		room:sendLog(log)
		player:setTag("ThrowArea_" .. n, sgs.QVariant(false))
		room:setPlayerMark(player, "@Handlose", 0)
		return true
	elseif n == 2 then
		player:obtainJudgeArea()
		return true
	elseif n == 3 then
		player:obtainEquipArea()
		return true
	end
end
function GetStringLength(inputstr)
	local i, n = 1, 0
	while type(inputstr) == "string" and #inputstr > 0 do
		local count = 1
		local cur = string.byte(inputstr, i)
		if cur > 239 then
			count = 4 -- 4字节字符
		elseif cur > 223 then
			count = 3 -- 汉字
		elseif cur > 128 then
			count = 2 -- 双字节字符
		else
			count = 1
		end -- 单字节字符
		i = i + count
		n = n + 1
		if i > #inputstr then
			break
		end
	end
	return n
end

function string:stringLength()
	return GetStringLength(self)
end

--- 執行「整肅」任務選擇流程
--- 
--- **任務類型**：
--- 1. **擂進 (zhengsu1)**：出牌階段使用至少 3 張牌，點數嚴格遞增。
--- 2. **變陣 (zhengsu2)**：出牌階段使用至少 2 張牌，花色相同。
--- 3. **鳴止 (zhengsu3)**：棄牌階段棄置至少 2 張牌，花色均不同。
--- 
--- **函數邏輯**：
--- - 自動過濾掉該玩家在本回合（或特定標記下）已選擇過的任務。
--- - 透過 `askForChoice` 讓玩家進行三選一。
--- - 設定 `Tag` 記錄任務進度，並顯示視覺標記 `&zhengsu+-+zhengsuX`。
---
---@param player ServerPlayer 發動整肅的角色
---@return integer task_id 返回選擇的任務編號 (1, 2, 3)，若無可選則返回 -1
function ZhengsuChoice(player)
	local choices = {}
	for i = 1, 3 do
		if player:getTag("zhengsu" .. i):toBool() then
			continue
		end
		table.insert(choices, "zhengsu" .. i)
	end
	if #choices < 1 then
		return -1
	end
	local room = player:getRoom()
	choices = room:askForChoice(player, "zhengsu", table.concat(choices, "+"))
	Log_message("$zhengsu", player, nil, nil, "zhengsu", choices)
	player:setTag(choices, ToData(true))
	room:setPlayerMark(player, "&zhengsu+-+" .. choices, 1)
	return tonumber(string.sub(choices, 8, 8))
end

--- 設置並初始化一個「施法」技能的狀態
--- 
--- **機制規則**：
--- 1. **發動選擇**：詢問玩家選擇 1-3 之間的數字 $X$（代表延遲的回合數）。
--- 2. **狀態初始化**：
---    - `x`：初始設定的延遲值（固定）。
---    - `m`：當前的倒數計時器（會隨著回合遞減）。
--- 3. **全局存儲**：將施法數據存入 `sgs.shifa_skills` 列表中。
--- 4. **視覺標記**：設置 `&技能名+-+shifa` 標記，顯示當前的剩餘回合數。
---
---@param self any 技能對象或名稱
---@param player ServerPlayer 發動施法的玩家
---@param x? integer|string (可選) 初始數值。若為 nil，則通過 askForChoice 詢問。
---@return table shifa 包含 {name, x, m, playerId} 的數據表
function SetShifa(self, player, x)
	local room = player:getRoom()
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	if type(x) ~= "number" then
		x = room:askForChoice(player, "shifa", "shifa1+shifa2+shifa3")
	end
	if x == "shifa1" then
		x = 1
	elseif x == "shifa2" then
		x = 2
	elseif x == "shifa3" then
		x = 3
	end
	for t, m in ipairs(sgs.shifa_skills) do
		if m.name == self and m.playerId == player:objectName() then
			table.remove(sgs.shifa_skills, t)
		end
	end
	local shifa = { name = self, x = x, m = x, playerId = player:objectName() }
	table.insert(sgs.shifa_skills, shifa)
	room:setPlayerMark(player, "&" .. self .. "+-+shifa", x)
	Log_message("$shifa", player, nil, nil, "shifa", x, self)
	return shifa
end
sgs.ZhinangClassName = { "ExNihilo", "Dismantlement", "Nullification", "Qizhengxiangsheng", "Mantianguohai", "Tiaojiyanmei", "Binglinchengxia" }

--- 調整玩家的「暴虐值」數量
--- 
--- **機制規則**：
--- 1. **獲取 (n > 0)**：增加暴虐值，上限固定為 5。若已達上限則不再增加。
--- 2. **消耗 (n < 0)**：減少暴虐值，下限為 0。
--- 3. **數據同步**：
---    - `Tag "ov_baonieNum"`：用於邏輯運算與持久化存儲。
---    - `Mark "@ov_baonieNum"`：用於 UI 介面顯示（帶有 @ 符號的標記通常顯示在頭像旁）。
---@param target ServerPlayer 目標玩家
---@param n integer 調整數額（正數為獲得，負數為消耗）
function GainOvBaonieNum(target, n)
	n = tonumber(n)
	if n > 0 then
		local x = math.min(n, 5 - target:getTag("ov_baonieNum"):toInt())
		if x < 1 then
			return
		end
		local m = target:getTag("ov_baonieNum"):toInt() + x
		target:setTag("ov_baonieNum", ToData(m))
		Log_message("$ov_baonieNum0", target, nil, nil, x, "ov_baonieNum")
		target:getRoom():setPlayerMark(target, "@ov_baonieNum", m)
	elseif n < 0 then
		local x = math.min(-n, target:getTag("ov_baonieNum"):toInt())
		if x < 1 then
			return
		end
		local m = target:getTag("ov_baonieNum"):toInt() - x
		target:setTag("ov_baonieNum", ToData(m))
		Log_message("$ov_baonieNum1", target, nil, nil, x, "ov_baonieNum")
		target:getRoom():setPlayerMark(target, "@ov_baonieNum", m)
	end
end

--- 設置並存儲技能的「妄行」數值 (X)
--- 
--- **機制描述**：
--- 1. **數值選擇**：若未傳入 `x`，則彈出介面讓玩家在 1-4 之間選擇。
--- 2. **狀態持久化**：
---    - 將數值存入全域表 `sgs.wangxing_skills`，並關聯技能名與玩家 ID。
---    - 同時在玩家身上設置一個帶有技能名的特殊標記 (`&...-Clear`) 以便 UI 顯示。
--- 3. **日誌記錄**：發送特定日誌 `$wangxing` 通知全場玩家該技能的 $X$ 取值。
---
---@param self any 技能對象或名稱
---@param player ServerPlayer 發動技能的角色
---@param x? integer (可選) 妄行數值。若為 nil，則詢問玩家。
---@return table wangxing 包含技能名、數值與玩家 ID 的數據表
function SetWangxing(self, player, x)
	local room = player:getRoom()
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	if type(x) ~= "number" then
		x = tonumber(room:askForChoice(player, "wangxing", "1+2+3+4"))
	end
	for t, m in ipairs(sgs.wangxing_skills) do
		if m.name == self and m.playerId == player:objectName() then
			table.remove(sgs.wangxing_skills, t)
		end
	end
	local wangxing = { name = self, x = x, playerId = player:objectName() }
	table.insert(sgs.wangxing_skills, wangxing)
	room:setPlayerMark(player, "&" .. self .. "+-+wangxing-Clear", x)
	Log_message("$wangxing", player, nil, nil, "wangxing", x, self)
	return wangxing
end
--- 執行「多人拼點」邏輯
--- 
--- **判定規則**：
--- 1. **選牌階段**：發起者出一張牌，所有目標各出一張牌。
--- 2. **點數校驗**：觸發 `PindianVerifying` 事件（允許技能改點）。
--- 3. **勝負判定**：
---    - 找出全場最高點數。
---    - 若最高點數由**多人同時打出**（平局），則全場無贏家。
---    - 若最高點數**唯一**，則該點數打出者為 `success_owner`。
--- 4. **事件觸發**：對每一名參與者觸發標準 `Pindian` 事件。
---
---@param self any 技能對象或名稱
---@param player ServerPlayer 發起者
---@param targets ServerPlayer[] | sgs.SPlayerList 目標列表
---@return table pd_ 返回自定義拼點結果表：
--- - `success_owner`: 最終贏家（ServerPlayer 或 nil）
--- - `from_number`: 發起者點數
--- - `to_card`: 所有目標出的牌 (CardList)
--- - `to_number`: 所有目標的點數 (IntList)
function targetsPindian(self, player, targets)
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local log = sgs.LogMessage()
	local to_names = {}
	for _, to in sgs.list(targets) do
		table.insert(to_names, to:objectName())
		log.to:append(to)
	end
	if log.to:isEmpty() then
		return {}
	end
	log.type = "#Pindian"
	log.from = player
	local room = player:getRoom()
	room:sendLog(log)
	player:setTag("targetsPindian_" .. self, ToData(table.concat(to_names, "+")))
	local pd = sgs.PindianStruct()
	pd.from = player
	pd.reason = self
	pd.success = true
	local pd_to_card = {}
	local data = sgs.QVariant()
	for _, t in sgs.qlist(log.to) do
		pd.to = t
		pd.to_card = nil
		data:setValue(pd)
		room:getThread():trigger(sgs.AskforPindianCard, room, player, data)
		-- toPindian() 回傳不 OWN 的 userdata；不得重新賦值 pd（原 OWN userdata
		-- 失去引用會被 Lua GC delete，使 QVariant 內指標懸垂 → objectName AV）
		local pd_ = data:toPindian()
		pd.to_card = pd_.to_card
		pd.from_card = pd_.from_card
		pd_to_card[t:objectName()] = pd.to_card
	end
	local pd_to_number = {}
	local moves = sgs.CardsMoveList()
	for _, t in sgs.qlist(log.to) do
		if not pd_to_card[t:objectName()] and not pd.from_card then
			local cs = room:askForPindianRace(player, t, self)
			if cs:length() < 2 then
				continue
			end
			pd.from_card = cs:first()
			pd_to_card[t:objectName()] = cs:last()
		elseif not pd.from_card then
			pd.from_card = room:askForPindian(player, player, self)
		elseif not pd_to_card[t:objectName()] then
			pd_to_card[t:objectName()] = room:askForPindian(t, player, self)
		end
		if pd_to_card[t:objectName()] then
			pd_to_number[t:objectName()] = pd_to_card[t:objectName()]:getNumber()
			local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PINDIAN, pd.from:objectName(), t:objectName(), pd.reason, "")
			moves:append(sgs.CardsMoveStruct(pd_to_card[t:objectName()]:getEffectiveId(), nil, sgs.Player_PlaceTable, reason))
		end
	end
	if pd.from_card then
		pd.from_number = pd.from_card:getNumber()
		local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PINDIAN, pd.from:objectName(), pd.reason, "")
		moves:append(sgs.CardsMoveStruct(pd.from_card:getEffectiveId(), nil, sgs.Player_PlaceTable, reason))
	end
	if moves:length() < 2 then
		return {}
	end
	room:moveCardsAtomic(moves, true)
	log.type = "$PindianResult"
	log.from = pd.from
	log.card_str = pd.from_card:toString()
	room:sendLog(log)
	for _, t in sgs.qlist(log.to) do
		if pd_to_card[t:objectName()] then
			log.from = t
			log.card_str = pd_to_card[t:objectName()]:toString()
			room:sendLog(log)
		end
	end
	local numbers = {}
	for _, t in sgs.qlist(log.to) do
		pd.to_card = pd_to_card[t:objectName()]
		if not pd.to_card then
			continue
		end
		pd.to_number = pd_to_number[t:objectName()]
		pd.to = t
		data:setValue(pd)
		room:getThread():trigger(sgs.PindianVerifying, room, player, data)
		local pd_ = data:toPindian()
		pd.to_number = pd_.to_number
		pd.from_number = pd_.from_number
		pd_to_number[t:objectName()] = pd.to_number
		table.insert(numbers, pd.to_number)
		if t ~= log.to:last() then
			pd.from_number = pd.from_card:getNumber()
		else
			table.insert(numbers, pd.from_number)
		end
	end
	local maxNumbers = function(a, b)
		return a > b
	end
	table.sort(numbers, maxNumbers)
	local pd_ = {}
	pd_.from = pd.from
	pd_.reason = pd.reason
	pd_.from_card = pd.from_card
	pd_.from_number = pd.from_number
	pd_.to = sgs.SPlayerList()
	pd_.to_number = sgs.IntList()
	pd_.to_card = sgs.CardList()
	if numbers[1] == numbers[2] then
		pd_.success_owner = nil
		room:setEmotion(player, "no-success")
	elseif numbers[1] == pd.from_number then
		pd_.success_owner = player
		room:setEmotion(player, "success")
	end
	pd_.success = player == pd_.success_owner
	pd.success = pd_.success
	for _, t in sgs.qlist(log.to) do
		if pd_to_card[t:objectName()] then
			if numbers[1] ~= numbers[2] and pd_to_number[t:objectName()] == numbers[1] then
				room:setEmotion(t, "success")
				pd_.success_owner = t
			else
				room:setEmotion(t, "no-success")
			end
			pd_.to:append(t)
			pd_.to_number:append(pd_to_number[t:objectName()])
			pd_.to_card:append(pd_to_card[t:objectName()])
		end
	end
	room:getThread():delay()
	log.arg = numbers[1]
	log.arg2 = "pindian"
	if pd_.success_owner then
		log.type = "$targetsPindian0"
		log.from = pd_.success_owner
	else
		log.type = "$targetsPindian1"
	end
	room:sendLog(log)
	for _, t in sgs.qlist(log.to) do
		pd.to_card = pd_to_card[t:objectName()]
		if not pd.to_card then
			continue
		end
		pd.to_number = pd_to_number[t:objectName()]
		pd.to = t
		data:setValue(pd)
		room:getThread():trigger(sgs.Pindian, room, player, data)
	end
	moves = sgs.CardsMoveList()
	if pd.from_card and room:getCardPlace(pd.from_card:getEffectiveId()) == sgs.Player_PlaceTable then
		local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PINDIAN, pd.from:objectName(), pd.reason, "")
		moves:append(sgs.CardsMoveStruct(pd.from_card:getEffectiveId(), nil, sgs.Player_DiscardPile, reason))
	end
	for _, t in sgs.qlist(log.to) do
		local c = pd_to_card[t:objectName()]
		if not c or room:getCardPlace(c:getEffectiveId()) ~= sgs.Player_PlaceTable then
			continue
		end
		local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PINDIAN, pd.from:objectName(), t:objectName(), pd.reason, "")
		moves:append(sgs.CardsMoveStruct(c:getEffectiveId(), nil, sgs.Player_DiscardPile, reason))
	end
	room:moveCardsAtomic(moves, true)
	player:removeTag("targetsPindian_" .. self)
	room:getThread():delay()
	return pd_
end

--- 為指定目標「安裝」裝備（支援自動替換）
--- 
--- **邏輯特點**：
--- 1. **自動檢索**：支援傳入 ID 或 Card 物件。
--- 2. **欄位檢索**：自動獲取裝備對應的槽位 (Location)。
--- 3. **原子化移動**：若目標槽位已有裝備，則在同一原子操作中執行「棄置舊裝備」與「移入新裝備」。
---
---@param eid integer|Card 要安裝的裝備 ID 或物件
---@param player ServerPlayer 操作發起者
---@param self any 關聯技能物件或名稱
---@param to? ServerPlayer 安裝目標（預設為 player）
---@return boolean 是否安裝成功
function InstallEquip(eid, player, self, to)
	local e = eid
	if type(eid) ~= "number" then
		eid = eid:getEffectiveId()
	else
		e = sgs.Sanguosha:getCard(eid)
	end
	if e:getTypeId() ~= 3 then
		return
	end
	local n = e:getRealCard():toEquipCard():location()
	to = to or player
	if not to:hasEquipArea(n) then
		return
	end
	local ton = to ~= player and to:objectName() or ""
	self = type(self) == "string" and self or self and self:objectName() or ""
	local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PUT, player:objectName(), ton, self, "")
	local move1 = sgs.CardsMoveStruct(eid, to, sgs.Player_PlaceEquip, reason)
	e = to:getEquip(n)
	local moves = sgs.CardsMoveList()
	if e and e:getEffectiveId() ~= eid then
		reason.m_reason = sgs.CardMoveReason_S_REASON_CHANGE_EQUIP
		moves:append(sgs.CardsMoveStruct(e:getEffectiveId(), nil, sgs.Player_DiscardPile, reason))
	end
	moves:append(move1)
	player:getRoom():moveCardsAtomic(moves, true)
	return true
end

--- 執行場上卡牌（裝備/判定牌）的移動流程（互動版）
--- 
--- **流程描述**：
--- 1. **選取來源**：詢問操作者從誰身上移動牌。
--- 2. **過濾卡牌**：根據 `flags` (ej) 自動排除目標無法獲得的牌（例如目標已有同名判定牌或裝備欄已滿）。
--- 3. **選取目標**：詢問將牌移動給誰。
--- 4. **執行移動**：使用 `S_REASON_TRANSFER` 理由執行卡牌轉移。
---
---@param self any 技能對象或名稱
---@param player ServerPlayer 當前操作者
---@param flags? string 移動範圍（預設 "ej" 代表裝備與判定牌）
---@param froms? sgs.PlayerList 可選來源列表
---@param tos? sgs.PlayerList 可選目標列表
---@return table|nil mfc 包含移動資訊的 Table (reason, owner, flags, from, to, card, to_place)
function MoveFieldCard(self, player, flags, froms, tos)
	local room = player:getRoom()
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local mfc = { reason = self, owner = player }
	mfc.flags = flags or "ej"
	froms = froms or sgs.SPlayerList()
	if froms:isEmpty() then
		for i, p in sgs.qlist(room:getAlivePlayers()) do
			if player:canMove(p, mfc.flags) then
				froms:append(p)
			end
		end
	end
	if froms:isEmpty() then
		return
	end
	mfc.from = room:askForPlayerChosen(player, froms, self .. "_from", "MoveField0:" .. self)
	room:doAnimate(1, player:objectName(), mfc.from:objectName())
	local noids = sgs.IntList()
	tos = tos or room:getAlivePlayers()
	for _, c in sgs.qlist(mfc.from:getCards(mfc.flags)) do
		local has = true
		for _, p in sgs.list(tos) do
			if player:isProhibited(p, c) then
				continue
			end
			if c:getTypeId() == 3 then
				if p:getEquip(c:getRealCard():toEquipCard():location()) then
					continue
				end
			end
			has = false
		end
		if has or not player:canMove(mfc.from, c:getEffectiveId()) then
			noids:append(c:getEffectiveId())
		end
	end
	noids = room:askForCardChosen(player, mfc.from, mfc.flags, self, false, sgs.Card_MethodMove, noids)
	if noids < 0 or not player:canMove(mfc.from, noids) then
		return
	end
	mfc.to_place = room:getCardPlace(noids)
	mfc.card = sgs.Sanguosha:getCard(noids)
	local canTos = sgs.SPlayerList()
	for _, p in sgs.list(tos) do
		if player:isProhibited(p, mfc.card) then
			continue
		end
		if mfc.to_place == sgs.Player_PlaceEquip then
			if p:getEquip(mfc.card:getRealCard():toEquipCard():location()) then
				continue
			end
		end
		canTos:append(p)
	end
	mfc.to = room:askForPlayerChosen(player, canTos, self .. "_to", "MoveField1:" .. self .. ":" .. mfc.card:objectName())
	room:doAnimate(1, player:objectName(), mfc.to:objectName())
	canTos = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_TRANSFER, player:objectName(), mfc.from:objectName(), self, "")
	room:moveCardTo(mfc.card, mfc.from, mfc.to, mfc.to_place, canTos)
	return mfc
end
function InsertList(list1, list2)
	if type(list1) == "table" then
		for _, l in sgs.list(list2) do
			table.insert(list1, l)
		end
	else
		for _, l in sgs.list(list2) do
			list1:append(l)
		end
	end
	return list1
end
function string:contains(substr)
	return string.find(self, substr) ~= nil
end

--- 發起一個「延時拼點」
--- 
--- **機制描述**：
--- 1. 雙方選牌後，牌會移動到 `PlaceTable` 並進入 `delayedPingdians` 標記列表。
--- 2. 此時不發送結果日誌，不執行 `Pindian` 事件觸發。
--- 3. 牌將扣置於場上，直到呼叫 `verifyPindian`。
---
---@param self any 技能對象或技能名稱
---@param player ServerPlayer 發起者
---@param target ServerPlayer 目標
---@param from_card? Card (可選) 發起者指定的拼點牌
---@return sgs.PindianStruct pd 拼點結構體（包含初步數據）
function delayedPingdian(self, player, target, from_card)
	if self and type(self) ~= "string" then
		self = self:objectName()
	end
	local log = sgs.LogMessage()
	log.type = "#Pindian"
	log.from = player
	log.to:append(target)
	local room = player:getRoom()
	room:sendLog(log)
	local pd = sgs.PindianStruct()
	pd.from = player
	pd.from_card = from_card
	pd.reason = self
	pd.to = target
	pd.to_card = nil
	local data = sgs.QVariant()
	data:setValue(pd)
	if pd.from_card == nil then
		room:getThread():trigger(sgs.AskforPindianCard, room, player, data)
		local pd_ = data:toPindian()
		pd.to_card = pd_.to_card
		pd.from_card = pd_.from_card
	end
	if not pd.to_card and not pd.from_card then
		local cs = room:askForPindianRace(player, pd.to, self)
		if cs:length() < 2 then
			return
		end
		pd.from_card = cs:first()
		pd.to_card = cs:last()
	elseif not pd.from_card then
		pd.from_card = room:askForPindian(player, player, self)
	elseif not pd.to_card then
		pd.to_card = room:askForPindian(pd.to, player, self)
	end
	local moves = sgs.CardsMoveList()
	local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PINDIAN, pd.from:objectName(), pd.to:objectName(), pd.reason, "")
	if pd.to_card then
		pd.to_number = pd.to_card:getNumber()
		moves:append(sgs.CardsMoveStruct(pd.to_card:getEffectiveId(), nil, sgs.Player_PlaceTable, reason))
	end
	if pd.from_card then
		pd.from_number = pd.from_card:getNumber()
		moves:append(sgs.CardsMoveStruct(pd.from_card:getEffectiveId(), nil, sgs.Player_PlaceTable, reason))
	end
	if moves:length() < 2 then
		return
	end
	pd.success = pd.from_number > pd.to_number
	room:moveCardsAtomic(moves, false)
	local dpr = { "delayedPingdians", pd.from:objectName(), pd.from_card:toString(), pd.to:objectName(), pd.to_card:toString(), pd.reason }
	local pds = room:getTag("delayedPingdian"):toString():split("+")
	table.insert(pds, table.concat(dpr, ":"))
	room:setTag("delayedPingdians", ToData(table.concat(pds, "+")))
	room:setTag(pds[#pds], data)
	room:getThread():delay()
	return pd
end

--- 核對並結算「延時拼點」的結果
--- 
--- **機制描述**：
--- 1. 從 Tag 中移除該拼點記錄。
--- 2. 公佈雙方點數，發送 `#PindianSuccess` 或 `#PindianFailure` 日誌。
--- 3. 觸發標準 `sgs.Pindian` 事件，執行後續獎懲邏輯。
--- 4. 將場上的拼點牌移入棄牌堆。
---
---@param pd sgs.PindianStruct 待核對的拼點結構體
---@return sgs.PindianStruct pd 最終結算後的結構體
function verifyPindian(pd)
	if pd == nil then
		return
	end
	local room = pd.from:getRoom()
	local dpr = { "delayedPingdian", pd.from:objectName(), pd.from_card:toString(), pd.to:objectName(), pd.to_card:toString(), pd.reason }
	local pds = room:getTag("delayedPingdians"):toString():split("+")
	table.removeOne(pds, table.concat(dpr, ":"))
	room:setTag("delayedPingdians", ToData(table.concat(pds, "+")))
	local log = sgs.LogMessage()
	log.type = "$PindianResult"
	log.from = pd.from
	log.card_str = pd.from_card:toString()
	room:sendLog(log)
	log.from = pd.to
	log.card_str = pd.to_card:toString()
	room:sendLog(log)
	local data = sgs.QVariant()
	data:setValue(pd)
	room:getThread():trigger(sgs.PindianVerifying, room, pd.from, data)
	local pd_ = data:toPindian()
	pd.from_number = pd_.from_number
	pd.to_number = pd_.to_number
	pd.success = pd.from_number > pd.to_number--[[
	if pd.success then room:setEmotion(pd.from,"success")
	else room:setEmotion(pd.from,"no-success") end
	if pd.to_number>pd.from_number then room:setEmotion(pd.to,"success")
	else room:setEmotion(pd.to,"no-success") end]]
	local jsonLog = {
		16,
		pd.from:objectName(),
		pd.from_card:getEffectiveId(),
		pd.to:objectName(),
		pd.to_card:getEffectiveId(),
		pd.success,
		pd.reason,
	}
	room:doBroadcastNotify(sgs.CommandType.S_COMMAND_LOG_EVENT, json.encode(jsonLog))
	log.from = pd.from
	log.to:append(pd.to)
	log.type = pd.success and "#PindianSuccess" or "#PindianFailure"
	room:sendLog(log)
	room:getThread():delay()
	data:setValue(pd)
	room:getThread():trigger(sgs.Pindian, room, pd.from, data)
	local moves = sgs.CardsMoveList()
	local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PINDIAN, pd.from:objectName(), pd.to:objectName(), pd.reason, "")
	if pd.from_card and room:getCardPlace(pd.from_card:getEffectiveId()) == sgs.Player_PlaceTable then
		moves:append(sgs.CardsMoveStruct(pd.from_card:getEffectiveId(), nil, sgs.Player_DiscardPile, reason))
	end
	if pd.to_card and room:getCardPlace(pd.to_card:getEffectiveId()) == sgs.Player_PlaceTable then
		moves:append(sgs.CardsMoveStruct(pd.to_card:getEffectiveId(), nil, sgs.Player_DiscardPile, reason))
	end
	room:moveCardsAtomic(moves, true)
	data = sgs.QVariant("pindian:" .. pd.reason .. ":" .. pd.from:objectName() .. ":" .. pd.from_card:getEffectiveId() .. ":" .. pd.to:objectName() .. ":" .. pd.to_card:getEffectiveId())
	room:getThread():trigger(sgs.ChoiceMade, room, pd.from, data)
	return pd
end

function SPlayerList(...)
	local aps = sgs.SPlayerList()
	for _, p in ipairs({ ... }) do
		aps:append(p)
	end
	return aps
end
function MoveList(...)
	local mps = sgs.CardsMoveList()
	for _, m in ipairs({ ... }) do
		mps:append(m)
	end
	return mps
end
function IntList(...)
	local ips = sgs.IntList()
	for _, id in ipairs({ ... }) do
		ips:append(id)
	end
	return ips
end

function GetZhizheEquipObjectNameByArea(area)
	if area == sgs.EquipCard_WeaponLocation or area == 0 then
		return "_zhizhe_weapon"
	end
	if area == sgs.EquipCard_ArmorLocation or area == 1 then
		return "_zhizhe_armor"
	end
	if area == sgs.EquipCard_DefensiveHorseLocation or area == 2 then
		return "_zhizhe_defensivehorse"
	end
	if area == sgs.EquipCard_OffensiveHorseLocation or area == 3 then
		return "_zhizhe_offensivehorse"
	end
	if area == sgs.EquipCard_TreasureLocation or area == 4 then
		return "_zhizhe_treasure"
	end
	return nil
end

function SafeTurnHandCardToEquip(room, player, card_id, equip_name, skill_name)
	if not room or not player or type(card_id) ~= "number" or type(equip_name) ~= "string" then
		return false
	end
	if room:getCardPlace(card_id) ~= sgs.Player_PlaceHand then
		return false
	end

	local source_card = sgs.Sanguosha:getCard(card_id)
	if not source_card then
		return false
	end
	local equip = sgs.Sanguosha:cloneCard(equip_name, source_card:getSuit(), source_card:getNumber())
	if not equip or not equip:isKindOf("EquipCard") then
		return false
	end

	local location = equip:getRealCard():toEquipCard():location()
	if not player:hasEquipArea(location) then
		return false
	end

	local wrapped = sgs.Sanguosha:getWrappedCard(card_id)
	if not wrapped then
		return false
	end
	wrapped:takeOver(equip)
	room:notifyUpdateCard(player, card_id, wrapped)

	local moves = sgs.CardsMoveList()
	local old_equip = player:getEquip(location)
	if old_equip then
		moves:append(
			sgs.CardsMoveStruct(
				old_equip:getEffectiveId(),
				nil,
				sgs.Player_DiscardPile,
				sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_CHANGE_EQUIP, player:objectName(), skill_name or "", "change equip")
			)
		)
	end
	moves:append(sgs.CardsMoveStruct(card_id, player, sgs.Player_PlaceEquip, sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_USE, player:objectName(), skill_name or "", "")))
	room:moveCardsAtomic(moves, true)
	return true
end

function SafeTurnHandCardToZhizheEquip(room, player, card_id, area, skill_name)
	local equip_name = GetZhizheEquipObjectNameByArea(area)
	if not equip_name then
		return false
	end
	return SafeTurnHandCardToEquip(room, player, card_id, equip_name, skill_name)
end

sgs.GetZhizheEquipObjectNameByArea = GetZhizheEquipObjectNameByArea
sgs.SafeTurnHandCardToEquip = SafeTurnHandCardToEquip
sgs.SafeTurnHandCardToZhizheEquip = SafeTurnHandCardToZhizheEquip

--[[
智哲闪退
--]]

local banPs = {}
equip_patterns = {}
local cardNames = {}
local class2Names = {}
function patterns(class)
	if type(class) == "string" then
		return class2Names[class] or class
	end
	local bp = sgs.Sanguosha:getBanPackages()
	if bp ~= banPs then
		banPs = bp
		cardNames = {}
		equip_patterns = {}
		for id = 0, sgs.Sanguosha:getCardCount() - 1 do
			local c = sgs.Sanguosha:getEngineCard(id)
			if table.contains(cardNames, c:objectName()) then
				continue
			end
			class2Names[c:getClassName()] = c:objectName()
			if string.sub(c:objectName(), 1, 1) == "_" or table.contains(bp, c:getPackage()) then
				continue
			end
			if c:getTypeId() < 3 then
				table.insert(cardNames, c:objectName())
			else
				table.insert(equip_patterns, c:objectName())
			end
		end
	end
	if class == true then
		return class2Names
	end
	return cardNames
end

--- 通用觀看並選擇牌堆頂卡牌函數
---@param room Room
---@param player ServerPlayer 執行玩家
---@param count integer 觀看張數
---@param skill_name string 技能名稱（用於日誌和 AG 視窗標題）
---@param can_cancel boolean 是否可以不選（取消）
---@return integer id 返回選中的卡牌 ID，若未選則返回 -1
function askForViewAndChoose(room, player, count, skill_name, can_cancel)
    -- 1. 獲取牌堆頂卡牌
    local ids = room:getNCards(count, false)
    
    -- 2. 發送日誌 (僅限該玩家可見)
    local log = sgs.LogMessage()
    log.type = "$ViewDrawPile" -- 需確保語言包有此配置
    log.from = player
    log.card_str = table.concat(sgs.QList2Table(ids), "+")
    room:sendLog(log, player)

    -- 3. 呼叫 AG (AskGeneral) 視窗
    room:fillAG(ids, player)
    local id = room:askForAG(player, ids, can_cancel, skill_name)
    room:clearAG(player)

    -- 4. 處理剩餘卡牌（放回牌堆頂）
    if id ~= -1 then
        ids:removeOne(id)
    end
    room:returnToTopDrawPile(ids)

    return id
end

function getCardList(intlist)
	local ids = sgs.CardList()
	for _, id in sgs.qlist(intlist) do
		ids:append(sgs.Sanguosha:getCard(id))
	end
	return ids
end

--- 獲取指定元素在 sgs.QList 中的索引位置
--- 
--- **機制描述**：
--- 1. 使用 `sgs.qlist()` 將 C++ 容器轉換為 Lua 可迭代對象。
--- 2. 遍歷列表並比對元素 `item == theitem`。
--- 3. 返回從 **0** 開始的索引（符合 C++/Qt 的索引習慣）。
---
--- **注意**：若列表中不存在該元素，函數將返回 `nil`。
---
---@param theqlist any 待查詢的 sgs.QList 對象（如 PlayerList, CardList 等）
---@param theitem any 要查找的目標元素
---@return integer|nil index 元素的索引位置（從 0 開始），若未找到則返回 nil
function listIndexOf(theqlist, theitem)
	local index = 0
	for _, item in sgs.qlist(theqlist) do
		if item == theitem then return index end
		index = index + 1
	end
end

--- 將基礎 Player 物件轉換為完整的 ServerPlayer 物件
--- 
--- **機制描述**：
--- 透過比對 `objectName`，從當前房間的所有玩家列表中檢索出對應的 `ServerPlayer` 實體。
--- 
---@param room Room 房間對象
---@param player Player|any 待轉換的玩家對象
---@return ServerPlayer|nil 轉換後的伺服器端玩家對象，若未找到則返回 nil
player2serverplayer = function(room, player) --啦啦SLG (OTZ--ORZ--Orz) --作用：将currentplayer转换成serverplayer
	local players = room:getPlayers()
	for _, p in sgs.qlist(players) do
		if p:objectName() == player:objectName() then
			return p
		end
	end
end

--- 將玩家名稱字串 (QString) 轉換為 ServerPlayer 物件
--- 
--- **使用場景**：
--- 當你從 `room:getTag()` 或某些字串訊息中取得玩家 ID（objectName）時，用此函數找回玩家物件。
--- 
---@param room Room 房間對象
---@param qstring string 玩家的物件名稱 (objectName)
---@return ServerPlayer|nil 對應名稱的玩家對象，若未找到則返回 nil
qstring2serverplayer = function(room, qstring) --改编版本 --作用：将qstring类型转换成serverplayer
	local players = room:getPlayers()
	for _, p in sgs.qlist(players) do
		if p:objectName() == qstring then
			return p
		end
	end
end

--- 內部輔助函數：根據 UTF-8 首位元組判定字元佔用的位元組數
--- 
--- **判定標準**：
--- - 1 byte (0-191): ASCII 或後續位元組
--- - 2 bytes (192-224): 多位元組字元起始
--- - 3 bytes (225-240): 中文字元常用區間
--- - 4 bytes (>240): 極少數特殊字元
---@param tmp integer|nil 位元組的數值 (0-255)
---@return integer bytes 該字元佔用的位元組長度
function chsize(tmp)
	if not tmp then
		return 0
	elseif tmp > 240 then
		return 4
	elseif tmp > 225 then
		return 3
	elseif tmp > 192 then
		return 2
	else
		return 1
	end
end

--- 計算 UTF-8 字串的真實字元長度（而非位元組數）
--- 
--- **功能描述**：
--- 1. **自動轉換**：若傳入的是 `sgs` 物件，則自動翻譯為對應的 objectName。
--- 2. **字元掃描**：透過位元組特徵識別多位元組字元（如中文），精確計算視覺上的字數。
---
--- **使用場景**：用於 UI 佈局計算、字數限制（如自定義技能名或日誌格式化）。
---
---@param str string|any 要計算長度的字串或可翻譯的 sgs 物件
---@return integer length 真實字元總數
function utf8len(str)
	if type(str) ~= "string" then
		str = sgs.Sanguosha:translate(str:objectName())
	end
	local length, currentIndex = 0, 1
	while currentIndex <= #str do
		local tmp = string.byte(str, currentIndex)
		currentIndex = currentIndex + chsize(tmp)
		length = length + 1
	end
	return length
end


function getTypeString(card)
    local cardtype = nil
    local types = {"BasicCard","TrickCard","EquipCard"}
    for _,p in ipairs(types) do
        if card:isKindOf(p) then
            cardtype = p
            break
        end
    end
    return cardtype
end

function CreateDamageLog(damage, changenum, reason, up)
    if up == nil then up = true end
    local log = sgs.LogMessage()
    if damage.from then
        log.type = "$nyarzdamagechange"
        log.from = damage.from
        log.arg5 = damage.to:getGeneralName()
    else
        log.type = "$nyarzdamagechangenofrom"
        log.from = damage.to
    end
    log.arg = reason
    log.arg2 = damage.damage
    if up then
        log.arg3 = "nyarzdamageup"
        log.arg4 = damage.damage + changenum
    else
        log.arg3 = "nyarzdamagedown"
        log.arg4 = damage.damage - changenum
    end
    return log
end

sgs.LoadTranslationTable 
{
    ["$nyarzdamagechange"] = "%from 对 %arg5 造成的伤害因 %arg 的效果由 %arg2 点 %arg3 到了 %arg4 点。",
    ["$nyarzdamagechangenofrom"] = "%from 受到的伤害因 %arg 的效果由 %arg2 点 %arg3 到了 %arg4 点。",
    ["nyarzdamageup"] = "增加",
    ["nyarzdamagedown"] = "减少",
}


containsTable = function(t, tar)
	for _, i in ipairs(t) do
		if i == tar then return true end
	end
	return false
end

local hcv = io.open("lua/ai/cstring")
if hcv then
	hcv:close()
	sgs.aiHandCardVisible = true
end
OnSkillTrigger = sgs.CreateTriggerSkillV2 {
	name = "#OnSkillTrigger",
	triggerable_filter = {move_endpoint_or_discard = true},
	global = true,
	priority = { 9, 9, 9, 0, 1 },
	frequency = sgs.Skill_Compulsory,
	events = { sgs.EventPhaseStart, sgs.EventPhaseProceeding, sgs.CardsMoveOneTime, sgs.EventPhaseChanging, sgs.PreCardUsed, sgs.HpChanged },
	can_trigger = function(skill, event, room, player, data)
		if not player then return false end
		-- Skip card moves with no ThrowArea or discard-task work for this target.
		if event == sgs.CardsMoveOneTime then
			local move = data:toMoveOneTime()
			local throw_area = move.to_place == sgs.Player_PlaceHand and move.to
				and move.to:objectName() == player:objectName() and player:getTag("ThrowArea_1"):toBool()
			local zhengsu = room:getCurrent() == player and player:getTag("zhengsu3"):toBool()
				and player:getPhase() == sgs.Player_Discard and move.to_place == sgs.Player_DiscardPile
				and bit32.band(move.reason.m_reason, sgs.CardMoveReason_S_MASK_BASIC_REASON) == sgs.CardMoveReason_S_REASON_DISCARD
			if not throw_area and not zhengsu then return false end
		end
		if player:getSkillInstanceIds(skill:objectName()):isEmpty() then
			room:attachSkillToPlayer(player, skill:objectName())
		end
		return skill:objectName()
	end,
	on_effect = function(skill, event, room, player, ctx)
		local data = ctx.original_data
		if event == sgs.CardsMoveOneTime then
			local move = data:toMoveOneTime()
			if move.to_place == sgs.Player_PlaceHand and move.to:objectName() == player:objectName() and player:getTag("ThrowArea_1"):toBool() then
				move.to = nil
				move.card_ids = player:handCards()
				move.to_place = sgs.Player_DiscardPile
				room:moveCardsAtomic(move, true)
			end
			if room:getCurrent() ~= player then
				return
			end
			if
				player:getTag("zhengsu3"):toBool()
				and player:getPhase() == sgs.Player_Discard
				and move.to_place == sgs.Player_DiscardPile
				and bit32.band(move.reason.m_reason, sgs.CardMoveReason_S_MASK_BASIC_REASON) == sgs.CardMoveReason_S_REASON_DISCARD
			then
				local cards = player:getTag("zhengsu-3"):toIntList()
				for _, id in sgs.qlist(move.card_ids) do
					cards:append(sgs.Sanguosha:getCard(id):getSuit())
				end
				player:setTag("zhengsu-3", ToData(cards))
			end
		elseif event == sgs.HpChanged then
			local damage = data:toDamage()
			if damage.card then
				room:setTag("damage_caused_" .. damage.card:toString(), data)
			end
			if damage.from and damage.from:isAlive() then
				for _, skill in sgs.qlist(damage.from:getSkillList()) do
					if skill:property("ov_baonieNum"):toBool() then
						GainOvBaonieNum(damage.from, damage.damage)
						break
					end
				end
			end
			if damage.to and damage.to:isAlive() then
				for _, skill in sgs.qlist(damage.to:getSkillList()) do
					if skill:property("ov_baonieNum"):toBool() then
						GainOvBaonieNum(damage.to, damage.damage)
						break
					end
				end
			end
		elseif event == sgs.PreCardUsed then
			local use = data:toCardUse()
			room:removeTag("damage_caused_" .. use.card:toString())
			if use.from == player and use.card:getTypeId() > 0 and player:getPhase() == sgs.Player_Play then
				for i = 1, 2 do
					if player:getTag("zhengsu" .. i):toBool() then
						local zhengsu = player:getTag("zhengsu-" .. i):toIntList()
						if i < 2 then
							zhengsu:append(use.card:getNumber())
						else
							zhengsu:append(use.card:getSuit())
						end
						player:setTag("zhengsu-" .. i, ToData(zhengsu))
					end
				end
			end
		elseif event == sgs.EventPhaseChanging then
			local change = data:toPhaseChange()
			if change.to == sgs.Player_NotActive then
				for _, p in sgs.qlist(room:getAllPlayers()) do
					for t, sf in pairs(sgs.shifa_skills) do
						if sf.m < 1 or sf.playerId ~= p:objectName() then
							continue
						end
						sf.m = sf.m - 1
						room:setPlayerMark(p, "&" .. sf.name .. "+-+shifa", sf.m)
						if sf.m > 0 then
							continue
						end
						Log_message("$shifa0", p, nil, nil, sf.name, "shifa")
						sf.effect(p, sf.x)
					end
					for t, wx in pairs(sgs.wangxing_skills) do
						if wx.x < 1 or wx.playerId ~= p:objectName() then
							continue
						end
						Log_message("$wangxing0", p, nil, nil, wx.x, "wangxing", wx.name)
						change = p:getCardCount() >= wx.x
						if change then
							p:setTag("wangxing_ai", ToData(wx.name))
							change = room:askForDiscard(p, "wangxing", wx.x, wx.x, true, true, "wangxing0:" .. wx.x .. ":" .. wx.name)
						end
						if not change then
							room:loseMaxHp(p, 1, "wangxing")
						end
						wx.x = 0
					end
				end
				for _, pdn in ipairs(room:getTag("delayedPingdians"):toString():split("+")) do
					local pd = room:getTag(pdn):toPindian()
					local moves = sgs.CardsMoveList()
					if pd.from_card and room:getCardPlace(pd.from_card:getEffectiveId()) == sgs.Player_PlaceTable then
						local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PINDIAN, pd.from:objectName(), pd.reason, "")
						moves:append(sgs.CardsMoveStruct(pd.from_card:getEffectiveId(), nil, sgs.Player_DiscardPile, reason))
					end
					if pd.to_card and room:getCardPlace(pd.to_card:getEffectiveId()) == sgs.Player_PlaceTable then
						local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_PINDIAN, pd.from:objectName(), pd.to:objectName(), pd.reason, "")
						moves:append(sgs.CardsMoveStruct(pd.to_card:getEffectiveId(), nil, sgs.Player_DiscardPile, reason))
					end
					room:moveCardsAtomic(moves, true)
				end
				room:removeTag("delayedPingdians")
			elseif change.from == sgs.Player_Discard then
				for i = 1, 3 do
					if player:getTag("zhengsu" .. i):toBool() then
						local ids = player:getTag("zhengsu-" .. i):toIntList()
						local can = true
						if i == 1 then
							local n = 0
							for _, c in sgs.list(ids) do
								if c <= n then
									can = false
								end
								n = c
							end
							can = can and ids:length() > 2
						elseif i == 2 then
							local n = ids:first()
							for _, c in sgs.list(ids) do
								if c ~= n then
									can = false
								end
								n = c
							end
							can = can and ids:length() > 1
						elseif i == 3 then
							local n = {}
							for _, c in sgs.list(ids) do
								if table.contains(n, c) then
									can = false
								end
								table.insert(n, c)
							end
							can = can and ids:length() > 1
						end
						local msg = sgs.LogMessage()
						msg.type = "$zhengsu0"
						msg.from = player
						msg.arg = "zhengsu"
						msg.arg2 = "zhengsu_fail"
						ids = "zhengsu:" .. i .. ":zhengsu_fail"
						if can then
							msg.arg2 = "zhengsu_successful"
							room:sendLog(msg)
							msg = room:askForChoice(player, "zhengsu", "drawCards_2+recover_1")
							if msg == "drawCards_2" then
								player:drawCards(2, "zhengsu")
							else
								room:recover(player, sgs.RecoverStruct("zhengsu"))
							end
							ids = "zhengsu:" .. i .. ":zhengsu_successful:" .. msg
						else
							room:sendLog(msg)
						end
						player:removeTag("zhengsu" .. i)
						player:removeTag("zhengsu-" .. i)
						local data = ToData(ids)
						room:getThread():trigger(sgs.EventForDiy, room, player, data)
						room:setPlayerMark(player, "&zhengsu+-+zhengsu" .. i, 0)
					end
				end
			end
		elseif event == sgs.EventPhaseStart or event == sgs.EventPhaseProceeding then
			local n = player:getTag("FinishPhase"):toInt()
			if n > 0 and n <= player:getPhase() then
				player:removeTag("FinishPhase")
				return n == player:getPhase()
			end
		end
	end,
}
IsProhibited = sgs.CreateProhibitSkillV2 {
	name = "IsProhibited",
	holder_selector = sgs.CorrectSkill_System,
	gate = { "secondary.property:aiNoTo" },
	is_prohibited = function(self, ctx)
		local from, to, card = ctx:getFrom(), ctx:getTo(), ctx:getCard()
		return card:getTypeId() > 0 and to and to:property("aiNoTo"):toBool()
	end,
}
addToSkills(OnSkillTrigger, IsProhibited)

function createMode(spec)
	spec = spec or {}
	-- Modes also load in clients, whose content omits server AI; there a mode keeps only its metadata.
	-- Load the VM-local policy module only when the definition registers AI hooks and the module exists.
	local wantsAI = spec.ai ~= nil or spec.teams ~= nil
	if wantsAI and not sgs.registerModeAI then
		local modeAI = io.open("lua/ai/mode-ai.lua")
		if modeAI then
			modeAI:close()
			dofile("lua/ai/mode-ai.lua")
		end
	end
	sgs.GameModeCallbacks = sgs.GameModeCallbacks or {}
	local name = spec.name or "預設模式"
	local class = spec.class or "default"
	local skipChooseGeneral = spec.skipChooseGeneral or false
	local showRole = spec.showRole or false

	-- false 是合法值，不能用 `or` 當預設
	local shuffleSeats = true
	if spec.shuffleSeats ~= nil then
		shuffleSeats = spec.shuffleSeats
	end

	local lordWelfare = true
	if spec.lordWelfare ~= nil then
		lordWelfare = spec.lordWelfare
	elseif spec.lord_welfare ~= nil then
		lordWelfare = spec.lord_welfare
	end

	local rewardPolicy = spec.rewardPolicy
	if rewardPolicy == nil then
		rewardPolicy = spec.reward_policy
	end
	local winPolicy = spec.winPolicy
	if winPolicy == nil then
		winPolicy = spec.win_policy
	end
	local rewardFn = spec.reward
	local winnerFn = spec.getWinner
	if winnerFn == nil then
		winnerFn = spec.get_winner
	end

	local roles
	if type(spec.roles) == "string" then
		roles = {spec.roles}
	elseif type(spec.roles) == "table" then
		roles = spec.roles
	else
		roles = {"ZF"}
	end

	local names
	if type(spec.names) == "string" then
		names = {spec.names}
	elseif type(spec.names) == "table" then
		names = spec.names
	else
		names = {}
	end

	local mode_count = #roles
	local is_single_mode = mode_count == 1

	local max_length = 0
	for _, mode in ipairs(roles) do
		max_length = math.max(max_length, #mode)
	end
	local max_digits = #tostring(max_length)

	local generated_set = {}
	local succeeded = {}

	for i, mode in ipairs(roles) do
		local length_str = string.format("%0" .. max_digits .. "d", #mode)
		local id = length_str .. "_" .. class
		-- 同一 roles 表內人數相同時，以補 0 避開本地 ID 碰撞
		while generated_set[id] do
			length_str = length_str .. "0"
			id = length_str .. "_" .. class
		end
		generated_set[id] = true

		if wantsAI and sgs.registerModeAI then
			local aiSpec = {}
			assert(spec.ai == nil or type(spec.ai) == "table", "ai must be a table")
			for key, value in pairs(spec.ai or {}) do aiSpec[key] = value end
			aiSpec.teams = spec.teams or aiSpec.teams
			sgs.registerModeAI(id, aiSpec)
		end

		if type(rewardFn) == "function" or type(winnerFn) == "function" then
			sgs.GameModeCallbacks[id] = {
				reward = type(rewardFn) == "function" and rewardFn or nil,
				getWinner = type(winnerFn) == "function" and winnerFn or nil,
			}
		end

		local display_name = name
		if not is_single_mode then
			if i <= #names then
				display_name = names[i]
			else
				display_name = #mode .. "人局"
			end
		end

		-- 重複 ID 或未註冊身份縮寫會被引擎拒絕，不進回傳與分組
		if not sgs.Sanguosha:addModes(id, display_name, mode) then
			continue
		end

		if not shuffleSeats then
			sgs.Sanguosha:setGameModeShuffleSeats(id, false)
		end
		if not lordWelfare then
			sgs.Sanguosha:setGameModeLordWelfare(id, false)
		end
		if skipChooseGeneral then
			sgs.Sanguosha:addSkipGeneralMode(id)
		end
		if showRole then
			sgs.Sanguosha:addShowRoleMode(id)
		end
		if type(rewardPolicy) == "string" then
			sgs.Sanguosha:setGameModeRewardPolicy(id, rewardPolicy)
		end
		if type(winPolicy) == "string" then
			sgs.Sanguosha:setGameModeWinPolicy(id, winPolicy)
		end

		table.insert(succeeded, id)
	end

	table.sort(succeeded, function(a, b)
		return tonumber(string.match(a, "^(%d+)_")) < tonumber(string.match(b, "^(%d+)_"))
	end)

	if mode_count > 1 and #succeeded > 0 then
		sgs.Sanguosha:addModeGroup(name, succeeded)
	end

	return succeeded
end
