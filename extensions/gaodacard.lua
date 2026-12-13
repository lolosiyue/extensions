module("extensions.gaodacard", package.seeall)
extension = sgs.Package("gaodacard", sgs.Package_CardPack)

--- 執行「射擊」卡牌的使用邏輯（命中判定與效果發起）
--- 
--- **核心機制**：
--- 1. **命中率判定**：區分「普通射擊」與「散射」。
---    - 普通：攻擊範圍內必中，範圍外機率命中（受 ShootHitRate 影響）。
---    - 散射：全體判定機率，目標越多命中率越低。
--- 2. **效果分發**：對命中的目標發起 CardEffect，並處理無偏移、不可響應等標記。
---
---@param self Card 射擊牌物件
---@param room Room 房間對象
---@param source ServerPlayer 使用者
---@param targets ServerPlayer[] 目標列表
---@param isSpreadShoot? boolean 是否為散射（預設為 false）
shootUse = function(self, room, source, targets, isSpreadShoot)
	if isSpreadShoot == nil then isSpreadShoot = false end
	
	-- 以最終目標集重建 Jink_ tag：#shoot_skill 在 CardUsed 時 use.to 可能已被
	-- TargetConfirming 技能（如 bachi）修改，導致 tag 目標數少於實際命中數，
	-- 造成 shootEffect 讀到空 list 崩潰（0xC0000005）
	local jink_list = sgs.IntList()
	for _ in ipairs(targets) do
		jink_list:append(1)
	end
	local jink_data = sgs.QVariant()
	jink_data:setValue(jink_list)
	source:setTag("Jink_" .. self:toString(), jink_data)
	
	if self:objectName() ~= "shoot" then
		room:addPlayerHistory(source, "Shoot")
	end
	
	local hit_targets, missed_targets = sgs.SPlayerList(), sgs.SPlayerList()
	
	local ShootHitRate = source:getMark("ShootHitRate")
	room:setPlayerMark(source, "ShootHitRate", 0)
	
	local isShootHit = function(source, t, n_targets, ShootHitRate)
		if source:hasFlag("ShootMustMiss") then
			return false
		end
		
		math.random()
		if isSpreadShoot then
			return (source:inMyAttackRange(t) and (100 * math.random()) <= math.max(50 + 50 / n_targets, ShootHitRate))
				or (not source:inMyAttackRange(t) and (100 * math.random()) <= math.max(35 + 35 / n_targets, ShootHitRate))
		else
			return source:inMyAttackRange(t) or math.random(1, 100) <= math.max(70, ShootHitRate)
		end
	end
	
	for _, t in ipairs(targets) do
		if isShootHit(source, t, #targets, ShootHitRate) then
			room:setEmotion(t, "lockon")
			hit_targets:append(t)
		else
			missed_targets:append(t)
		end
	end
	
	if not hit_targets:isEmpty() then
		local log = sgs.LogMessage()
		log.type = "#shoot_hit"
		log.from = source
		log.to = hit_targets
		log.card_str = self:toString()
		room:sendLog(log)
	end
	if not missed_targets:isEmpty() then
		local log = sgs.LogMessage()
		log.type = "#shoot_miss"
		log.from = source
		log.to = missed_targets
		log.card_str = self:toString()
		room:sendLog(log)
	end

	local use = room:getTag("UseHistory"..self:toString()):toCardUse()
	for _,to in sgs.list(hit_targets)do
		local effect = sgs.CardEffectStruct()
		effect.from = source
		effect.card = self
		effect.multiple = hit_targets:length()>1
		effect.to = to
		effect.no_offset = table.contains(use.no_offset_list,"_ALL_TARGETS") or table.contains(use.no_offset_list,to:objectName())
		effect.no_respond = table.contains(use.no_respond_list,"_ALL_TARGETS") or table.contains(use.no_respond_list,to:objectName())
		effect.nullified = table.contains(use.nullified_list,"_ALL_TARGETS") or table.contains(use.nullified_list,to:objectName())
		room:cardEffect(effect)
	end
	
	-- local nullified_list = room:getTag("CardUseNullifiedList"):toStringList()
	-- local all_nullified = table.contains(nullified_list, "_ALL_TARGETS")
	-- for _, t in sgs.qlist(hit_targets) do
	-- 	local effect = sgs.CardEffectStruct()
	-- 	effect.card = self
	-- 	effect.from = source
    --     effect.to = t
	-- 	effect.nullified = (all_nullified or table.contains(nullified_list, t:objectName()))
	-- 	room:cardEffect(effect)
	-- end
	
	if room:getCardPlace(self:getEffectiveId()) == sgs.Player_PlaceTable then
		local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_USE, source:objectName(), "", self:getSkillName(), "")
		room:moveCardTo(self, source, nil, sgs.Player_DiscardPile, reason, true)
	end
