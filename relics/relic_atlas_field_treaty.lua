do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.field_treaty then
  __relic_atlas_v2.field_treaty=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_SOLVED)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or rp~=1 or not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
 local c=re:GetHandler()
 local home=Duel.GetFieldCard(0,LOCATION_FZONE,0)
 if c and c:IsType(TYPE_FIELD) and home and home:IsFaceup() then if Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>1 then used=true Relic.Flash() Duel.Draw(0,1,REASON_EFFECT) end end
end) Duel.RegisterEffect(e,0) end
 end
end
