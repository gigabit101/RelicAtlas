do
 __relic_atlas_v6=__relic_atlas_v6 or {}
 if not __relic_atlas_v6.arcane_accord then
  __relic_atlas_v6.arcane_accord=true
local used=false
local types=0
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAINING) e:SetOperation(function(e,tp,eg,ep,ev,re)
 if used or not re then return end
 if ev==1 then types=0 end
 if re:IsMonsterEffect() then types=types|1
 elseif re:IsSpellEffect() then types=types|2
 elseif re:IsTrapEffect() then types=types|4 end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END) e:SetOperation(function()
 local mask=types types=0
 if not used and mask==7 then used=true Relic.Flash() Duel.Recover(0,1000,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end
