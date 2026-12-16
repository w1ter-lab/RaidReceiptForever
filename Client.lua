local addon,R=...
local f=CreateFrame("Frame")
local contexts,quote,payment={},nil,nil
local repairAPI=C_MerchantFrame
local repairCost=GetRepairAllCost or (repairAPI and repairAPI.GetRepairAllCost)
local deadline,first,ready,offline,dirty
local classes={[1]="potion",[2]="elixir",[3]="flask",[5]="food",[7]="bandage"}
local reagents={}
for _,id in ipairs({17020,17021,17026,17028,17029,17030,17031,17032,17033,17034,17035,17036,17037,17038,21177,5140,5565,6265,16583}) do reagents[id]=true end
local function public(v)
    if not issecretvalue or not issecretvalue(v) then return v end
end
local infoCache={}
local function describe(id)
    local data=infoCache[id]
    if not data then
        local _,_,_,_,_,class,sub=C_Item.GetItemInfoInstant(id)
        local _,spell=C_Item.GetItemSpell(id)
        data={class=class,sub=sub,spell=public(spell)}
        if class and data.spell then infoCache[id]=data end
    end
    local class,sub,spell=data.class,data.sub,data.spell
    local rule=R.c.rules[id]
    local cat=class==0 and (classes[sub] or "other") or class==6 and "ammo"
        or (class==5 or reagents[id]) and "reagent" or rule and "other"
    local limited
    if cat=="ammo" or cat=="reagent" then limited="limited" end
    if cat and spell and C_Item.GetItemCount then
        local units=public(C_Item.GetItemCount(id,false,false))
        local charges=public(C_Item.GetItemCount(id,false,true))
        if units and charges and charges>units then cat,limited="charges","limited" end
    end
    if not class or (cat and not spell and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(id)) then
        if C_Item.RequestLoadItemDataByID and not R.requested[id] then
            R.requested[id]=true
            C_Item.RequestLoadItemDataByID(id)
        end
    end
    if cat and rule~=false then return {cat=cat,limited=limited},spell end
    return nil,spell
end

local function inventory()
    if CursorHasItem and CursorHasItem() then return end
    local bags,meta,spells={},{},{}
    for b=0,NUM_BAG_SLOTS or 4 do
        for slot=1,C_Container.GetContainerNumSlots(b) do
            local v=C_Container.GetContainerItemInfo(b,slot)
            if v then
                local id,n=public(v.itemID),public(v.stackCount)
                if not id or not n or v.isLocked then return end
                bags[id]=(bags[id] or 0)+n
            end
        end
    end
    for id in pairs(bags) do
        local m,spell=describe(id)
        meta[id]=m
        if spell then
            if spells[spell]~=nil then spells[spell]=false else spells[spell]=id end
        end
    end
    return bags,meta,spells
end

local function bank()
    if not R.bankOpen or not C_Item.GetItemCount then return end
    local ids={}
    for _,list in ipairs({R.bags,R.c.bank,R.c.targets,R.c.rules}) do
        for id in pairs(list) do ids[id]=true end
    end
    for _,s in ipairs(R.c.history) do for id in pairs(s.items) do ids[id]=true end end
    local saved={}
    for id in pairs(ids) do
        local n=public(C_Item.GetItemCount(id,true,false,false,false))
        if n then saved[id]=math.max(0,n-(R.bags[id] or 0)) end
    end
    R.c.bank,R.c.bankTime=saved,time()
    R.bankFresh=true
end

local function schedule(delay)
    local t=GetTime()
    first=first or t
    deadline=math.min(t+(delay or .38),first+1.25)
end
local function sync(reason)
    local ok,bags,meta,spells=pcall(inventory)
    if not ok or not bags then
        R.bankFresh=false
        R.blocked="gap"
        first=nil
        schedule(1)
        return false
    end
    local s=R.c.active
    if offline and s then
        for id in pairs(s.checkpoint or {}) do
            if not R.meta[id] then
                local good,m=pcall(describe,id)
                if good then R.meta[id]=m end
                if (bags[id] or 0)~=(s.checkpoint[id] or 0) then s.partial=true end
            end
        end
    end
    R.reconcile(bags,GetTime(),offline and "gap" or (s and s.paused and "away") or reason or (next(contexts) and "transfer"))
    R.meta,R.spells=meta,spells
    first,deadline,offline=nil,nil,nil
    if R.bankOpen then R.bankFresh=false pcall(bank) end
    dirty=true
    return true
