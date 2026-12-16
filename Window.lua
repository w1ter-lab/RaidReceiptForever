local addon,R=...
local T=R.t
local W,H=760,536
local bronze={.53,.37,.18}
local panel={.09,.105,.13}
local ink={.037,.044,.059}
local gold={1,.8,.44}
local white={.94,.93,.87}
local muted={.69,.75,.81}
local green={.52,.88,.71}
local f,mini,tab,offset,selected,detail,confirm,copy,notice
local labels,buttons,blocks,fields={},{},{},{}
local nl,nb,nr
local filters={date=1}
local planKey
local draw
local function rect(parent,x,y,w,h,color,layer)
    local a=parent:CreateTexture(nil,layer or "BACKGROUND")
    a:SetPoint("TOPLEFT",x,-y)
    a:SetSize(w,h)
    a:SetColorTexture(unpack(color))
    return a
end
local function box(x,y,w,h,col)
    nr=nr+1
    local a=blocks[nr] or rect(f,x,y,w,h,col,"BORDER")
    blocks[nr]=a
    a:ClearAllPoints()
    a:SetPoint("TOPLEFT",x,-y)
    a:SetSize(w,h)
    a:SetDrawLayer("BORDER",0)
    a:SetTexCoord(0,1,0,1)
    a:SetColorTexture(unpack(col))
    a:Show()
    return a
end
local function label(x,y,w,value,color,size,align)
    nl=nl+1
    local a=labels[nl] or f:CreateFontString(nil,"ARTWORK","GameFontNormal")
    labels[nl]=a
    a:ClearAllPoints()
    a:SetPoint("TOPLEFT",x,-y)
    a:SetSize(w,math.max(22,(size or 14)+7))
    a:SetFont(STANDARD_TEXT_FONT,size or 14,"")
    a:SetJustifyH(align or "LEFT")
    a:SetWordWrap(false)
    a:SetTextColor(unpack(color or white))
    a:SetText(value)
    if a:IsTruncated() and (size or 14)>12 then a:SetFont(STANDARD_TEXT_FONT,(size or 14)-2,"") end
    a:Show()
    return a
