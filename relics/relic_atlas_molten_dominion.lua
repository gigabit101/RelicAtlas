-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415505
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function lava(c,p) return c and c:GetOriginalCodeRule()==102380 and c:IsOwner(p) and c:IsControler(1-p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local pending=false
local function reward(p)
 if not pending then return end
 pending=false
 if used==D.GetTurnCount() then return end
 used=D.GetTurnCount() Relic.Flash() D.Damage(1-p,400,REASON_EFFECT)
end
reg(EVENT_DAMAGE,function(e,tp,eg,ep,ev,re,r,rp)
 if ep~=(1-tp) or ev<=0 or (r&REASON_EFFECT)==0 or not re or used==D.GetTurnCount() then return end
 local c=re:GetHandler()
 if not lava(c,tp) or re:GetCode()~=EVENT_PHASE+PHASE_STANDBY then return end
 pending=true if D.GetCurrentChain()==0 then reward(tp) end
end)
reg(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415508
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function lava(c,p) return c and c:GetOriginalCodeRule()==102380 and c:IsOwner(p) and c:IsControler(1-p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1)
e:SetOperation(function(e,tp)
 if D.GetTurnPlayer()~=(1-tp) or not D.IsExistingMatchingCard(function(c) return lava(c,tp) end,tp,0,LOCATION_MZONE,1,nil) then return end
 Relic.Flash() D.Recover(tp,500,REASON_EFFECT)
end)
Duel.RegisterEffect(e,0)
 end
end

-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241550b
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function lava(c,p) return c and c:GetOriginalCodeRule()==102380 and c:IsOwner(p) and c:IsControler(1-p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=false
reg(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
 if used then return end
 for c in eg:Iter() do
  if lava(c,tp) and c:IsSummonPlayer(tp) and c:IsSummonLocation(LOCATION_HAND) then
   used=true Relic.Flash()
   local f=Effect.CreateEffect(c) f:SetType(EFFECT_TYPE_SINGLE) f:SetCode(EFFECT_CANNOT_ATTACK) f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_SELF_TURN,D.GetTurnPlayer()==(1-tp) and 2 or 1) c:RegisterEffect(f)
   return
  end
 end
end)
 end
end
