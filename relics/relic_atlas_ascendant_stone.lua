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
