-- Relic Atlas: Hope's Toll.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414E01)==0 then
  Duel.RegisterFlagEffect(0,0x52414E01,0,0,1)
  local used=-1
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_ATTACK_DISABLED)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() or rp~=tp or not re then return end
   local c=re:GetHandler()
   if not c or not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or not c:IsControler(tp)
      or not c:IsType(TYPE_XYZ) or not (c:IsSetCard(0x107f) or c:GetOriginalCode()==21521304) then return end
   local attacker=D.GetAttacker()
   if not attacker or not attacker:IsControler(1-tp) or not eg or not eg:IsContains(attacker) then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.Recover(tp,600,REASON_EFFECT)
  end)
  Duel.RegisterEffect(e,0)
 end
end

-- Onomat Spare: recover an exact Onomat detached to pay its own Utopia effect.
do
 if Duel.GetFlagEffect(0,0x52414E02)==0 then
  Duel.RegisterFlagEffect(0,0x52414E02,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local overlay,pending={},{}
  local function utopia(c)
   return c and c:IsFaceup() and c:IsType(TYPE_XYZ)
    and (c:IsSetCard(0x107f) or c:GetOriginalCode()==21521304)
  end
  local function eligible(c,tp)
   return c:IsLocation(LOCATION_GRAVE) and c:IsOwner(tp)
    and c:IsOriginalType(TYPE_MONSTER) and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN)
    and (c:IsSetCard(0x54) or c:IsSetCard(0x59) or c:IsSetCard(0x82) or c:IsSetCard(0x8f) or c:IsSetCard(0x139))
    and c:IsAbleToHand()
  end
  local function snapshot(tp)
   local seen={}
   for host in D.GetMatchingGroup(utopia,tp,LOCATION_MZONE,0,nil):Iter() do
    for m in host:GetOverlayGroup():Iter() do seen[m:GetCardID()]={host=host,field=host:GetFieldID()} end
   end
   overlay=seen
  end
  local function reward(tp)
   local claims=pending
   pending={}
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(function(c)
    local p=claims[c:GetCardID()]
    return eligible(c,tp) and p and p.resolved and p.field==c:GetFieldID()
   end,tp,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    used=D.GetTurnCount()
    D.ConfirmCards(1-tp,c)
    Relic.Flash()
   end
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_ADJUST,function(e,tp) snapshot(tp) end)
  register(EVENT_SPSUMMON_SUCCESS,function(e,tp) snapshot(tp) end)
  register(EVENT_MOVE,function(e,tp,eg)
   for c in eg:Iter() do
    if c:IsLocation(LOCATION_OVERLAY) then
     local h=c:GetOverlayTarget()
     overlay[c:GetCardID()]=utopia(h) and h:IsControler(tp) and {host=h,field=h:GetFieldID()} or nil
    end
   end
  end)
  register(EVENT_TO_GRAVE,function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    local re=c:GetReasonEffect()
    local h=re and re:GetHandler()
    local source=overlay[c:GetCardID()]
    if eligible(c,tp) and c:IsPreviousLocation(LOCATION_OVERLAY) and c:IsReason(REASON_COST)
      and c:GetReasonPlayer()==tp and h and source and source.host==h and source.field==h:GetFieldID() and utopia(h)
      and h:IsControler(tp) and re:IsActivated() then
     pending[c:GetCardID()]={effect=re,field=c:GetFieldID()}
    end
   end
  end)
  register(EVENT_CHAINING,function(e,tp,eg,ep,ev,re,r,rp)
   if rp~=tp then return end
   for _,p in pairs(pending) do if p.effect==re and not p.link then p.link=ev end end
  end)
  register(EVENT_CHAIN_SOLVED,function(e,tp,eg,ep,ev,re)
   for _,p in pairs(pending) do if p.effect==re and p.link==ev then p.resolved=true end end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
