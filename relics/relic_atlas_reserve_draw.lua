do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.reserve_draw then
  __relic_atlas_v3.reserve_draw=true
local summoned,ready,used=false,false,false
local function record(e,tp,eg)
 if Duel.GetTurnPlayer()~=0 or Duel.GetTurnCount(0)~=1 then return end
 for c in eg:Iter() do if c:IsControler(0) then summoned=true return end end
end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SUMMON_SUCCESS)  e:SetOperation(record) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SPSUMMON_SUCCESS)  e:SetOperation(record) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_FLIP_SUMMON_SUCCESS)  e:SetOperation(record) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1) e:SetOperation(function()
 if Duel.GetTurnPlayer()==0 and Duel.GetTurnCount(0)==1 and not summoned then ready=true end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PREDRAW)  e:SetOperation(function()
 if used or not ready or Duel.GetTurnPlayer()~=0 or Duel.GetTurnCount(0)<=1 then return end
 used=true
 if Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>=3 then Relic.Flash() Duel.Draw(0,2,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end
