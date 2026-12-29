-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415404
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local used=0
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1)
e:SetOperation(function(e,tp)
 if used>=3 or D.GetTurnPlayer()~=tp then return end
 for _,f in ipairs({D.GetPlayerEffect(tp,95308449)}) do
  if f:GetOwnerPlayer()==tp and f:GetValue()<20 then used=used+1 Relic.Flash() D.Recover(tp,300,REASON_EFFECT) break end
 end
end)
Duel.RegisterEffect(e,0)
 end
end
