-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415303
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local pending=false
local function reward(p)
 if not pending then return end
 pending=false
 if used==D.GetTurnCount() then return end
 used=D.GetTurnCount() Relic.Flash() D.Recover(p,500,REASON_EFFECT)
end
reg(EVENT_TO_HAND,function(e,tp,eg,ep,ev,re,r,rp)
 if used==D.GetTurnCount() or rp~=tp or not re then return end
 local h=re:GetHandler()
 if not h or not h:IsOwner(tp) or not re:IsHasType(EFFECT_TYPE_TRIGGER_F) then return end
 local k=h:GetOriginalCodeRule()
 if k~=26202165 and k~=78010363 then return end
 for c in eg:Iter() do
  if piece(c) and c:IsOwner(tp) and c:IsControler(tp) and c:IsPreviousLocation(LOCATION_DECK)
   and c:IsReason(REASON_EFFECT) and c:GetReasonEffect()==re then pending=true break end
 end
 if D.GetCurrentChain()==0 then reward(tp) end
end)
reg(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
