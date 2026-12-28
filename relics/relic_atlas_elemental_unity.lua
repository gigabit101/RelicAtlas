-- Relic Atlas: Elemental Convergence.
do
 if Duel.GetFlagEffect(0,0x52414801)==0 then
  Duel.RegisterFlagEffect(0,0x52414801,0,0,1)
  local function hero(c)
   return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x3008) and c:GetOwner()==0
  end
  local function bonus()
   local attrs=0
   for c in Duel.GetMatchingGroup(hero,0,LOCATION_GRAVE,0,nil):Iter() do
    attrs=attrs|c:GetOriginalAttribute()
   end
   local n=0
   for _,attr in ipairs({ATTRIBUTE_EARTH,ATTRIBUTE_WATER,ATTRIBUTE_FIRE,ATTRIBUTE_WIND,ATTRIBUTE_LIGHT,ATTRIBUTE_DARK,ATTRIBUTE_DIVINE}) do
    if (attrs&attr)~=0 then n=n+1 end
   end
   return math.min(n*200,1200)
  end
  local function target(e,c)
   return c:IsFaceup() and c:IsType(TYPE_FUSION) and c:IsSetCard(0x3008)
  end
  for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD)
   e:SetCode(code)
   e:SetTargetRange(LOCATION_MZONE,0)
   e:SetTarget(target)
   e:SetValue(bonus)
   Duel.RegisterEffect(e,0)
  end
 end
end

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

-- Exclusive Elemental Unity bonus (the two underlying relic effects are kept).
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414B0B
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used,pending=false,false
  local function diverse(c)
   local mats=c:GetMaterial()
   local first=nil
   if not mats then return false end
   for m in mats:Iter() do
    local attr=m:GetOriginalAttribute()
    if attr and attr~=0 then
     if first and first~=attr then return true end
     first=attr
    end
   end
   return false
  end
  local function eligible(c,e,p)
   return c:IsLocation(LOCATION_ONFIELD) and c:IsControler(1-p)
    and c:IsAbleToRemove() and not c:IsImmuneToEffect(e)
  end
  local function reward(e,p)
   if used or not pending then return end
   pending=false
   local g=D.GetMatchingGroup(eligible,p,0,LOCATION_ONFIELD,nil,e,p)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_REMOVE)
   local chosen=g:Select(p,0,math.min(2,#g),nil):Filter(eligible,nil,e,p)
   if #chosen==0 then return end
   if D.Remove(chosen,POS_FACEUP,REASON_EFFECT)>0 then
    used=true
    Relic.Flash()
   end
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used then return end
   for c in eg:Iter() do
    if c:IsControler(tp) and c:IsSummonPlayer(tp) and c:IsType(TYPE_FUSION)
     and c:IsSetCard(0x3008) and c:IsSummonType(SUMMON_TYPE_FUSION) and diverse(c) then
     pending=true
     break
    end
   end
   if D.GetCurrentChain()==0 then reward(e,tp) end
  end)
  Duel.RegisterEffect(e,0)
  local e2=Effect.GlobalEffect()
  e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e2:SetCode(EVENT_CHAIN_END)
  e2:SetOperation(function(e,tp) reward(e,tp) end)
  Duel.RegisterEffect(e2,0)
 end
end
