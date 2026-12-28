-- King's Challenge: one damage calculation per turn.
do
 if Duel.GetFlagEffect(0,0x52414A06)==0 then
  Duel.RegisterFlagEffect(0,0x52414A06,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
  e:SetOperation(function(e,tp)
   if used==D.GetTurnCount() then return end
   local a,b=D.GetAttacker(),D.GetAttackTarget()
   if not a or not b then return end
   local c,other=a,b
   if not a:IsControler(tp) then c,other=b,a end
   if c:IsControler(tp) and other:IsControler(1-tp) and c:IsFaceup()
     and c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK)
     and other:GetAttack()>c:GetAttack() then
    used=D.GetTurnCount()
    local q=Effect.CreateEffect(c)
    q:SetType(EFFECT_TYPE_SINGLE)
    q:SetCode(EFFECT_UPDATE_ATTACK)
    q:SetValue(800)
    q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE_CAL)
    c:RegisterEffect(q)
    Relic.Flash()
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
