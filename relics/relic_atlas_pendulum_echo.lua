do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.pendulum_echo then
  __relic_atlas_v5.pendulum_echo=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SPSUMMON_SUCCESS)  e:SetOperation(function(e,tp,eg)
 if used or not eg  then return end
 for c in eg:Iter() do
  if c:IsControler(0) and c:IsSummonPlayer(0) and c:IsSummonType(SUMMON_TYPE_PENDULUM) then
   if not used then used=true Relic.Flash() end
   local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(400) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q)
  end
 end
end) Duel.RegisterEffect(e,0) end
 end
end