end
local function button(x,y,w,h,text,fn,accent,tip,quiet)
    nb=nb+1
    local b=buttons[nb]
    if not b then
        b=CreateFrame("Button",nil,f)
        buttons[nb]=b
        b.fill=rect(b,0,0,1,1,panel)
        b.fill:SetAllPoints()
        b.glow=b:CreateTexture(nil,"HIGHLIGHT")
        b.glow:SetAllPoints()
        b.glow:SetColorTexture(1,.79,.42,.12)
        b.title=b:CreateFontString(nil,"ARTWORK","GameFontNormal")
        b.title:SetPoint("CENTER")
        b.title:SetWordWrap(false)
        b:SetScript("OnEnter",function(self)
            if self.tip and (self.title:IsTruncated() or self.tip~=self.title:GetText()) then
                GameTooltip:SetOwner(self,"ANCHOR_CURSOR")
                GameTooltip:SetText(self.tip,1,.88,.64,true)
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT",x,-y)
    b:SetSize(w,h)
    b.fill:SetColorTexture(unpack(accent and {.26,.19,.105} or panel))
    b.fill:SetShown(not quiet)
    b.title:SetSize(w-8,h)
    b.title:SetTextColor(unpack(accent and gold or white))
    b.title:SetFont(STANDARD_TEXT_FONT,14,"")
    b.title:SetText(text)
    if b.title:IsTruncated() or b.title:GetStringWidth()>w-9 then b.title:SetFont(STANDARD_TEXT_FONT,12,"") end
    b.tip=tip or text
    b:SetScript("OnClick",fn)
    b:Show()
    return b
end
local function input(i,x,y,w)
    local e=fields[i]
    if not e then
        e=CreateFrame("EditBox",nil,f,"InputBoxTemplate")
        e:SetAutoFocus(false)
        e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
        fields[i]=e
    end
    e:ClearAllPoints()
    e:SetPoint("TOPLEFT",x,-y)
    e:SetSize(w,30)
    e:Show()
    return e
end
local function name(id)
    local n,link=C_Item.GetItemInfo(id)
    if not n and not R.requested[id] and C_Item.RequestLoadItemDataByID then
        R.requested[id]=true
        C_Item.RequestLoadItemDataByID(id)
    end
    return n or T("id",id),link
end
local function item(id,y,w)
    local icon=box(25,y+5,28,28,white)
    icon:SetDrawLayer("ARTWORK",1)
    icon:SetTexture(C_Item.GetItemIconByID(id) or 134400)
    icon:SetTexCoord(.07,.93,.07,.93)
    label(64,y+8,w,(name(id)))
end
local function tooltip(id,price)
    local n,link=name(id)
    return (link or n).." • "..price
end
local function money(v,plain)
    if v==nil then return T("missing") end
    if not plain then
        local g,s,c=math.floor(v/10000),math.floor(v/100)%100,v%100
        return (g>0 and g.."|TInterface\\MoneyFrame\\UI-GoldIcon:13:13:1:0|t " or "")
            ..((s>0 or g>0) and s.."|TInterface\\MoneyFrame\\UI-SilverIcon:13:13:1:0|t " or "")
            ..c.."|TInterface\\MoneyFrame\\UI-CopperIcon:13:13:1:0|t"
    end
    return string.format(T("coins"),math.floor(v/10000),math.floor(v/100)%100,v%100)
end
local function stamp(t) return t and date(T("stamp"),t) or T("never") end
local function source(p)
    if not p then return T("missing") end
    return T(p.source)..(p.at and " • "..stamp(p.at) or "")
end
local function switch(i)
    tab,offset,selected,detail,confirm,copy,notice=i,0,nil,nil,nil,nil,nil
    draw()
end
local function cycle(list,current)
    for i,v in ipairs(list) do if v==current then return list[i%#list+1] end end
    return list[1]
end
local function list(rows,top,count,render,empty)
    offset=math.max(0,math.min(offset,math.max(0,#rows-count)))
    if #rows==0 then label(20,top+34,720,T(empty),muted,16,"CENTER") end
    for i=1,math.min(count,#rows-offset) do
        local y=top+(i-1)*41
        box(18,y,724,38,i%2==1 and panel or {.066,.077,.095})
        render(rows[i+offset],y)
    end
    if #rows>count then
        local h=count*41
        box(746,top+offset*h/#rows,3,h*count/#rows,bronze)
        label(552,505,184,T("amount",offset+count,#rows),muted,12,"RIGHT")
    end
end
local function card(x,title,value,col)
    box(x,143,236,68,panel)
    box(x,143,236,2,bronze)
    label(x+12,149,212,T(title),muted,13)
    local a=label(x+12,173,212,value,col or gold,23)
    if a:IsTruncated() or a:GetStringWidth()>210 then a:SetFont(STANDARD_TEXT_FONT,16,"") end
end
local function state(s) return T(s.partial and "partial" or "full") end
local function duration(s)
    local d=math.max(0,(s.stop or time())-s.start)
    return T("duration",math.floor(d/3600),math.floor(d/60)%60,d%60)
end
local function receiptText(s)
    local n,u,c,k,l=R.totals(s)
    local lines={s.zone.." • "..stamp(s.start).." • "..state(s).." • "..duration(s),
        T("pair",T("used"),n),T("pair",T("unknown"),u),T("pair",T("repair"),money(s.repair,true)),
        T("pair",T("value"),money(k>0 and c or nil,true)).." • "..T("priced",k,l)}
    for id,v in pairs(s.items) do
        if v.count>0 then lines[#lines+1]=T("line",name(id),v.count,money(v.price and v.price.value*v.count,true)).." • "..source(v.price) end
        if v.unknown>0 then lines[#lines+1]=T("line",name(id),v.unknown,T("unknown")) end
    end
    return table.concat(lines,"\n")
end
local function act(key)
    return function()
        local old=R.c.active
        if not R.action(key) then notice="busy" draw() return end
        offset,notice=0,nil
        if key=="finish" then selected=old filters.owner=R.owner end
        draw()
    end
end
local function receipt()
    local s=selected or R.c.active
    if not s then
        label(36,188,688,T("idle"),gold,25,"CENTER")
        label(32,231,696,T(R.c.noRaid and "manualHint" or "hint"),muted,15,"CENTER")
        button(285,292,190,40,T("start"),act("start"),true)
        return
    end
    if copy then
        label(22,108,540,T("copyTip"),gold,16)
        button(606,105,130,30,T("cancel"),function() copy=nil draw() end)
        box(20,151,720,350,panel)
        R.scroll:Show()
        copy:Show()
        copy:SetText(receiptText(s))
        copy:SetFocus()
        copy:HighlightText()
        return
    end
    label(20,94,347,s.zone,gold,18)
    local status=selected and stamp(s.start) or T(s.paused and "paused" or "active")
    label(20,117,s.paused and 320 or 460,status.." • "..duration(s).." • "..state(s),s.paused and gold or green,13)
    button(18,94,320,23,"",function() end,false,s.zone.." • "..status,true)
    if selected then
        button(474,99,130,32,T("history"),function() selected=nil offset=0 draw() end)
    else
        if s.paused then button(345,94,122,26,T("resume"),act("resume"),true) end
        button(474,99,130,32,T("finish"),act("finish"),true)
    end
    button(612,99,130,32,T("copy"),function() copy=R.copy draw() end)
    local n,u,c,k,l=R.totals(s)
    card(18,"used",n,green)
    card(262,"repair",money(s.repair))
    card(506,"value",money(k>0 and c or nil))
    label(20,216,240,T("pair",T("unknown"),u),u>0 and gold or muted,13)
    label(266,216,230,T("priced",k,l),muted,13)
    if s.partial then label(20,505,520,T("partialHint"),gold,12) end
    local rows={}
    for id in pairs(s.items) do rows[#rows+1]=id end
    table.sort(rows)
    label(26,244,222,T("item"),gold,13)
    label(260,244,118,T("cat"),gold,13)
    label(379,244,105,T("used"),gold,12,"RIGHT")
    label(488,244,132,T("unknown"),gold,12,"RIGHT")
    label(621,244,112,T("unit"),gold,12,"RIGHT")
    list(rows,269,5,function(id,y)
        local v=s.items[id]
        item(id,y,190)
        label(260,y+8,118,T(v.cat),muted,13)
        label(380,y+8,104,v.count,green,15,"RIGHT")
        label(492,y+8,128,v.unknown,gold,14,"RIGHT")
        label(623,y+8,110,v.price and money(v.price.value) or T("zero"),white,12,"RIGHT")
        button(18,y,724,38,"",function() detail={id=id,row=v} draw() end,false,tooltip(id,source(v.price)),true)
    end,"empty")
end
local function details()
    local id,v=detail.id,detail.row
    item(id,108,510)
    button(600,110,140,32,T("cancel"),function() detail=nil draw() end)
    label(25,164,710,T("join",T("id",id),T(v.cat or "plan")),muted)
    label(25,199,710,T("pair",T("unit"),money(v.price and v.price.value)).." • "..source(v.price),gold,16)
    if v.count then
        label(25,245,700,T("pair",T("used"),v.count).." • "..T("pair",T("unknown"),v.unknown),white,17)
        local y=284
        for why,n in pairs(v.reasons) do label(25,y,710,T("pair",n,T(why)),gold,14) y=y+29 end
    else
        label(25,249,710,T("pair",T("buy"),v.buy).." • "..money(v.price and v.price.value*v.buy),green,18)
    end
end
local function zones(c)
    local keys,names={},{}
    for _,s in ipairs(c.history) do
        if not names[s.key] then keys[#keys+1]=s.key names[s.key]=s.zone end
    end
    return keys,names
end
local function history()
    local owner=filters.owner or R.owner
    local c=R.db.characters[owner]
    if confirm then
        label(30,178,700,T("confirm"),gold,20,"CENTER")
        label(30,215,700,confirm.zone.." • "..stamp(confirm.start),white,16,"CENTER")
        button(202,284,170,36,T("cancel"),function() confirm=nil draw() end)
        button(386,284,170,36,T("delete"),function()
            for i,s in ipairs(c.history) do if s==confirm then table.remove(c.history,i) break end end
            confirm=nil filters.key=nil draw()
        end,true)
        return
    end
    local owners={}
    for k,char in pairs(R.db.characters) do if k==R.owner or #char.history>0 then owners[#owners+1]=k end end
    table.sort(owners)
    local keys,names=zones(c)
    table.insert(keys,1,"*")
    button(18,104,280,32,c.display or owner,function() filters.owner=cycle(owners,owner) filters.key=nil offset=0 draw() end)
    button(306,104,250,32,names[filters.key] or T("all"),function() filters.key=cycle(keys,filters.key or "*") offset=0 draw() end)
    button(564,104,178,32,T(({"dates","week","month"})[filters.date]),function() filters.date=filters.date%3+1 offset=0 draw() end)
    local rows,prev={},{}
    for _,s in ipairs(c.history) do
        if (not names[filters.key] or s.key==filters.key) and (filters.date==1 or time()-s.start<=86400*(filters.date==2 and 7 or 30)) then
            local n=R.totals(s)
            local p=prev[s.key]
            if p then p.diff=p.n-n end
            local r={s=s,n=n}
            rows[#rows+1]=r
            prev[s.key]=r
        end
    end
    label(25,150,310,T("run"),gold)
    label(379,150,110,T("used"),gold,13,"RIGHT")
    list(rows,180,8,function(r,y)
        local s=r.s
        label(26,y+8,170,s.zone)
        label(198,y+8,136,stamp(s.start),muted,13)
        label(332,y+8,115,state(s),s.partial and gold or green,12)
        label(446,y+8,40,r.n,white,15,"RIGHT")
        if r.diff then label(495,y+8,140,T("previous",T("diff",r.diff)),muted,12) end
        button(18,y,615,38,"",function() selected=s offset=0 draw() end,false,s.zone.." • "..duration(s),true)
        button(637,y+4,100,30,T("delete"),function() confirm=s draw() end)
    end,"noHistory")
end
local function plan()
    local c=R.c
    local keys,names=zones(c)
    if not names[planKey] then planKey=keys[1] end
    button(18,103,276,33,c.mode==3 and R.display or names[planKey] or T("all"),function()
        if c.mode~=3 then planKey=cycle(keys,planKey) offset=0 draw() end
    end)
    button(302,103,244,33,T(({"last","mean","manual"})[c.mode]),function() c.mode=c.mode%3+1 offset=0 draw() end,true)
    button(554,103,188,33,T("reserve",c.reserve),function() c.reserve=cycle({0,10,20,25,50,100},c.reserve) draw() end)
    local rows,total,k,l=R.plan(planKey)
    box(18,151,724,54,panel)
    label(31,167,200,T("value"),gold,15)
    label(240,165,296,l==0 and money(0) or money(k>0 and total or nil),white,20)
    label(541,167,184,T("priced",k,l),muted,14,"RIGHT")
    label(24,213,710,T("join",R.bankOpen and R.bankFresh and T("bank") or T("bankHint"),stamp(c.bankTime)),muted,13)
    label(26,242,228,T("item"),gold,13)
    local cols={"goal","have","bank","take","buy"}
    for i,key in ipairs(cols) do label(255+(i-1)*96,242,93,T(key),gold,13,"RIGHT") end
    list(rows,270,5,function(v,y)
        item(v.id,y,188)
        for i,key in ipairs(cols) do
            local val=v[key]
            if key=="bank" and not c.bank[v.id] then val=T("zero") end
            label(255+(i-1)*96,y+8,93,val,i==5 and green or white,15,"RIGHT")
        end
        button(18,y,724,38,"",function() detail={id=v.id,row=v} draw() end,false,tooltip(v.id,source(v.price)),true)
    end,"noPlan")
end

local function position()
    local db=R.db
    local scale=math.min(db.scale or 1,(UIParent:GetWidth()-14)/W,(UIParent:GetHeight()-14)/H)
    f:SetScale(scale)
    f:ClearAllPoints()
    f:SetPoint("CENTER",UIParent,"CENTER",db.x or 0,db.y or 0)
end
local function apply(mode)
    local c=R.c
    local text=fields[1]:GetText()
    local id=tonumber(text:match("item:(%d+)") or text:match("^%s*(%d+)%s*$") or "")
    local function read(i)
        local txt=fields[i]:GetText()
        if txt=="" then return nil end
        if not txt:match("^%d+$") or #txt>9 then return -1 end
        return tonumber(txt)
    end
    local goal,cost=read(2),read(3)
    if not id or id<1 or id>2147483647 or goal==-1 or cost==-1 then notice="invalid" draw() return end
    if mode~="save" then c.rules[id]=mode=="add" end
    if goal then c.targets[id]=goal>0 and goal or nil end
    if cost then c.prices[id]=cost>0 and {value=cost,source="manual",at=time()} or nil end
    for i=1,3 do fields[i]:SetText("") fields[i]:ClearFocus() end
    R.sync()
    notice="saved"
    draw()
end
local function settings()
    local c,db=R.c,R.db
    local function toggle(x,title,tableRef,key,invert)
        local on=tableRef[key]
        if invert then on=not on end
        button(x,108,234,32,T("pair",T(title),T(on and "on" or "off")),function()
            tableRef[key]=not tableRef[key]
            mini:SetShown(not db.hide)
            draw()
        end,on)
    end
    toggle(20,"raid",c,"noRaid",true)
    toggle(263,"dungeons",c,"dungeons")
    toggle(506,"mini",db,"hide",true)
    button(20,151,234,32,T("pair",T("language"),db.language or T("auto")),function()
        local lang=cycle({"auto",unpack(R.codes)},db.language or "auto")
        db.language=lang~="auto" and lang or nil
        draw()
    end)
    button(263,151,234,32,T("pair",T("limit"),db.limit),function()
        db.limit=cycle({10,25,50,100,200},db.limit)
        draw()
    end)
    button(506,151,45,32,"-",function() db.scale=math.max(.7,(db.scale or 1)-.05) position() draw() end)
    label(553,156,62,T("scale",math.floor(f:GetScale()*100+.5)),white,13,"CENTER")
    button(617,151,40,32,"+",function() db.scale=math.min(1.45,(db.scale or 1)+.05) position() draw() end)
    button(662,151,78,32,T("center"),function() db.scale,db.x,db.y=1,0,0 position() draw() end)
    box(20,200,720,1,bronze)
    label(24,214,278,T("input"),gold)
    label(316,214,134,T("goal"),gold)
    label(464,214,260,T("price"),gold)
    local itemField=input(1,28,239,264)
    itemField:SetScript("OnReceiveDrag",function(self)
        local kind,id=GetCursorInfo()
        if kind=="item" and type(id)=="number" then self:SetText(tostring(id)) ClearCursor() end
    end)
    input(2,320,239,110)
    input(3,468,239,256)
    label(24,272,710,T("help"),muted,13)
    for i,key in ipairs({"add","exclude","save"}) do
        button(20+(i-1)*243,302,234,32,T(key),function() apply(key) end,i==3)
    end
    local ids,rows={},{}
    for _,set in ipairs({c.targets,c.rules,c.prices}) do
        for id in pairs(set) do if not ids[id] then ids[id]=true rows[#rows+1]=id end end
    end
    table.sort(rows)
    list(rows,349,3,function(id,y)
        item(id,y,234)
        label(304,y+8,118,T(c.rules[id]==false and "exclude" or c.rules[id] and "add" or "auto"),muted)
        label(427,y+8,108,T("pair",T("goal"),c.targets[id] or T("zero")),white,13)
        label(540,y+8,186,money(c.prices[id] and c.prices[id].value),gold,13,"RIGHT")
        button(18,y,720,38,"",function()
            fields[1]:SetText(tostring(id))
            fields[2]:SetText(tostring(c.targets[id] or ""))
            fields[3]:SetText(tostring(c.prices[id] and c.prices[id].value or ""))
        end,false,(name(id)),true)
    end,"helpEmpty")
end

draw=function()
    if not f:IsShown() then return end
    for _,pool in ipairs({buttons,blocks,labels}) do for _,a in ipairs(pool) do a:Hide() end end
    if tab~=4 then for _,e in ipairs(fields) do e:ClearFocus() e:Hide() end end
    if not copy then R.scroll:Hide() R.copy:Hide() end
    nl,nb,nr=0,0,0
    label(23,11,460,"Raid Receipt Forever",gold,21)
    label(478,14,214,R.display,muted,12,"RIGHT")
    button(707,10,34,28,"X",function() f:Hide() end)
    for i,key in ipairs({"run","history","plan","settings"}) do
        button(18+(i-1)*182,51,178,32,T(key),function() switch(i) end,tab==i)
        if tab==i then box(18+(i-1)*182,84,178,2,bronze) end
    end
    if detail then details()
    elseif selected or tab==1 then receipt()
    elseif tab==2 then history()
    elseif tab==3 then plan()
    else settings() end
    if notice then label(22,484,516,T(notice),gold,13) end
end
R.refresh=function() if f and not copy then draw() end end
function R.setup()
    f=CreateFrame("Frame","RaidReceiptForeverWindow",UIParent)
    f:Hide()
    f:SetSize(W,H)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    rect(f,0,0,W,H,bronze)
    rect(f,2,2,W-4,H-4,ink,"BACKGROUND"):SetDrawLayer("BACKGROUND",1)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving)
    f:SetScript("OnDragStop",function()
        f:StopMovingOrSizing()
        local x,y=f:GetCenter()
        R.db.x,R.db.y=x-UIParent:GetWidth()/2/f:GetScale(),y-UIParent:GetHeight()/2/f:GetScale()
        position()
    end)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel",function(_,d) if not detail and not copy then offset=offset-d draw() end end)
    f:SetScript("OnHide",function() GameTooltip:Hide() R.copy:ClearFocus() for _,e in ipairs(fields) do e:ClearFocus() end end)
    f:SetScript("OnShow",function() if not R.c.active then R.sync() end position() draw() end)
    f:SetScript("OnUpdate",function(self,dt)
        self.elapsed=(self.elapsed or 0)+dt
        if self.elapsed>1 and tab==1 and R.c.active and not selected and not copy and not detail and not InCombatLockdown() then
            self.elapsed=0
            draw()
        end
    end)
    table.insert(UISpecialFrames,"RaidReceiptForeverWindow")
    R.scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate")
    R.scroll:SetPoint("TOPLEFT",32,-166)
    R.scroll:SetSize(675,313)
    R.copy=CreateFrame("EditBox",nil,R.scroll)
    R.scroll:SetScrollChild(R.copy)
    R.copy:SetSize(670,313)
    R.copy:SetFontObject(ChatFontNormal)
    R.copy:SetMultiLine(true)
    R.copy:SetAutoFocus(false)
    R.copy:SetScript("OnEscapePressed",function() copy=nil draw() end)
    R.copy:Hide()
    tab,offset=1,0
    local function toggle()
        if f:IsShown() then f:Hide()
        elseif not InCombatLockdown() then f:Show() end
    end
    mini=CreateFrame("Button","RaidReceiptForeverMinimap",Minimap)
    mini:SetSize(28,28)
    mini:SetPoint("CENTER",Minimap,"CENTER",-76,-67)
    mini:SetFrameStrata("MEDIUM")
    mini:SetNormalTexture("Interface\\Icons\\INV_Scroll_03")
    mini:GetNormalTexture():SetTexCoord(.07,.93,.07,.93)
    local ring=mini:CreateTexture(nil,"OVERLAY")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetSize(54,54)
    ring:SetPoint("TOPLEFT",-5,5)
    mini:SetScript("OnClick",toggle)
    mini:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:SetText("Raid Receipt Forever")
        local s=R.c.active
        GameTooltip:AddLine(s and T("pair",T(s.paused and "paused" or "used"),(R.totals(s))) or T("idle"))
        GameTooltip:Show()
    end)
    mini:SetScript("OnLeave",function() GameTooltip:Hide() end)
    mini:SetShown(not R.db.hide)
    SLASH_RAIDRECEIPTFOREVER1="/raidreceipt"
    SLASH_RAIDRECEIPTFOREVER2="/rrf"
    SlashCmdList.RAIDRECEIPTFOREVER=function(msg)
        if msg=="center" and not InCombatLockdown() then R.db.x,R.db.y,R.db.scale=0,0,1 position() f:Show()
        else toggle() end
    end
end
