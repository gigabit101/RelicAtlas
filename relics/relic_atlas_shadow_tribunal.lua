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

-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415507
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function torturer(c,p) if not c or not c:IsOwner(p) or not c:IsControler(p) or not c:IsFaceup() or not c:IsLocation(LOCATION_SZONE) then return false end local k=c:GetOriginalCodeRule() return k==54704216 or k==56948373 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used,pending=false,false
local function reward(p)
 if not pending then return end
 pending=false
 if used or D.GetFieldGroupCount(p,LOCATION_DECK,0)<2 then return end
 used=true Relic.Flash() D.Draw(p,1,REASON_EFFECT)
end
reg(EVENT_DAMAGE,function(e,tp,eg,ep,ev,re,r,rp)
 if used or ep~=(1-tp) or ev<=0 or (r&REASON_EFFECT)==0 or not re or rp~=tp or not torturer(re:GetHandler(),tp) then return end
 pending=true if D.GetCurrentChain()==0 then reward(tp) end
end)
reg(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241550c
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function torturer(c,p) if not c or not c:IsOwner(p) or not c:IsControler(p) or not c:IsFaceup() or not c:IsLocation(LOCATION_SZONE) then return false end local k=c:GetOriginalCodeRule() return k==54704216 or k==56948373 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used,pending=false,false
local function punish(p)
 if not pending then return end
 pending=false if used then return end
 used=true Relic.Flash() D.Damage(1-p,600,REASON_EFFECT)
end
reg(EVENT_PAY_LPCOST,function(e,tp,eg,ep,ev,re)
 if used or ep~=(1-tp) or ev<1000 or not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE|EFFECT_TYPE_IGNITION|EFFECT_TYPE_TRIGGER_O|EFFECT_TYPE_TRIGGER_F|EFFECT_TYPE_QUICK_O|EFFECT_TYPE_QUICK_F|EFFECT_TYPE_FLIP) or not D.IsExistingMatchingCard(function(c) return torturer(c,tp) end,tp,LOCATION_SZONE,0,1,nil) then return end
 pending=true
end)
reg(EVENT_CHAIN_END,function(e,tp) punish(tp) end)
 end
end