end

--[[
shootEffect = function(self, effect)

end
]]
--- 處理「射擊」最終的結算結果（傷害與表情）
--- 
---@param self Card 射擊牌物件
---@param effect sgs.CardEffectStruct 卡牌效果結構體
---@param jink Card|nil 玩家響應的「閃」（若為 nil 則代表未閃避，觸發傷害）
shootResult = function(self, effect, jink)
	local source = effect.from
	local target = effect.to
	local room = source:getRoom()
	
	if jink and jink:getSkillName() ~= "eight_diagram" and jink:getSkillName() ~= "bazhen" then
		if target:isAlive() then
			room:setEmotion(target, "jink")
		end
	elseif not jink then
		if target:isAlive() then
			room:damage(sgs.DamageStruct(self, source:isAlive() and source or nil, target))
		end
	end
end

--- 執行「射擊」對單個目標的效果結算
--- 
--- **機制描述**：
--- 1. **讀取消耗**：從 Tag 中讀取該目標需要使用的「閃」的數量（Jink Num）。
--- 2. **響應詢問**：若需要多張「閃」，循環詢問玩家直至達成數量或放棄。
--- 3. **結果分發**：調用 shootResult 處理後續傷害或閃避。
---
---@param self sgs.Card 射擊牌物件
---@param effect sgs.CardEffectStruct 卡牌效果結構體
shootEffect = function(self, effect)
	local source = effect.from
	local target = effect.to
	local room = source:getRoom()
	
	local jink_list = source:getTag("Jink_" .. self:toString()):toIntList()
	-- 防衛：tag 缺失/耗盡時預設 1 張閃（shoot 每目標即 1 張），
	-- 避免空 list 呼叫 first()/removeAt(0) 造成 Release 記憶體損壞
	local jink_num = jink_list:isEmpty() and 1 or jink_list:first()
	if not jink_list:isEmpty() then
		jink_list:removeAt(0)
		if jink_list:isEmpty() then
			source:removeTag("Jink_" .. self:toString())
		else
			local jink_data = sgs.QVariant()
			jink_data:setValue(jink_list)
			source:setTag("Jink_" .. self:toString(), jink_data)
		end
	end
	
	local data = sgs.QVariant()
	data:setValue(effect)
	if jink_num > 0 then
		if not target:isAlive() then return end
		if jink_num == 1 then
			local jink = room:askForCard(target, "jink", "shoot-jink:"..source:objectName()..":"..self:objectName(), data, sgs.Card_MethodResponse, source:isAlive() and source or nil, false, "", false,effect.card)
			shootResult(self, effect, jink)
		else
			local jink = sgs.Sanguosha:cloneCard("jink")
            local asked_jink = nil
			for i = jink_num, 1, -1 do
                local prompt = ("@multi-shoot-jink%s:%s::%d"):format(i == jink_num and "-start" or "", source:objectName(), i)
                asked_jink = room:askForCard(target, "jink", prompt, data, sgs.Card_MethodResponse, source:isAlive() and source or nil, false, "", false,effect.card)
                if not asked_jink then
                    jink:deleteLater()
                    shootResult(self, effect, nil)
                    return
                else
                    jink:addSubcard(asked_jink:getEffectiveId())
                end
            end
            shootResult(self, effect, jink)
		end
	else
		shootResult(self, effect, nil)
	end
end

