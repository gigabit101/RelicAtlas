do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.silent_spell then
  __relic_atlas_v3.silent_spell=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAINING)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or rp~=0 or Duel.GetTurnPlayer()~=0 or not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
 local c=re:GetHandler()
 if c and c:IsType(TYPE_SPELL) and not c:IsType(TYPE_RITUAL|TYPE_QUICKPLAY|TYPE_CONTINUOUS|TYPE_EQUIP|TYPE_FIELD) then
  used=true Relic.Flash()
  Duel.SetChainLimit(function(_,rp,tp) return tp==0 end)
 end
end) Duel.RegisterEffect(e,0) end
 end
end
