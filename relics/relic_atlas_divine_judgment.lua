-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415503
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function ra(c) return c and c:GetOriginalCodeRule()==10000010 end
local function own(c,p) return ra(c) and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_PAY_LPCOST,function(e,tp,eg,ep,ev,re,r,rp)
 if used==D.GetTurnCount() or ep~=tp or ev<=0 or not re then return end
 local c=re:GetHandler()
 if not own(c,tp) then return end
 if not re:IsHasType(EFFECT_TYPE_TRIGGER_O|EFFECT_TYPE_IGNITION) then return end
 used=D.GetTurnCount() Relic.Flash()
 local f=Effect.CreateEffect(c) f:SetType(EFFECT_TYPE_SINGLE) f:SetCode(EFFECT_UPDATE_ATTACK) f:SetValue(800) f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(f)
end)
 end
end

-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241550a
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function ra(c) return c and c:GetOriginalCodeRule()==10000010 end
local function own(c,p) return ra(c) and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_DESTROYED,function(e,tp,eg)
 if used==D.GetTurnCount() then return end
 for c in eg:Iter() do
  local re=c:GetReasonEffect() local h=re and re:GetHandler()
  if ra(h) and h:IsOwner(tp) and re:IsHasType(EFFECT_TYPE_IGNITION) and c:IsPreviousControler(1-tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp then used=D.GetTurnCount() Relic.Flash() D.Recover(tp,500,REASON_EFFECT) return end
 end
end)
 end
end
