-- Magician's Counterseal: negate one actual opposing Spell/Trap card activation.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414C08)==0 then
  Duel.RegisterFlagEffect(0,0x52414C08,0,0,1)
  local used=false
  local function original(c)
   if c.GetOriginalCodeRule then
    local k=c:GetOriginalCodeRule()
    if k and k~=0 then return k end
   end
   return c:GetOriginalCode()
  end
  local function named(c,k)
   return c:IsFaceup() and c:IsMonster() and original(c)==k
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_CHAINING)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used or rp==tp or rp>1 or not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE)
      or not D.IsChainNegatable(ev) then return end
   local h=re:GetHandler()
   if not h or (h:GetOriginalType()&(TYPE_SPELL|TYPE_TRAP))==0 or not h:IsSpellTrap() then return end
   if not D.IsExistingMatchingCard(named,tp,LOCATION_MZONE,0,1,nil,46986414)
     or not D.IsExistingMatchingCard(named,tp,LOCATION_MZONE,0,1,nil,38033121) then return end
   Relic.Show()
   if not D.SelectYesNo(tp,94) then return end
   if D.IsChainNegatable(ev) and D.NegateActivation(ev) then
    used=true
    Relic.Flash()
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
