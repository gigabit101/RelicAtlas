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