shoot = sgs.CreateBasicCard{
	name = "shoot",
	class_name = "Shoot",
	subtype = "attack_card",
	target_fixed = false,
	can_recast = false,
	damage_card = true,
	suit = 0,
	number = 6,
	filter = function(self, targets, to_select, player)
		return to_select:objectName() ~= player:objectName()
			and #targets < 1 + sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget, player, self)
	end,
	feasible = function(self, targets, player)
		return #targets > 0
	end,
	available = function(self, player)
		if player:isCardLimited(self, sgs.Card_MethodUse) then
			return false
		end
		return player:usedTimes("Shoot") < 1 + sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_Residue, player, self)
	end,
	--[[about_to_use = function(self, room, use)
		self:cardOnUse(room, use)
	end,]]
	on_use = function(self, room, source, targets)
		shootUse(self, room, source, targets)
	end,
	on_effect = function(self, effect)
		shootEffect(self, effect)
	end
}

for n = 6, 12, 2 do
	shoot:clone(0, n):setParent(extension)
end
for n = 7, 13, 2 do
	shoot:clone(1, n):setParent(extension)
end
for n = 6, 12, 3 do
	shoot:clone(2, n):setParent(extension)
end
for n = 7, 13, 3 do
	shoot:clone(3, n):setParent(extension)
end

pierce_shoot = sgs.CreateBasicCard{
	name = "pierce_shoot",
	class_name = "PierceShoot",
	subtype = "attack_card",
	target_fixed = false,
	can_recast = false,
	damage_card = true,
	suit = 0,
	number = 6,
	filter = function(self, targets, to_select, player)
		return to_select:objectName() ~= player:objectName()
			and #targets < 1 + sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget, player, self)
	end,
	feasible = function(self, targets, player)
		return #targets > 0
	end,
	available = function(self, player)
		if player:isCardLimited(self, sgs.Card_MethodUse) then
			return false
		end
		return player:usedTimes("Shoot") < 1 + sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_Residue, player, self)
	end,
	about_to_use = function(self, room, use)
		self:cardOnUse(room, use)
	end,
	on_use = function(self, room, source, targets)
		shootUse(self, room, source, targets)
	end,
	on_effect = function(self, effect)
		shootEffect(self, effect)
	end
}

for n = 1, 3, 2 do
	pierce_shoot:clone(0, n):setParent(extension)
end
for n = 2, 4, 2 do
	pierce_shoot:clone(1, n):setParent(extension)
end
pierce_shoot:clone(2, 5):setParent(extension)
pierce_shoot:clone(3, 6):setParent(extension)

spread_shoot = sgs.CreateBasicCard{
	name = "spread_shoot",
	class_name = "SpreadShoot",
	subtype = "attack_card",
	target_fixed = false,
	can_recast = false,
	damage_card = true,
	suit = 0,
	number = 6,
	filter = function(self, targets, to_select, player)
		return to_select:objectName() ~= player:objectName()
			and #targets < 2 + sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_ExtraTarget, player, self)
	end,
	feasible = function(self, targets, player)
		return #targets > 0
	end,
	available = function(self, player)
		if player:isCardLimited(self, sgs.Card_MethodUse) then
			return false
		end
		return player:usedTimes("Shoot") < 1 + sgs.Sanguosha:correctCardTarget(sgs.TargetModSkill_Residue, player, self)
	end,
	about_to_use = function(self, room, use)
		self:cardOnUse(room, use)
	end,
	on_use = function(self, room, source, targets)
		shootUse(self, room, source, targets, true)
	end,
	on_effect = function(self, effect)
		shootEffect(self, effect)
	end
}

spread_shoot:clone(0, 1):setParent(extension)
spread_shoot:clone(1, 2):setParent(extension)
for n = 3, 5, 2 do
	spread_shoot:clone(2, n):setParent(extension)
end
for n = 4, 6, 2 do
	spread_shoot:clone(3, n):setParent(extension)
end

