do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.empty_throne then
  __relic_atlas_v5.empty_throne=true
local turn=-1
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1) e:SetOperation(function()
 if Duel.GetTurnPlayer()~=0 or turn==Duel.GetTurnCount() or Duel.GetFieldGroupCount(0,LOCATION_MZONE,0)~=1 then return end
 local c=Duel.GetFieldGroup(0,LOCATION_MZONE,0):GetFirst()
 if not c or not c:IsFaceup() or c:IsType(TYPE_LINK) then return end
 turn=Duel.GetTurnCount() Relic.Flash()
 local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_DEFENSE) q:SetValue(600) q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN) c:RegisterEffect(q)
end) Duel.RegisterEffect(e,0) end
 end
end
