-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415607
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local pending,battled=false,false
local function clear() pending,battled=false,false end
local checks={EFFECT_NO_BATTLE_DAMAGE,EFFECT_REFLECT_BATTLE_DAMAGE,EFFECT_BATTLE_DAMAGE_TO_EFFECT,EFFECT_CHANGE_BATTLE_DAMAGE,EFFECT_BOTH_BATTLE_DAMAGE}
local function solewall(p)
 local f={D.GetPlayerEffect(p,EFFECT_AVOID_BATTLE_DAMAGE)}
 if #f==0 then return false end
 for _,e in ipairs(f) do
  local h=e:GetHandler()
  if not h or h:GetOriginalCodeRule()~=18605135 or not h:IsOwner(p) or not h:IsControler(p) or not h:IsFaceup() or not h:IsLocation(LOCATION_SZONE) then return false end
 end
 for _,code in ipairs(checks) do if D.IsPlayerAffectedByEffect(p,code) or D.IsPlayerAffectedByEffect(1-p,code) then return false end end
 return true
end
local function normaldamage(c)
 if not c then return true end
 for _,code in ipairs(checks) do if c:IsHasEffect(code) then return false end end
 return not c:IsHasEffect(EFFECT_AVOID_BATTLE_DAMAGE)
end
-- A face-up defending card may itself carry an avoid effect (not Tornado Wall);
-- reject that ambiguous case instead of rewarding damage that was never possible.
reg(EVENT_PRE_DAMAGE_CALCULATE,function(e,tp)
 clear()
 if used==D.GetTurnCount() or not solewall(tp) or not D.IsEnvironment(22702055) then return end
 local a,t=D.GetAttacker(),D.GetAttackTarget()
 if not a or not a:IsControler(1-tp) or not normaldamage(a) then return end
 if t then
  if not t:IsControler(tp) or not t:IsAttackPos() or not normaldamage(t) or a:GetAttack()<=t:GetAttack() then return end
 elseif a:GetAttack()<=0 then return end
 if D.GetBattleDamage(tp)==0 then pending=true end
end)
reg(EVENT_BATTLE_DAMAGE,function(e,tp,eg,ep,ev) if ep==tp and ev>0 then clear() end end)
reg(EVENT_ATTACK_DISABLED,clear)
reg(EVENT_BATTLED,function() if pending then battled=true end end)
reg(EVENT_DAMAGE_STEP_END,function(e,tp)
 local ok=pending and battled clear()
 if ok and used~=D.GetTurnCount() then used=D.GetTurnCount() Relic.Flash() D.Recover(tp,500,REASON_EFFECT) end
end)
 end
end

-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415608
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local recover=false
reg(EVENT_BATTLE_DAMAGE,function(e,tp,eg,ep,ev)
 if used==D.GetTurnCount() or ep~=(1-tp) or ev<=0 or D.GetAttackTarget()~=nil or not D.IsEnvironment(22702055) then return end
 local c=D.GetAttacker()
 if not c or not c:IsOwner(tp) or not c:IsControler(tp) or c:GetOriginalCodeRule()~=64342551 or not eg:IsContains(c) then return end
 used=D.GetTurnCount() Relic.Flash() D.Damage(1-tp,400,REASON_EFFECT)
 if D.GetFlagEffect(tp,0x5241560c)>0 and D.GetFlagEffect(tp,0x5241561c)==0 then recover=true end
end)
reg(EVENT_DAMAGE_STEP_END,function(e,tp)
 local ok=recover recover=false if not ok then return end
 local g=D.GetMatchingGroup(function(c) return c:IsOwner(tp) and c:GetOriginalCodeRule()==18605135 and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Relic.Show() if not D.SelectYesNo(tp,94) then return end
 D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND) local c=g:Select(tp,1,1,nil):GetFirst()
 if c and D.SendtoHand(c,tp,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then D.RegisterFlagEffect(tp,0x5241561c,0,0,1) Relic.Flash() D.ConfirmCards(1-tp,c) end
end)
 end
end

Duel.RegisterFlagEffect(0,0x5241560c,0,0,1)