--V2 全局技能以隱藏技能名掛到所有武將；
--晚於本擴展加載的武將或換將後於結算時補掛 acquired 實例。
local gaoda_global_skill_names = {"#shoot_skill", "#Guard_skill", "#laplace_box_card"}
-- Reentrancy + one-shot: attachSkillToPlayer can re-enter via on_record (50p soft-stuck).
local gaoda_ensuring_globals = false
local function gaoda_ensure_global_instances(room)
	if gaoda_ensuring_globals then return end
	if room:getTag("gaoda_globals_ensured"):toBool() then return end
	gaoda_ensuring_globals = true
	local players = room:getAllPlayers(true)
	if players:isEmpty() then
		gaoda_ensuring_globals = false
		return
	end
	local skip_set = {}
	local skip_str = room:getTag("gaoda_ensure_skip"):toString()
	if skip_str ~= "" then
		for _, n in ipairs(skip_str:split("+")) do
			if n ~= "" then skip_set[n] = true end
		end
	end
	local skip_changed = false
	for _, p in sgs.qlist(players) do
		for _, skill_name in ipairs(gaoda_global_skill_names) do
			if not skip_set[skill_name] and p:getSkillInstanceIds(skill_name):isEmpty() then
				room:attachSkillToPlayer(p, skill_name)
				if p:getSkillInstanceIds(skill_name):isEmpty() then
					skip_set[skill_name] = true
					skip_changed = true
				end
			end
		end
	end
	if skip_changed then
		local parts = {}
		for n, _ in pairs(skip_set) do table.insert(parts, n) end
		room:setTag("gaoda_ensure_skip", sgs.QVariant(table.concat(parts, "+")))
	end
	room:setTag("gaoda_globals_ensured", sgs.QVariant(true))
	gaoda_ensuring_globals = false
end

shoot_skill = sgs.CreateTriggerSkillV2{
	name = "#shoot_skill",
	events = {sgs.CardUsed},
	global = true,
	priority = 0,
	on_record = function(skill, event, room, player, ctx)
		gaoda_ensure_global_instances(room)
		if not player or not player:isAlive() or not ctx.owner
			or ctx.owner:objectName() ~= player:objectName() then return end
		local use = ctx.original_data:toCardUse()
		if use.card and use.card:objectName():endsWith("shoot") then
			local jink_list = sgs.IntList()
			for _, _ in sgs.qlist(use.to) do
				jink_list:append(1)
			end
			local jink_data = sgs.QVariant()
			jink_data:setValue(jink_list)
			use.from:setTag("Jink_" .. use.card:toString(), jink_data)
		end
	end
}

Guard = sgs.CreateBasicCard{
	name = "Guard",
	class_name = "Guard",
	subtype = "defense_card",
	target_fixed = true,
	can_recast = false,
	suit = 2,
	number = 9,
	available = function(self, player)
		return false
	end
}

for s = 2, 3, 1 do
	for n = 9, 12, 1 do
		Guard:clone(s, n):setParent(extension)
	end
end
Guard:clone(0, 7):setParent(extension)
Guard:clone(0, 13):setParent(extension)
Guard:clone(1, 7):setParent(extension)
Guard:clone(1, 13):setParent(extension)

counter_guard = sgs.CreateBasicCard{
	name = "counter_guard",
	class_name = "CounterGuard",
	subtype = "defense_card",
	target_fixed = true,
	can_recast = false,
	suit = 2,
	number = 9,
	available = function(self, player)
		return false
	end
}

counter_guard:clone(0, 2):setParent(extension)
counter_guard:clone(2, 2):setParent(extension)

