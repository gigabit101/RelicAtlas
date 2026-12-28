-- Relic Atlas: Ivory Restoration.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414C01)==0 then
  Duel.RegisterFlagEffect(0,0x52414C01,0,0,1)
  local used=-1
  local pending={}
  local busy=false
  local function eligible(c,p)
   return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() and c:IsOwner(p)
     and (c:GetOriginalCode()==89631139 or c:IsOriginalCodeRule(89631139))

  end
  local function reward(p)
   local candidates=pending
   pending={}
   if busy or used==D.GetTurnCount() or not next(candidates) then return end
   local g=D.GetMatchingGroup(function(c)
    return eligible(c,p) and c:IsAbleToGrave() and candidates[c:GetCardID()]==c:GetFieldID()
   end,p,LOCATION_REMOVED,0,nil)
   if #g==0 then return end
   local c
   if #g==1 then c=g:GetFirst()
   else
    Relic.Show()
    D.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
    c=g:Select(p,1,1,nil):GetFirst()
   end
   if not c then return end
   busy=true
   local moved=D.SendtoGrave(c,REASON_EFFECT)
   busy=false
   if moved>0 and c:IsLocation(LOCATION_GRAVE) then
    used=D.GetTurnCount()
    Relic.Flash()
   end
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_REMOVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if busy or used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if eligible(c,tp) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_COST)
       and c:GetReasonPlayer()==1-tp then
     pending[c:GetCardID()]=c:GetFieldID()
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_CHAIN_END)
  f:SetOperation(function(e,tp) reward(tp) end)
  Duel.RegisterEffect(f,0)
 end
end

-- Relic Atlas: Ascendant Stone.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414C02)==0 then
  Duel.RegisterFlagEffect(0,0x52414C02,0,0,1)
  local boosts={}
  local mark=0x52414C12
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   for c in eg:Iter() do
    if c:IsFaceup() and c:IsControler(tp) and c:IsSummonPlayer(tp)
       and c:IsType(TYPE_SYNCHRO) and c:IsSetCard(0xDD) and c:IsSummonType(SUMMON_TYPE_SYNCHRO) then
     local stone=false
     for mat in c:GetMaterial():Iter() do
      local code=mat:GetOriginalCode()
      if code==79814787 or code==71039903 or mat:IsOriginalCodeRule(79814787,71039903) then stone=true break end
     end
     local id=c:GetCardID()
     local field=c:GetRealFieldID()
     if stone and c:GetFlagEffect(mark)==0 then
      local boost=Effect.CreateEffect(c)
      boost:SetType(EFFECT_TYPE_SINGLE)
      boost:SetCode(EFFECT_UPDATE_ATTACK)
      boost:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
      boost:SetValue(700)
      boost:SetReset(RESET_EVENT|RESETS_STANDARD)
      c:RegisterEffect(boost)
      c:RegisterFlagEffect(mark,RESET_EVENT|RESETS_STANDARD,0,1)
      boosts[id]={card=c,field=field,turn=D.GetTurnCount(),boost=boost}
      Relic.Flash()
     end
    end
   end
  end)
  Duel.RegisterEffect(e,0)
  local expiry=Effect.GlobalEffect()
  expiry:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  expiry:SetCode(EVENT_PHASE+PHASE_END)
  expiry:SetCountLimit(1)
  expiry:SetOperation(function(e,tp)
   if D.GetTurnPlayer()~=tp then return end
   for id,data in pairs(boosts) do
    local c=data.card
    if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or c:GetRealFieldID()~=data.field or c:GetFlagEffect(mark)==0 then
     boosts[id]=nil
    elseif D.GetTurnCount()>data.turn then
     data.boost:Reset()
     c:ResetFlagEffect(mark)
     boosts[id]=nil
    end
   end
  end)
  Duel.RegisterEffect(expiry,0)
 end
end
