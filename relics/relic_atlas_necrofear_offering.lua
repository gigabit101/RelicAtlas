-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415405
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
 if used==D.GetTurnCount() then return end
 if eg:IsExists(function(c) return c:GetOriginalCodeRule()==31829185 and c:IsOwner(tp) and c:IsControler(tp) and c:IsSummonPlayer(tp) and c:IsSummonLocation(LOCATION_HAND) end,1,nil) then used=D.GetTurnCount() Relic.Flash() D.Recover(tp,600,REASON_EFFECT) end
end)
 end
end
