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