end
R.sync=sync

-- Remember where the group was when we joined, before entering.
local function joinedZones()
    local zones={}
    if not IsInRaid() or not GetRaidRosterInfo then return zones end
    for i=1,GetNumGroupMembers() do
        local _,_,_,_,_,_,zone,online=GetRaidRosterInfo(i)
        if public(online) and public(zone) and not UnitIsUnit("raid"..i,"player") then zones[zone]=true end
    end
    return zones
end

local function location()
    local name,kind,diff,_,_,_,_,map=GetInstanceInfo()
    if kind~="raid" and kind~="party" then return GetRealZoneText(),"world:"..GetRealZoneText() end
    local lock,late
    if GetNumSavedInstances and GetSavedInstanceInfo then
        for i=1,GetNumSavedInstances() do
            local zone,id,_,d,locked,_,_,_,_,_,_,progress=GetSavedInstanceInfo(i)
            if zone==name and d==diff and locked then
                lock=id
                late=progress and progress>0
                break
            end
        end
    end
    if IsEncounterInProgress and public(IsEncounterInProgress()) then late=true end
    return name,kind..":"..tostring(map or name)..":"..tostring(diff),kind,lock,late
end
local function zoneCheck()
    if not ready then return end
    if not sync() then C_Timer.After(2,zoneCheck) return end
    local name,key,kind,lock,late=location()
    local c=R.c
    local s=c.active
    local auto=(kind=="raid" and not c.noRaid) or (kind=="party" and c.dungeons)
    if c.closed~=key then c.closed=nil end
    if s and not s.manual then
        if s.key==key and s.lock and lock and s.lock~=lock then
            R.finish()
            s=nil
        elseif s.key~=key then
            if not s.paused then s.paused=time() end
        elseif s.paused and (not lock or lock~=s.lock) then
            s.waiting=true
        else
            s.paused,s.waiting=nil,nil
            s.lock=s.lock or lock
        end
    end
    if s and not s.manual and s.key==key and late and not s.encounter and not s.lockAtStart then
        s.partial=true
    end
    if not s and auto and not c.closed then
        R.start(name,key,late or R.loginInside or (R.joinedLate and R.joinedLate[name]) or false,false,lock)
        R.joinedLate=nil
        c.active.lockAtStart=lock
    end
    R.loginInside=false
    dirty=true
end
function R.action(action)
    if not sync() then return false end
    local name,key,kind,lock,late=location()
    local c=R.c
    if action=="start" then
        R.start(name,key,late or false,true,lock)
    elseif action=="finish" then
        R.finish()
        c.closed=key
    elseif c.active then
        local s=c.active
        s.paused,s.waiting=nil,nil
        if s.key~=key then s.manual=true s.partial=true end
        if s.lock and lock and s.lock~=lock then s.partial=true end
    end
    return true
end

local function refreshQuote()
    if not contexts.merchant or not repairCost or not GetMoney then return end
    local price=public(repairCost())
    local balance=public(GetMoney())
    quote=price and balance and {cost=price,gold=balance,session=R.c.active}
end
local function repair(guild)
    local s=R.c.active
    payment=nil
    if issecretvalue and issecretvalue(guild) then quote=nil return end
    if not guild and quote and quote.cost>0 and s and s==quote.session and not s.paused then
        payment=quote
        payment.at=GetTime()
    end
    quote=nil
end
local function settle()
    local p=payment
    refreshQuote()
    if not p then return end
    if GetTime()-p.at>1.5 or not quote or p.session~=quote.session then payment=nil
    elseif quote.cost==0 and p.gold-quote.gold==p.cost and not p.session.paused then
        p.session.repair=p.session.repair+p.cost
        payment=nil
        dirty=true
    end
