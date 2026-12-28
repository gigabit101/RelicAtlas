-- Relic Atlas: United Elements.
-- A diverse-Attribute Fusion Summon earns one shield for THIS turn.
-- The shield lets the opponent select the monster, then makes it immune
-- to that specific targeting effect, without negating the rest of the chain.
do
 if Duel.GetFlagEffect(0,0x52414804)==0 then
  Duel.RegisterFlagEffect(0,0x52414804,0,0,1)
  local flag=0x52414851
  local function register(code,op)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(op)
   Duel.RegisterEffect(e,0)
  end
  local function diverse(c)
   local original=nil
   for mat in c:GetMaterial():Iter() do
    local attr=mat:GetOriginalAttribute()
    if attr and attr~=0 then
     if original and original~=attr then return true end
     original=attr
    end
   end
   return false
  end
  register(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
   for c in eg:Iter() do
    if c:IsFaceup() and c:IsControler(0) and c:IsSummonPlayer(0)
      and c:IsType(TYPE_FUSION) and c:IsSetCard(0x3008)
      and c:IsSummonType(SUMMON_TYPE_FUSION) and diverse(c) then
     c:ResetFlagEffect(flag)
     c:RegisterFlagEffect(flag,RESET_EVENT|RESETS_STANDARD|RESET_CONTROL|RESET_PHASE|PHASE_END,0,1)
    end
   end
  end)
  register(EVENT_CHAINING,function(e,tp,eg,ep,ev,re,r,rp)
   if rp~=1 or not re or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return end
   local targets=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
   if not targets then return end
   local flashed=false
   for c in targets:Iter() do
    if c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(0)
      and c:GetFlagEffect(flag)>0 then
     c:ResetFlagEffect(flag)
     local immune=Effect.CreateEffect(c)
     immune:SetType(EFFECT_TYPE_SINGLE)
     immune:SetCode(EFFECT_IMMUNE_EFFECT)
     immune:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
     immune:SetValue(function(e,te) return te==re end)
     immune:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_CONTROL|RESET_CHAIN)
     c:RegisterEffect(immune)
     flashed=true
    end
   end
   if flashed then Relic.Flash() end
  end)
 end
end