Guard_skill = sgs.CreateTriggerSkillV2{
	name = "#Guard_skill",
	events = {sgs.DamageInflicted},
	global = true,
	frequency = sgs.Skill_Compulsory,
	priority = -1,
	record_once = true,
	on_record = function(skill, event, room, player, ctx)
		gaoda_ensure_global_instances(room)
	end,
	can_trigger = function(skill, event, room, player, data)
		local damage = data:toDamage()
		if not (player and player:isAlive() and player:hasSkill(skill:objectName()) and damage.card
			and (damage.card:isKindOf("Slash") or (damage.card:objectName():endsWith("shoot")
				and damage.card:objectName() ~= "pierce_shoot"))) then
			return false
		end

		--强武可触发
		if player:hasSkill("luaqiangwu") and player:getMark("luaqiangwub") > 0 then
			return skill:objectName()
		end

		--覆盾可触发
		if player:hasSkill("fudun") and (player:getDefensiveHorse() ~= nil or player:getOffensiveHorse() ~= nil) then
			return skill:objectName()
		end

		--骷颅可触发
		if player:getTag("Guard"):toCard() then
			return skill:objectName()
		end

		--亮剑可触发
		if player:hasSkill("liangjian") then
			local can_invoke = true
			for _, p in sgs.qlist(player:getAliveSiblings()) do
				if not player:inMyAttackRange(p) then
					can_invoke = false
					break
				end
			end
			if can_invoke then
				for _,card in sgs.qlist(player:getHandcards()) do
					if card:getClassName():endsWith("Guard") or (card:getNumber() == 1 or card:getNumber() == 7 or card:getNumber() == 13) then
						return skill:objectName()
					end
				end

				for _,id in sgs.qlist(player:getHandPile()) do
					local card = sgs.Sanguosha:getCard(id)
					if card:getClassName():endsWith("Guard") or (card:getNumber() == 1 or card:getNumber() == 7 or card:getNumber() == 13) then
						return skill:objectName()
					end
				end
			end
		end

		for _,card in sgs.qlist(player:getHandcards()) do
			if card:getClassName():endsWith("Guard") then
				return skill:objectName()
			end
		end

		for _,id in sgs.qlist(player:getHandPile()) do
			local card = sgs.Sanguosha:getCard(id)
			if card:getClassName():endsWith("Guard") then
				return skill:objectName()
			end
		end

		--融合
		local list = player:property("ronghe"):toString():split("+")
		for _,l in pairs(list) do
			local card_id = tonumber(l)
			local card = card_id and sgs.Sanguosha:getCard(card_id)
			if card and card:getClassName():endsWith("Guard") then
				return skill:objectName()
			end
		end
		return false
	end,
	on_cost = function(skill, event, room, player, ctx)
		local damage = ctx.original_data:toDamage()

		--骷颅
		local pro_guard = player:getTag("Guard"):toCard()
		if pro_guard then
			player:removeTag("Guard")
		end

		local prompt = "@Guard:" .. damage.card:objectName() .. (damage.from and ":" .. damage.from:objectName() or "")
		local guard = room:askForCard(player, "Guard,CounterGuard", prompt, ctx.original_data, sgs.Card_MethodUse, damage.from)
		if guard then
			ctx.extra_data:setValue(guard:getEffectiveId())
			return true
		end
		return false
	end,
	on_effect = function(skill, event, room, player, ctx)
		local damage = ctx.original_data:toDamage()
		local guard = sgs.Sanguosha:getCard(ctx.extra_data:toInt())
		math.random()
		if damage.card and (damage.card:objectName():endsWith("shoot") or math.random(1, 100) <= 70) then
			local log = sgs.LogMessage()
			log.type = "#burstd"
			log.to:append(damage.to)
			log.arg = damage.damage
			log.arg2 = damage.damage - 1
			room:sendLog(log)
			damage.damage = damage.damage - 1
			if damage.damage < 1 then
				room:setEmotion(player, "skill_nullify")

				if damage.from and guard and guard:objectName() == "counter_guard" then
					room:doAnimate(1, player:objectName(), damage.from:objectName())
					local card = room:askForCard(damage.from, "jink", "@fengong", sgs.QVariant(), sgs.Card_MethodResponse, player, false, skill:objectName(), false)
					if not card then
						room:damage(sgs.DamageStruct(guard, player, damage.from))
					end
				end

				return true
			end
			ctx.original_data:setValue(damage)
		else
			local log = sgs.LogMessage()
			log.type = "#Guard_failed"
			log.from = player
			if guard then log.card_str = guard:toString() end
			room:sendLog(log)
		end
		return false
	end
}

