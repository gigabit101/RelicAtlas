-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415405
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
 if used==D.GetTurnCount() then return end
 if eg:IsExists(function(c) return c:GetOriginalCodeRule()==31829185 and c:IsOwner(tp) and c:IsControler(tp) and c:IsSummonPlayer(tp) and c:IsSummonLocation(LOCATION_HAND) end,1,nil) then used=D.GetTurnCount() Relic.Flash() D.Recover(tp,600,REASON_EFFECT) end
end)
 end
end

-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415406
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function possessed(c,p)
 if not c:IsFaceup() or not c:IsControler(p) or c:IsOwner(p) then return false end
 local g=c:GetEquipGroup()
 return g:IsExists(function(m) return m:GetOriginalCodeRule()==31829185 and m:IsFaceup() and m:IsOwner(p) and m:IsControler(p) end,1,nil)
end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
e:SetTarget(function(e,c) return possessed(c,e:GetHandlerPlayer()) end) e:SetValue(800) Duel.RegisterEffect(e,0)
 end
end

-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241540b
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function possessed(c,p)
 if not c:IsFaceup() or not c:IsControler(p) or c:IsOwner(p) then return false end
 local g=c:GetEquipGroup()
 return g:IsExists(function(m) return m:GetOriginalCodeRule()==31829185 and m:IsFaceup() and m:IsOwner(p) and m:IsControler(p) end,1,nil)
end
local function small(c,p) return c:IsOwner(p) and c:IsRace(RACE_FIEND) and c:IsMonster() and c:GetLevel()>0 and c:GetLevel()<=4 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used,pending=false,nil
local tracking={}
reg(EVENT_CHAINING,function(e,tp,eg,ep,ev,re,r,rp)
 if ev==1 then pending=nil end
 local h=re and re:GetHandler()
 if not used and rp==tp and h and h:GetOriginalCodeRule()==31829185 and h:IsOwner(tp) and h:IsLocation(LOCATION_GRAVE) and re:IsHasType(EFFECT_TYPE_TRIGGER_F) then tracking[ev]=h end
end)
reg(EVENT_CHAIN_SOLVED,function(e,tp,eg,ep,ev)
 local h=tracking[ev] tracking[ev]=nil
 if not used and h and h:IsLocation(LOCATION_SZONE) and h:IsFaceup() then pending=h end
end)
local function revive(e,tp)
 if used or not pending or D.GetCurrentChain()>0 then return end
 local h=pending
 if not h:IsLocation(LOCATION_SZONE) or not h:IsFaceup() then pending=nil return end
 local target=h:GetEquipTarget()
 if not target then pending=nil return end
 if not possessed(target,tp) then return end
 pending=nil
 if D.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local g=D.GetMatchingGroup(function(c) return small(c,tp) and not c:IsHasEffect(EFFECT_NECRO_VALLEY) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Relic.Show() if not D.SelectYesNo(tp,94) then return end
 D.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON) local c=g:Select(tp,1,1,nil):GetFirst()
 if c and D.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)>0 then used=true Relic.Flash() end
end
reg(EVENT_CHAIN_END,function(e,tp) tracking={} revive(e,tp) end)
reg(EVENT_ADJUST,revive)
reg(EVENT_TURN_END,function() pending=nil end)
 end
end
