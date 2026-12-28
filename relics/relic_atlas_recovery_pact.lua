do
 __relic_atlas_v7=__relic_atlas_v7 or {}
 if not __relic_atlas_v7.grave_robbery_tax then
  __relic_atlas_v7.grave_robbery_tax=true
local paid=-1
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SPSUMMON_SUCCESS) e:SetOperation(function(e,tp,eg)
 if paid==Duel.GetTurnCount() or not eg then return end
 for c in eg:Iter() do
  if c:IsSummonPlayer(1) and c:IsPreviousLocation(LOCATION_GRAVE) and c:IsPreviousControler(0) then
   paid=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,800,REASON_EFFECT) return
  end
 end
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v7=__relic_atlas_v7 or {}
 if not __relic_atlas_v7.collateral_refund then
  __relic_atlas_v7.collateral_refund=true
local paid=-1
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DISCARD) e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if paid==Duel.GetTurnCount() or rp~=1 or not eg then return end
 for c in eg:Iter() do
  if c:IsPreviousLocation(LOCATION_HAND) and c:IsPreviousControler(0) and c:IsReason(REASON_DISCARD) and c:IsReason(REASON_EFFECT) then
   paid=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,400,REASON_EFFECT) return
  end
 end
end) Duel.RegisterEffect(e,0) end
 end
end
