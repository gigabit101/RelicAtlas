do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.false_alarm then
  __relic_atlas_v2.false_alarm=true
local used,pending=false,false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_ATTACK_DISABLED)  e:SetOperation(function()
 local c=Duel.GetAttacker()
 if not used and c and c:IsControler(0) then pending=true end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1) e:SetOperation(function()
 if used or not pending then return end
 pending=false
 if Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>1 then used=true Relic.Flash() Duel.Draw(0,1,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end
