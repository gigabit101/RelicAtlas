do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.overdraw_tariff then
    __relic_atlas_v1.overdraw_tariff=true
local last=-1
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DRAW)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetTurnCount()>0 and ep==1 and eg:GetCount()>=2 and last~=Duel.GetTurnCount() then last=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,400,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0)
  end
end

do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.rear_guard_drill then
    __relic_atlas_v1.rear_guard_drill=true
local last=-1
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1) e:SetOperation(function()
 if Duel.GetTurnPlayer()~=0 or last==Duel.GetTurnCount() then return end
 local n=Duel.GetMatchingGroupCount(function(c) return c:IsPosition(POS_FACEUP_DEFENSE) and not c:IsType(TYPE_TOKEN) end,0,LOCATION_MZONE,0,nil)
 local a=Duel.GetMatchingGroupCount(Card.IsPosition,0,LOCATION_MZONE,0,nil,POS_ATTACK)
 if n>=3 and a==0 then last=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,400,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0)
  end
end
