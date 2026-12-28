-- Relic Atlas: Hope's Last Stand.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414E03)==0 then
  Duel.RegisterFlagEffect(0,0x52414E03,0,0,1)
  local used=false
  local pending=nil
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  local function genuine(re)
   if not re or re:GetCode()~=EVENT_BE_BATTLE_TARGET or re:GetDescription()~=aux.Stringid(84013237,1)
       or not re:IsHasCategory(CATEGORY_DESTROY) then return false end
   local script=_G["c84013237"]
   if not script or not script.desop or re:GetOperation()~=script.desop then return false end
   local c=re:GetHandler()
   return c and (c:GetOriginalCode()==84013237 or c:IsOriginalCodeRule(84013237))
  end
  register(EVENT_CHAINING,function(e,tp,eg,ep,ev,re,r,rp)
   if used or pending or rp~=tp or not genuine(re) then return end
   local c=re:GetHandler()
   local attacker=D.GetAttacker()
   if c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
      and c:GetOverlayCount()==0 and D.GetAttackTarget()==c and attacker and attacker:IsControler(1-tp) then
    pending={card=c,field=c:GetFieldID(),effect=re,link=ev,prevented=false}
   end
  end)
  local function matches(re,ev)
   return pending and pending.effect==re and pending.link==ev
  end
  register(EVENT_CHAIN_SOLVING,function(e,tp,eg,ep,ev,re)
   if used or not matches(re,ev) or not genuine(re) then return end
   local claim=pending
   local c=claim.card
   if not c:IsFaceup() or not c:IsControler(tp) or not c:IsLocation(LOCATION_MZONE)
      or c:GetFieldID()~=claim.field or not c:IsRelateToEffect(re) then pending=nil return end
   local protect=Effect.CreateEffect(c)
   protect:SetType(EFFECT_TYPE_SINGLE)
   protect:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
   protect:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
   protect:SetValue(function(e,te)
    if te~=claim.effect then return false end
    claim.prevented=true
    return true
   end)
   protect:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_CONTROL|RESET_CHAIN)
   c:RegisterEffect(protect)
  end)
  register(EVENT_CHAIN_DISABLED,function(e,tp,eg,ep,ev,re) if matches(re,ev) then pending=nil end end)
  register(EVENT_CHAIN_NEGATED,function(e,tp,eg,ep,ev,re) if matches(re,ev) then pending=nil end end)
  register(EVENT_CHAIN_SOLVED,function(e,tp,eg,ep,ev,re)
   if not matches(re,ev) then return end
   local claim=pending
   pending=nil
   if used or not claim.prevented then return end
   used=true
   Relic.Flash()
   local c=claim.card
   if not c:IsFaceup() or not c:IsControler(tp) or not c:IsLocation(LOCATION_MZONE)
      or c:GetFieldID()~=claim.field then return end
   local candidates=D.GetMatchingGroup(function(m)
    return m:IsFaceup() and m:IsOwner(tp) and m:IsType(TYPE_MONSTER)
      and (m:IsSetCard(0x54) or m:IsSetCard(0x59) or m:IsSetCard(0x82) or m:IsSetCard(0x8f) or m:IsSetCard(0x139))
      and not m:IsType(TYPE_TOKEN) and not m:IsHasEffect(EFFECT_NECRO_VALLEY)
      and m:IsCanBeXyzMaterial(c,tp,REASON_EFFECT)
   end,tp,LOCATION_GRAVE,0,nil)
   if #candidates==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
   local material=candidates:Select(tp,1,1,nil):GetFirst()
   if material and material:IsLocation(LOCATION_GRAVE) and material:IsOwner(tp) and not material:IsHasEffect(EFFECT_NECRO_VALLEY) then
    D.Overlay(c,material)
   end
  end)
  register(EVENT_CHAIN_END,function() pending=nil end)
 end
end
