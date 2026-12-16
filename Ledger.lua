local _, R = ...
local function newCharacter()
    return {history={}, bank={}, rules={}, targets={}, prices={}, mode=1, reserve=0}
end

function R.init(db, owner)
    db.characters = db.characters or {}
    db.limit = db.limit or 50
    local c = db.characters[owner] or newCharacter()
    for k,v in pairs(newCharacter()) do if c[k]==nil then c[k]=v end end
    db.characters[owner]=c
    if (db.version or 0)<1 then
        for _,char in pairs(db.characters) do
            char.history=char.history or {}
            for _,run in ipairs(char.history) do
                run.repair=run.repair or 0
                run.items=run.items or {}
                for _,item in pairs(run.items) do
                    item.unknown=item.unknown or 0
                    item.reasons=item.reasons or {}
                    item.count=item.count or 0
                    item.cat=item.cat or "other"
                end
            end
        end
        db.version=1
    end
    R.db,R.owner,R.c=db,owner,c
    R.reset()
end

function R.reset()
    R.casts,R.seen={}, {}
    R.blocked=nil
end

function R.start(zone,key,partial,manual,lock)
    if R.c.active then return end
    R.reset()
    R.c.active={zone=zone,key=key,start=time(),partial=partial,manual=manual,
        lock=lock,items={},repair=0,checkpoint=R.bags or {}}
end

function R.trim(c)
    while #c.history>R.db.limit do table.remove(c.history) end
end

function R.finish()
    local c=R.c
    local s=c.active
    if not s then return end
    s.stop=time()
    s.checkpoint=nil
    table.insert(c.history,1,s)
    c.active=nil
    R.trim(c)
    R.reset()
end

function R.price(id)
    local p=R.c.prices[id]
    if p then return p end
    local api=Auctionator and Auctionator.API and Auctionator.API.v1
    if api and type(api.GetAuctionPriceByItemID)=="function" then
        local ok,v=pcall(api.GetAuctionPriceByItemID,"RaidReceiptForever",id)
        if ok and type(v)=="number" and v>0 then return {value=math.floor(v),source="auction"} end
    end
end

-- Only a unique use spell on an eligible item can be matched.
function R.cast(guid,spell,now)
    if not guid or guid=="" or not spell or R.seen[guid] then return end
    local id=R.spells[spell]
    if not id or not R.meta[id] or R.meta[id].limited then return end
    R.seen[guid]=now
    local q=R.casts[id] or {}
    q[#q+1]=now
    R.casts[id]=q
end

function R.record(id,n,reason)
    local s=R.c.active
    local m=R.meta[id]
    if not s or not m or n<=0 then return end
    local row=s.items[id] or {count=0,unknown=0,reasons={},cat=m.cat}
    s.items[id]=row
    if reason then
        row.unknown=row.unknown+n
        row.reasons[reason]=(row.reasons[reason] or 0)+n
    else
        if row.count==0 then row.price=R.price(id) end
        row.count=row.count+n
    end
end

function R.reconcile(nextBags,now,reason)
    local s=R.c.active
    if s then
        for id,old in pairs(s.checkpoint or {}) do
            local loss=old-(nextBags[id] or 0)
            local m=R.meta[id]
            if loss>0 and m then
                local hits=0
                for _,at in ipairs(R.casts[id] or {}) do
                    if now-at<=2 then hits=hits+1 end
                end
                local why=reason or R.blocked or m.limited
                if not why and hits~=loss then why=hits==0 and "noCast" or "mismatch" end
                R.record(id,loss,why)
            end
        end
        s.checkpoint=nextBags
    end
    R.bags=nextBags
    R.casts,R.blocked={},nil
    for guid,t in pairs(R.seen) do if now-t>60 then R.seen[guid]=nil end end
end

function R.totals(s)
    local n,u,cost,known,lines=0,0,0,0,0
    for _,v in pairs(s.items) do
        n,u=n+v.count,u+v.unknown
        if v.count>0 then
            lines=lines+1
            if v.price then cost,known=cost+v.price.value*v.count,known+1 end
        end
    end
    return n,u,cost,known,lines
end

function R.plan(key)
    local c=R.c
    local goals,used={},0
    if c.mode==3 then
        for id,n in pairs(c.targets) do goals[id]=n end
    else
        for _,s in ipairs(c.history) do
            if not s.partial and s.key==key then
                used=used+1
                for id,v in pairs(s.items) do
                    if v.count>0 then goals[id]=(goals[id] or 0)+v.count end
                end
                if used==(c.mode==1 and 1 or 5) then break end
            end
        end
    end
    local rows,total,known,lines={},0,0,0
    for id,n in pairs(goals) do
        if c.rules[id]~=false then
            local goal=math.ceil(n*(100+c.reserve)/(100*math.max(1,used)))
            local have=R.bags[id] or 0
            local need=math.max(0,goal-have)
            local bank=c.bank[id] or 0
            local take=R.bankOpen and R.bankFresh and math.min(need,bank) or 0
            local buy=need-take
            local p=R.price(id)
            if buy>0 then
                lines=lines+1
                if p then total,known=total+buy*p.value,known+1 end
            end
            rows[#rows+1]={id=id,goal=goal,have=have,bank=bank,take=take,buy=buy,price=p}
        end
    end
    table.sort(rows,function(a,b) return a.id<b.id end)
    return rows,total,known,lines,used
end
