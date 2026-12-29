-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415605
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function fisherman(c,p) return c and c:GetOriginalCodeRule()==3643300 and c:IsFaceup() and c:IsOwner(p) and c:IsControler(p) and c:IsLocation(LOCATION_MZONE) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=false
local pending=false
reg(EVENT_BATTLE_DAMAGE,function(e,tp,eg,ep,ev)
 if used or ep~=(1-tp) or ev<=0 then return end
 local a=D.GetAttacker() local t=D.GetAttackTarget()
 if (fisherman(a,tp) and eg:IsContains(a)) or (fisherman(t,tp) and eg:IsContains(t)) then pending=true end
end)
reg(EVENT_DAMAGE_STEP_END,function(e,tp)
 local ok=pending pending=false
 if not ok or used or D.GetFieldGroupCount(tp,LOCATION_DECK,0)<2 then return end
 used=true Relic.Flash() if D.Draw(tp,1,REASON_EFFECT)<=0 then return end
 if D.GetFlagEffect(tp,0x5241560b)>0 and D.GetFlagEffect(tp,0x5241561b)==0 then
  local g=D.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsAbleToHand() end,tp,0,LOCATION_MZONE,nil)
  if #g>0 then Relic.Show() if D.SelectYesNo(tp,94) then D.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND) local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 then D.RegisterFlagEffect(tp,0x5241561b,0,0,1) Relic.Flash() end
  end end
 end
end)
 end
end

-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415606
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function fisherman(c,p) return c and c:GetOriginalCodeRule()==3643300 and c:IsFaceup() and c:IsOwner(p) and c:IsControler(p) and c:IsLocation(LOCATION_MZONE) end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
e:SetCondition(function() return D.IsEnvironment(22702055) end)
e:SetTarget(function(e,c) return fisherman(c,e:GetHandlerPlayer()) end) e:SetValue(700) Duel.RegisterEffect(e,0)
 end
end

Duel.RegisterFlagEffect(0,0x5241560b,0,0,1)
