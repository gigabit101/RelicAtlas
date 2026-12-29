-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415506
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_PAY_LPCOST,function(e,tp,eg,ep,ev,re,r,rp)
 if used==D.GetTurnCount() or ep~=(1-tp) or ev<500 or not re then return end
 used=D.GetTurnCount() Relic.Flash() D.Recover(tp,400,REASON_EFFECT)
end)
 end
end
