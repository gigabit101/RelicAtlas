do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.stolen_property then
  __relic_atlas_v2.stolen_property=true
local turn=-1
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CONTROL_CHANGED)  e:SetOperation(function(e,tp,eg)
 if turn==Duel.GetTurnCount() then return end
 for c in eg:Iter() do
  if c:IsMonster() and c:IsOwner(0) and c:IsPreviousControler(0) and c:IsControler(1) then
   turn=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,600,REASON_EFFECT) return
  end
 end
end) Duel.RegisterEffect(e,0) end
 end
end
