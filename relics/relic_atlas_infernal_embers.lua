do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414F01
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local function printed(c)
   local id=c:GetOriginalCodeRule()
   return (c:GetOriginalType()&TYPE_MONSTER)~=0 and (c:IsOriginalSetCard(0x3b) or id==74677422 or id==64335804)
  end
  local used=-1
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_BATTLE_DAMAGE)
  e:SetOperation(function(e,tp,eg,ep,ev)
   if used==D.GetTurnCount() or ep~=(1-tp) or ev<=0 or D.GetAttackTarget()~=nil then return end
   local c=D.GetAttacker()
   if not c or not eg or not eg:IsContains(c) or not c:IsControler(tp) or not c:IsMonster()
     or not printed(c) then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.Damage(1-tp,400,REASON_EFFECT)
  end)
  Duel.RegisterEffect(e,0)
 end
end
