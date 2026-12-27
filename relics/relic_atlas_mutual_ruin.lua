do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.mutual_ruin then
    __relic_atlas_v1.mutual_ruin=true
local last=-1
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DESTROYED)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if last==Duel.GetTurnCount() then return end
 local a,b=false,false
 for c in eg:Iter() do
  if c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_EFFECT) then
   if c:IsPreviousControler(0) then a=true elseif c:IsPreviousControler(1) then b=true end
  end
 end
 if a and b then last=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,500,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0)
  end
end