tactical_combo = sgs.CreateTrickCard{
	name = "tactical_combo",
	class_name = "TacticalCombo",
	suit = 1,
	number = 2,
	target_fixed = false,
	can_recast = false,
	subtype = "multiple_target_trick",
	subclass = sgs.LuaTrickCard_LuaTrickCard_TypeNormal,
	filter = function(self, targets, to_select, player)
		return #targets < 2
	end,
	feasible = function(self, targets, player)
		return #targets > 0
	end,
	available = function(self, player)
		return player and player:isAlive() and not player:isCardLimited(self, sgs.Card_MethodUse, true)
	end,
	is_cancelable = function(self, effect)
		return true
	end,
	--[[about_to_use = function(self, room, use)
		self:cardOnUse(room, use)
	end,
	on_use = function(self, room, source, targets)
		for _, t in ipairs(targets) do
			room:cardEffect(self, source, t)
		end
		if room:getCardPlace(self:getEffectiveId()) == sgs.Player_PlaceTable then
			local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_USE, source:objectName(), "", self:getSkillName(), "")
			room:moveCardTo(self, source, nil, sgs.Player_DiscardPile, reason, true)
		end
	end,]]
	on_effect = function(self, effect)
		local room = effect.from:getRoom()
		-- if effect.from:objectName() == effect.to:objectName() and effect.to:getAI() and sgs.Slash_IsAvailable(effect.to) then --For AI use only
		-- 	room:drawCards(effect.to, 1, "tactical_combo")
		-- else
			room:setPlayerFlag(effect.to, "tactical_combo")
			local slash = room:askForUseCard(effect.to, "slash", "@tactical_combo", -1, sgs.Card_MethodUse, false)
			if (not slash) then
				room:drawCards(effect.to, 1, "tactical_combo")
			end
			room:setPlayerFlag(effect.to, "-tactical_combo")
		-- end
	end
}

tactical_combo:clone(1, 1):setParent(extension)
tactical_combo:clone(1, 2):setParent(extension)
tactical_combo:clone(3, 1):setParent(extension)
tactical_combo:clone(3, 2):setParent(extension)

laplace_box_skill = sgs.CreateTriggerSkillV2{
	name = "#laplace_box_skill",
	events = {sgs.EventPhaseStart, sgs.Damaged},
	frequency = sgs.Skill_Compulsory,
	can_trigger = function(skill, event, room, player, data)
		if not (player and player:isAlive() and player:hasSkill(skill:objectName()) and player:hasTreasure("laplace_box")) then
			return false
		end
		if event == sgs.EventPhaseStart then
			if player:getPhase() == sgs.Player_Finish then
				return skill:objectName()
			end
		else
			local damage = data:toDamage()
			if damage.from and damage.from:isAlive() then
				return skill:objectName()
			end
		end
		return false
	end,
	on_effect = function(skill, event, room, player, ctx)
		if event == sgs.EventPhaseStart then
			room:sendCompulsoryTriggerLog(player, "laplace_box")
			local use = sgs.CardUseStruct()
			local card = sgs.Sanguosha:cloneCard("amazing_grace", sgs.Card_NoSuit, 0)
			card:setSkillName("laplace_box")
			use.card = card
			use.from = player
			room:useCard(use)
			card:deleteLater()
		else
			local damage = ctx.original_data:toDamage()
			if damage.from and damage.from:isAlive() then
				room:sendCompulsoryTriggerLog(player, "laplace_box")
				room:obtainCard(damage.from, player:getTreasure():getRealCard(), sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_GIVE, player:objectName(), damage.from:objectName(), "laplace_box", ""), true)
			end
		end
		return false
	end
}

