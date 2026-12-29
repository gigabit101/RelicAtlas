-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415307
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=false
local released,destroyed={},{}
local function order(re,p)
 local h=re and re:GetHandler()
 return h and h:GetOriginalCodeRule()==78986941 and h:IsOwner(p) and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandlerPlayer()==p
end
reg(EVENT_TO_GRAVE,function(e,tp,eg,ep,ev,re,r,rp)
 if used then return end
 for c in eg:Iter() do
  local source=c:GetReasonEffect()
  if order(source,tp) and c:IsOwner(tp) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
     and c:IsPreviousTypeOnField(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN) and not piece(c)
     and c:IsReason(REASON_RELEASE) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp then
   released[source]={cid=c:GetCardID(),field=c:GetFieldID()}
  end
 end
end)
reg(EVENT_DESTROYED,function(e,tp,eg)
 if used then return end
 for c in eg:Iter() do
  local source=c:GetReasonEffect()
  if order(source,tp) and c:IsPreviousControler(1-tp) and c:IsPreviousLocation(LOCATION_MZONE)
    and c:IsReason(REASON_EFFECT) and c:IsReason(REASON_DESTROY) and c:GetReasonPlayer()==tp then destroyed[source]=true end
 end
end)
reg(EVENT_CHAIN_END,function(e,tp)
 local records,done=released,destroyed released,destroyed={},{}
 if used then return end
 local valid={}
 for source,record in pairs(records) do if done[source] then valid[record.cid]=record.field end end
 local g=D.GetMatchingGroup(function(c)
  return c:IsOwner(tp) and valid[c:GetCardID()]==c:GetFieldID() and c:IsAbleToHand()
   and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
 end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Relic.Show() D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=g:Select(tp,1,1,nil):GetFirst()
 if c and D.SendtoHand(c,tp,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
  used=true Relic.Flash() D.ConfirmCards(1-tp,c)
  if D.GetFlagEffect(tp,0x5241530c)>0 and D.GetLocationCount(tp,LOCATION_MZONE)>0
    and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) then
   Relic.Show()
   if D.SelectYesNo(tp,94) and c:IsLocation(LOCATION_HAND)
    and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) then
    if D.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)>0 then Relic.Flash() end
   end
  end
 end
end)
 end
end

-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415308
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function normal(c) return c:IsMonster() and c:IsType(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN) and c:IsLevelBelow(4) and not piece(c) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_DRAW,function(e,tp,eg,ep,ev,re,r,rp)
 if used==D.GetTurnCount() or ep~=tp or rp~=tp or D.GetTurnPlayer()~=tp or not re or #eg==0 then return end
 local h=re:GetHandler()
 if not h or h:GetOriginalCodeRule()~=35762283 or not h:IsOwner(tp) or re:GetCode()~=EVENT_DRAW then return end
 local extra=Effect.GlobalEffect() extra:SetDescription(91) extra:SetType(EFFECT_TYPE_FIELD)
 extra:SetCode(EFFECT_EXTRA_SUMMON_COUNT) extra:SetTargetRange(LOCATION_HAND|LOCATION_MZONE,0)
 extra:SetTarget(function(_,c) return normal(c) end)
 extra:SetReset(RESET_PHASE|PHASE_END) D.RegisterEffect(extra,tp)
 used=D.GetTurnCount() Relic.Flash()
end)
 end
end

-- Fusion-exclusive availability flag. Base effects share a once-per-duel guard.
do
 if Duel.GetFlagEffect(0,0x5241530c)==0 then Duel.RegisterFlagEffect(0,0x5241530c,0,0,1) end
end
