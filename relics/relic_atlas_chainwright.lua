do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.chainwright then
    __relic_atlas_v1.chainwright=true
local used=false
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_SOLVED)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or ev<3 or rp~=0 or not re then return end
 if Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>1 then used=true Relic.Flash() Duel.Draw(0,1,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0)
  end
end
