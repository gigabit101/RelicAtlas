-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415602
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function umi(c) return c and c:IsCode(22702055) end
local function ocean(p)
 local c=D.GetFieldCard(p,LOCATION_FZONE,0)
 return c and c:IsFaceup() and c:IsOwner(p) and c:GetOriginalCode()==295517 and not c:IsDisabled()
end
local function daedalus(re,p)
 local h=re and re:GetHandler()
 if not h or not h:IsOwner(p) or not re:IsHasType(EFFECT_TYPE_IGNITION) then return false end
 local k=h:GetOriginalCodeRule()
 return k==37721209 or k==10485110
end
local function smallwater(c,p) return c:IsOwner(p) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsMonster() and c:GetLevel()>0 and c:GetLevel()<=4 and not c:IsType(TYPE_TOKEN) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local pending=false
reg(EVENT_TO_GRAVE,function(e,tp,eg)
 if used==D.GetTurnCount() then return end
 for c in eg:Iter() do
  if c:IsOwner(tp) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP)
  and (c:GetPreviousCodeOnField()==22702055 or umi(c)) and c:IsReason(REASON_COST) and c:GetReasonPlayer()==tp and daedalus(c:GetReasonEffect(),tp) then pending=true break end
 end
end)
reg(EVENT_CHAIN_END,function(e,tp)
 local ok=pending pending=false
 if not ok or used==D.GetTurnCount() then return end
 local g=D.GetMatchingGroup(function(c) return smallwater(c,tp) and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Relic.Show() if not D.SelectYesNo(tp,94) then return end
 D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND) local c=g:Select(tp,1,1,nil):GetFirst()
 if c and D.SendtoHand(c,tp,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then used=D.GetTurnCount() Relic.Flash() D.ConfirmCards(1-tp,c) end
end)
 end
end

-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415604
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function umi(c) return c and c:IsCode(22702055) end
local function ocean(p)
 local c=D.GetFieldCard(p,LOCATION_FZONE,0)
 return c and c:IsFaceup() and c:IsOwner(p) and c:GetOriginalCode()==295517 and not c:IsDisabled()
end
local function daedalus(re,p)
 local h=re and re:GetHandler()
 if not h or not h:IsOwner(p) or not re:IsHasType(EFFECT_TYPE_IGNITION) then return false end
 local k=h:GetOriginalCodeRule()
 return k==37721209 or k==10485110
end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local removed,paid={},{}
reg(EVENT_TO_GRAVE,function(e,tp,eg)
 for c in eg:Iter() do
  local source=c:GetReasonEffect()
  if c:IsOwner(tp) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP)
  and (c:GetPreviousCodeOnField()==22702055 or umi(c)) and c:IsReason(REASON_COST) and c:GetReasonPlayer()==tp and daedalus(source,tp) then paid[source]={id=c:GetCardID(),field=c:GetFieldID()} end
 end
end)
local function record(e,tp,eg)
 if used==D.GetTurnCount() then return end
 for c in eg:Iter() do
  local source=c:GetReasonEffect()
  if c:IsPreviousControler(1-tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp and daedalus(source,tp) then
   removed[source]=removed[source] or {} removed[source][c:GetCardID()]=true
  end
 end
end
for _,code in ipairs({EVENT_TO_GRAVE,EVENT_REMOVE,EVENT_DESTROYED}) do reg(code,record) end
reg(EVENT_CHAIN_END,function(e,tp)
 local gone,cost=removed,paid removed,paid={},{}
 if used==D.GetTurnCount() then return end
 local best,chosen=0,nil
 for source,ids in pairs(gone) do
  local n=0 for _ in pairs(ids) do n=n+1 end
  if n>best then best,chosen=n,source end
 end
 if best<2 then return end
 used=D.GetTurnCount() Relic.Flash() D.Recover(tp,math.min(1200,best*300),REASON_EFFECT)
 local rec=cost[chosen]
 if rec and D.GetFlagEffect(tp,0x5241560a)>0 and D.GetFlagEffect(tp,0x5241561a)==0 then
  local g=D.GetMatchingGroup(function(c) return c:IsOwner(tp) and c:GetCardID()==rec.id and c:GetFieldID()==rec.field and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) end,tp,LOCATION_GRAVE,0,nil)
  if #g>0 then
   Relic.Show() if D.SelectYesNo(tp,94) then local c=g:GetFirst()
    if c and D.SendtoHand(c,tp,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then D.RegisterFlagEffect(tp,0x5241561a,0,0,1) Relic.Flash() D.ConfirmCards(1-tp,c) end
   end
  end
 end
end)
 end
end

Duel.RegisterFlagEffect(0,0x5241560a,0,0,1)
