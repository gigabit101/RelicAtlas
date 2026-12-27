do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.exile_insurance then
    __relic_atlas_v1.exile_insurance=true
local last=-1
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_REMOVE)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if rp~=1 or last==Duel.GetTurnCount() then return end
 local n=0
 for c in eg:Iter() do if c:IsPreviousControler(0) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_EFFECT) then n=n+1 end end
 if n>=2 then last=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,800,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0)
  end
end
