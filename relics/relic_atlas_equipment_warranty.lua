do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.equipment_warranty then
  __relic_atlas_v2.equipment_warranty=true
local turn=-1
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DESTROYED)  e:SetOperation(function(e,tp,eg)
 if turn==Duel.GetTurnCount() then return end
 for c in eg:Iter() do
  if c:IsPreviousLocation(LOCATION_SZONE) then
   local target=c:GetPreviousEquipTarget()
   if target and target:IsLocation(LOCATION_MZONE) and target:IsControler(0) then turn=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,400,REASON_EFFECT) return end
  end
 end
end) Duel.RegisterEffect(e,0) end
 end
end
