do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.tribute_tax then
  __relic_atlas_v5.tribute_tax=true
local turn=-1
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_RELEASE)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if turn==Duel.GetTurnCount() or rp~=1 or not eg then return end
 for c in eg:Iter() do
  if c:IsReason(REASON_RELEASE) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(0) then
   turn=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,800,REASON_EFFECT) return
  end
 end
end) Duel.RegisterEffect(e,0) end
 end
end