laplace_box_card = sgs.CreateTriggerSkillV2{
	name = "#laplace_box_card",
	events = {sgs.TargetSpecifying, sgs.CardEffected, sgs.CardFinished},
	global = true,
	frequency = sgs.Skill_Compulsory,
	priority = 3,
	record_once = true,
	on_record = function(skill, event, room, player, ctx)
		gaoda_ensure_global_instances(room)
	end,
	can_trigger = function(skill, event, room, player, data)
		if not (player and player:isAlive() and player:hasSkill(skill:objectName())) then
			return false
		end
		if event == sgs.CardEffected then
			local effect = data:toCardEffect()
			if effect.card and table.contains(effect.card:getSkillNames(), "laplace_box") and effect.card:isKindOf("AmazingGrace") then
				return skill:objectName()
			end
		else
			local use = data:toCardUse()
			if use.card and table.contains(use.card:getSkillNames(), "laplace_box") and use.card:isKindOf("AmazingGrace") and use.from:objectName() == player:objectName() then
				return skill:objectName()
			end
		end
		return false
	end,
	on_effect = function(skill, event, room, player, ctx)
		if event == sgs.TargetSpecifying then
			local use = ctx.original_data:toCardUse()
			local card_ids = room:getTag("AmazingGrace"..use.card:toString()):toIntList()
			card_ids:append(room:getNCards(1):first())
			local _data = sgs.QVariant()
			_data:setValue(card_ids)
			room:setTag("LaplaceBox"..use.card:toString(), _data)
			-- room:removeTag("AmazingGrace")
		elseif event == sgs.CardEffected then
			local effect = ctx.original_data:toCardEffect()
			room:setPlayerFlag(player, "Global_NonSkillNullify")
			local card_ids = room:getTag("AmazingGrace"..effect.card:toString()):toIntList()
			local card_ids2 = room:getTag("LaplaceBox"..effect.card:toString()):toIntList()
			if not card_ids2:isEmpty() then
				card_ids:append(card_ids2:first())
				room:clearAG()
				room:fillAG(card_ids)
				room:removeTag("LaplaceBox"..effect.card:toString())
			end
			local _data = sgs.QVariant()
			_data:setValue(card_ids)
			room:setTag("AmazingGrace"..effect.card:toString(), _data)

			if not room:isCanceled(effect) then
				local n = 1
				if effect.from:objectName() == player:objectName() then
					n = 2
				end
				for i = 1, n, 1 do
					local card_id = room:askForAG(player, card_ids, false, "amazing_grace")
					room:takeAG(player, card_id)
					card_ids:removeOne(card_id)
					local _data = sgs.QVariant()
					_data:setValue(card_ids)
					room:setTag("AmazingGrace"..effect.card:toString(), _data)
				end
			end
			return true
		else
			local use = ctx.original_data:toCardUse()
			local card_ids = room:getTag("LaplaceBox"):toIntList()
			if card_ids:isEmpty() then return false end
			local dummy = sgs.Sanguosha:cloneCard("slash", sgs.Card_NoSuit, 0)
			dummy:addSubcards(card_ids)
			dummy:deleteLater()
			local reason = sgs.CardMoveReason(sgs.CardMoveReason_S_REASON_NATURAL_ENTER, "", "amazing_grace", "")
			room:throwCard(dummy, reason, nil)
			room:removeTag("LaplaceBox")
		end
		return false
	end
}

laplace_box = sgs.CreateTreasure{
	name = "laplace_box",
	class_name = "LaplaceBox",
	suit = 3,
	number = 7,
	on_install = function(self, player)
		local room = player:getRoom()
		if player:getSkillInstanceIds("#laplace_box_skill"):isEmpty() then
			room:attachSkillToPlayer(player, "#laplace_box_skill")
		end
	end
}

laplace_box:clone():setParent(extension)
local skills = sgs.SkillList()
if not sgs.Sanguosha:getSkill("#shoot_skill") then skills:append(shoot_skill) end
if not sgs.Sanguosha:getSkill("#Guard_skill") then skills:append(Guard_skill) end
if not sgs.Sanguosha:getSkill("#laplace_box_skill") then skills:append(laplace_box_skill) end
if not sgs.Sanguosha:getSkill("#laplace_box_card") then skills:append(laplace_box_card) end
sgs.Sanguosha:addSkills(skills)
for _, gen in sgs.qlist(sgs.Sanguosha:getAllGenerals()) do
	for _, skill_name in ipairs(gaoda_global_skill_names) do
		gen:addSkill(skill_name)
	end
end

