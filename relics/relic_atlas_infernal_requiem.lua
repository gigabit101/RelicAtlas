-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415407
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_DESTROYED,function(e,tp,eg)
 if used==D.GetTurnCount() then return end
 for c in eg:Iter() do
  local re=c:GetReasonEffect() local h=re and re:GetHandler()
  if h and h:GetOriginalCodeRule()==4335645 and h:IsOwner(tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(1-tp) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp then used=D.GetTurnCount() Relic.Flash() D.Recover(tp,500,REASON_EFFECT) break end
 end
end)
 end
end
