-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415305
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local defender,field=nil,nil
reg(EVENT_BATTLED,function(e,tp)
 defender,field=nil,nil
 if used==D.GetTurnCount() then return end
 local a,t=D.GetAttacker(),D.GetAttackTarget()
 if a and t and a:IsControler(1-tp) and t:IsControler(tp) and t:IsOwner(tp) and t:GetOriginalCodeRule()==13039848 then
  defender=t field=t:GetFieldID()
 end
end)
reg(EVENT_DAMAGE_STEP_END,function(e,tp)
 local c,id=defender,field defender,field=nil,nil
 if used==D.GetTurnCount() or not c or c:GetFieldID()~=id or not c:IsLocation(LOCATION_MZONE)
  or not c:IsControler(tp) or c:IsStatus(STATUS_BATTLE_DESTROYED) then return end
 used=D.GetTurnCount() Relic.Flash() D.Recover(tp,600,REASON_EFFECT)
end)
 end
end

-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415306
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function normal(c) return c:IsMonster() and c:IsType(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN) and c:IsLevelBelow(4) and not piece(c) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
reg(EVENT_SUMMON_SUCCESS,function(e,tp,eg)
 local flashed=false
 for c in eg:Iter() do
  if c:IsFaceup() and c:IsControler(tp) and c:IsSummonPlayer(tp) and c:IsOwner(tp) and normal(c)
   and D.IsExistingMatchingCard(function(m)
    return m:IsFaceup() and m:IsOwner(tp) and m:IsMonster() and m:IsType(TYPE_NORMAL) and not m:IsType(TYPE_TOKEN)
     and not piece(m) and m:GetOriginalCodeRule()~=c:GetOriginalCodeRule()
   end,tp,LOCATION_MZONE,0,1,c) then
   local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(500)
   q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q) flashed=true
  end
 end
 if flashed then Relic.Flash() end
end)
 end
end

-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241530b
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function normal(c) return c:IsMonster() and c:IsType(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN) and c:IsLevelBelow(4) and not piece(c) end
local used=false
local chosen=nil
local function eligible(c,p)
 return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(p) and c:IsOwner(p) and normal(c)
  and c:IsReason(REASON_BATTLE) and D.IsExistingMatchingCard(function(m)
   return m:IsFaceup() and m:IsOwner(p) and m:IsMonster() and m:IsType(TYPE_NORMAL) and not m:IsType(TYPE_TOKEN)
    and not piece(m) and m:GetOriginalCodeRule()~=c:GetOriginalCodeRule()
  end,p,LOCATION_MZONE,0,1,c)
end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EFFECT_DESTROY_REPLACE)
e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
 if used or not eg:IsExists(eligible,1,nil,tp) then return false end
 if chk==0 then return true end
 Relic.Show() if not D.SelectYesNo(tp,96) then return false end
 local g=eg:Filter(eligible,nil,tp)
 D.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE) chosen=g:Select(tp,1,1,nil):GetFirst()
 return chosen~=nil and eligible(chosen,tp)
end)
e:SetValue(function(e,c) return c==chosen end)
e:SetOperation(function() if chosen then used=true Relic.Flash() chosen=nil end end)
Duel.RegisterEffect(e,0)
 end
end