sgs.LoadTranslationTable{
	["gaodacard"] = "高达杀卡牌",

	["shoot"] = "射击",
	["Shoot"] = "射击",
	[":shoot"] = "基本牌\
	<b>时机</b>：出牌阶段限一次\
	<b>目标</b>：一名其他角色\
	<b>命中率</b>：攻击范围内：100%，攻击范围外：70%\
	<b>效果</b>：被命中的目标角色须打出一张【闪】，否则对其造成1点伤害。",
	["shoot-jink"] = "%src 使用了【%dest】，请打出一张【闪】",
	["#shoot_hit"] = "%from 对 %to 使用的 %card 命中成功！",
	["#shoot_miss"] = "%from 对 %to 使用的 %card 命中失败",
	["#use_shoot"] = "%from 使用了【%arg】，目标是 %to",
	["@multi-shoot-jink-start"] = "%src 使用了【射击】，你须连续打出 %arg 张【闪】",
	["@multi-shoot-jink"] = "%src 使用了【射击】，你须再打出 %arg 张【闪】",
	
	["pierce_shoot"] = "贯穿射击",
	["PierceShoot"] = "贯穿射击",
	[":pierce_shoot"] = "基本牌\
	<b>时机</b>：出牌阶段限一次\
	<b>目标</b>：一名其他角色\
	<b>命中率</b>：攻击范围内：100%，攻击范围外：70%\
	<b>效果</b>：被命中的目标角色须打出一张【闪】，否则对其造成1点伤害，<b><font color='orange'>不可被【挡】响应</font></b>。",
	
	["spread_shoot"] = "扩散射击",
	["SpreadShoot"] = "扩散射击",
	[":spread_shoot"] = "基本牌\
	<b>时机</b>：出牌阶段限一次\
	<b>目标</b>：<b><font color='#00cc66'>一至两名其他角色</font></b>\
	<b>命中率</b>：攻击范围内：<b><font color='#00cc66'>50+50/目标数 %</font></b>，攻击范围外：<b><font color='#00cc66'>35+35/目标数 %</font></b>\
	<b>效果</b>：被命中的目标角色须打出一张【闪】，否则对其造成1点伤害。",
	
	["Guard"] = "挡",
	[":Guard"] = "基本牌\
	<b>时机</b>：受到【杀】/【射击】的伤害时\
	<b>目标</b>：此【杀】/【射击】造成的伤害\
	<b>格挡率</b>：【杀】：70%，【射击】：100%\
	<b>效果</b>：被格挡的【杀】/【射击】对你造成的伤害-1。",
	["@Guard"] = "%dest 令你受到【%src】的伤害，请使用一张【挡】",
	--["@@Guard"] = "你受到【%src】造成的伤害，请使用一张【挡】",
	["#Guard_failed"] = "%from 使用的 %card 格挡失败",
	
	["counter_guard"] = "反击挡",
	["CounterGuard"] = "反击挡",
	[":counter_guard"] = "基本牌\
	<b>时机</b>：受到【杀】/【射击】的伤害时\
	<b>目标</b>：此【杀】/【射击】造成的伤害\
	<b>格挡率</b>：【杀】：70%，【射击】：100%\
	<b>效果</b>：被格挡的【杀】/【射击】对你造成的伤害-1，<b><font color='#6952d8'>若伤害减至0，来源须打出一张【闪】，否则你对其造成1点伤害</font></b>。",
	
	["tactical_combo"] = "战术连携",
	["TacticalCombo"] = "战术连携",
	[":tactical_combo"] = "战术牌\
	<b>时机</b>：出牌阶段\
	<b>目标</b>：一至两名角色\
	<b>效果</b>：令目标角色选择一项：使用一张【杀】（无次数限制），或摸一张牌。",
	["@tactical_combo"] = "请使用一张【杀】（无次数限制），或摸一张牌。",
	
	["laplace_box"] = "拉普拉斯之盒",
	["LaplaceBox"] = "拉普拉斯之盒",
	[":laplace_box"] = "装备牌·宝物\
	<b>宝物技能</b>：\
	1. 锁定技。结束阶段开始时，视为你使用一张【和平协议】，并额外亮出一张牌，且你额外获得其中一张牌。\
	2. 锁定技。当你受到伤害后，伤害来源获得此牌。",

	["#shoot_skill"] = "射击",
	["#Guard_skill"] = "挡",
	["#laplace_box_skill"] = "拉普拉斯之盒",
	["#laplace_box_card"] = "拉普拉斯之盒",
}
