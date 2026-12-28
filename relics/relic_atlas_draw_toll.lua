do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.draw_toll then
  __relic_atlas_v3.draw_toll=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PREDRAW)  e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=1 then return end
 used=true Relic.Flash()
 local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_DRAW_COUNT)
 e:SetProperty(EFFECT_FLAG_PLAYER_TARGET) e:SetTargetRange(0,1) e:SetValue(0) e:SetReset(RESET_PHASE|PHASE_DRAW)
 Duel.RegisterEffect(e,0)
end) Duel.RegisterEffect(e,0) end
 end
end