end
local open={BANKFRAME_OPENED="bank",TRADE_SHOW="trade",MERCHANT_SHOW="merchant",MAIL_SHOW="mail",AUCTION_HOUSE_SHOW="ah"}
local close={BANKFRAME_CLOSED="bank",TRADE_CLOSED="trade",MERCHANT_CLOSED="merchant",MAIL_CLOSED="mail",AUCTION_HOUSE_CLOSED="ah"}
local function handle(_,event,...)
    if event=="PLAYER_LOGIN" then
        RaidReceiptForeverDB=RaidReceiptForeverDB or {}
        local realm=GetRealmName()
        local guid=public(UnitGUID("player"))
        local realmID=guid and guid:match("^Player%-(%d+)") or (GetRealmID and GetRealmID())
        local owner=guid or (UnitName("player").." - "..realm..tostring(realmID))
        R.init(RaidReceiptForeverDB,owner)
        R.display=UnitName("player")..(realm~="" and " - "..realm or realmID and tostring(realmID)~="0" and " - "..realmID or "")
        R.c.display=R.display
        R.bags,R.meta,R.spells,R.requested={},{},{},{}
        offline,ready,R.loginInside=true,true,true
        
        if hooksecurefunc then
            if RepairAllItems then hooksecurefunc("RepairAllItems",repair)
            elseif repairAPI and repairAPI.RepairAllItems then hooksecurefunc(repairAPI,"RepairAllItems",repair) end
        end
        R.setup()
        return
    end
    if not ready then return end
    if (event=="BAG_UPDATE" or event=="BAG_UPDATE_DELAYED") and not R.c.active
        and not R.bankOpen and not RaidReceiptForeverWindow:IsShown() then return end
    if event=="GROUP_JOINED" and not R.c.active then
        local ok,zones=pcall(joinedZones)
        R.joinedLate=ok and zones or nil
        return
    end
    if event=="PLAYER_ENTERING_WORLD" and offline and R.c.active then
        local _,reloaded=...
        if not reloaded then R.c.active.partial=true end
    end
    if event=="PLAYER_ENTERING_WORLD" or event=="ZONE_CHANGED_NEW_AREA" or event=="UPDATE_INSTANCE_INFO" then
        C_Timer.After(.65,zoneCheck)
    elseif event=="PLAYER_LOGOUT" then sync()
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then
        local unit,guid,spell=...
        if public(unit)=="player" and R.c.active and not R.c.active.paused then
            R.cast(public(guid),public(spell),GetTime())
            if next(R.casts) then schedule(.6) end
        end
    elseif open[event] or close[event] then
        local k=open[event] or close[event]
        contexts[k]=open[event] and true or nil
        R.bankOpen=contexts.bank
        if k=="bank" then R.bankFresh=false end
        R.blocked="transfer"
        if k=="merchant" then quote,payment=nil,nil refreshQuote() end
        schedule()
    elseif event=="PLAYER_MONEY" or event=="UPDATE_INVENTORY_DURABILITY" then
        if contexts.merchant then settle() end
    elseif event=="ITEM_DATA_LOAD_RESULT" then
        local id,success=...
        if public(success) and public(id) and R.requested[id] then R.requested[id]=nil schedule() end
    elseif event=="ENCOUNTER_END" then
        if R.c.active then R.c.active.encounter=true end
    elseif event=="PLAYER_REGEN_ENABLED" then dirty=true schedule()
    else schedule() end
end
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ZONE_CHANGED_NEW_AREA","PLAYER_LOGOUT",
    "GROUP_JOINED","UPDATE_INSTANCE_INFO","BAG_UPDATE_DELAYED","BAG_UPDATE","UNIT_SPELLCAST_SUCCEEDED","PLAYER_MONEY",
    "UPDATE_INVENTORY_DURABILITY","PLAYERBANKSLOTS_CHANGED","ITEM_DATA_LOAD_RESULT","PLAYER_REGEN_ENABLED","ENCOUNTER_END"}) do
    pcall(f.RegisterEvent,f,event)
end
for event in pairs(open) do pcall(f.RegisterEvent,f,event) end
for event in pairs(close) do pcall(f.RegisterEvent,f,event) end
f:SetScript("OnEvent",handle)
local elapsed=0
f:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    if elapsed<.15 or not ready then return end
    elapsed=0
    if deadline and GetTime()>=deadline then sync() end
    if dirty and not InCombatLockdown() then dirty=false R.refresh() end
end)
