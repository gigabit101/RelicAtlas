do
 if EFFECT_BP_FIRST_TURN and EFFECT_CANNOT_ATTACK_ANNOUNCE and not __relic_atlas_quick_attack_v1 then
  __relic_atlas_quick_attack_v1=true
  local used=false
  local first=Effect.GlobalEffect()
  first:SetType(EFFECT_TYPE_FIELD)
  first:SetCode(EFFECT_BP_FIRST_TURN)
  first:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  first:SetTargetRange(1,0)
  Duel.RegisterEffect(first,0)
  local declare=Effect.GlobalEffect()
  declare:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  declare:SetCode(EVENT_ATTACK_ANNOUNCE)
  declare:SetOperation(function()
   if used or Duel.GetTurnCount()~=1 or Duel.GetTurnPlayer()~=0 then return end
   local c=Duel.GetAttacker()
   if not c or not c:IsControler(0) then return end
   used=true
   Relic.Flash()
   -- Prevent further declarations, not the attack already announced.
   -- Player-targeted: even an unaffected or newly summoned monster is covered.
   local block=Effect.GlobalEffect()
   block:SetType(EFFECT_TYPE_FIELD)
   block:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
   block:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_IGNORE_IMMUNE)
   block:SetTargetRange(1,0)
   block:SetReset(RESET_PHASE|PHASE_END)
   Duel.RegisterEffect(block,0)
  end)
  Duel.RegisterEffect(declare,0)
 end
end
