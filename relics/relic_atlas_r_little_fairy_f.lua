-- Relic Atlas roster pack. Generated source; exact original identities and per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x53855ad4
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[45939611]=true}
 local targets={}
 local needed={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_ONFIELD) end
 local function field(p) return next(needed)==nil or D.IsExistingMatchingCard(function(c) return face(c,p) and needed[c:GetOriginalCodeRule()]==true end,p,LOCATION_ONFIELD,0,1,nil) end
 local used=-1
 local function available(p) return used~=D.GetTurnCount() and field(p) end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available(p) then return end
  mark() busy=true Relic.Flash() D.Recover(p,400,REASON_EFFECT) busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available(p) then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 local links={}
 reg(EVENT_CHAINING,function(e,p,eg,ep,ev,re,r,rp) if rp==p and re and match(re:GetHandler(),p) then links[ev]=true end end)
 reg(EVENT_CHAIN_NEGATED,function(e,p,eg,ep,ev) links[ev]=nil end)
 reg(EVENT_CHAIN_DISABLED,function(e,p,eg,ep,ev) links[ev]=nil end)
 reg(EVENT_CHAIN_SOLVED,function(e,p,eg,ep,ev) local ok=links[ev] links[ev]=nil if ok and available(p) then pending=true end end)
 reg(EVENT_CHAIN_END,function() links={} end)
 end
end

-- Relic Atlas roster pack. Generated source; exact original identities and per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x536cb9b4
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[82085619]=true,[95956346]=true}
 local targets={[82085619]=true,[95956346]=true}
 local needed={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_ONFIELD) end
 local function field(p) return next(needed)==nil or D.IsExistingMatchingCard(function(c) return face(c,p) and needed[c:GetOriginalCodeRule()]==true end,p,LOCATION_ONFIELD,0,1,nil) end
 local used=-1
 local function available(p) return used~=D.GetTurnCount() and field(p) end
 local function mark() used=D.GetTurnCount() end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available(p) then return end
  local function eligible(c) return face(c,p) and c:IsLocation(LOCATION_MZONE) and c:IsMonster() and targets[c:GetOriginalCodeRule()]==true end
  local g=D.GetMatchingGroup(eligible,p,LOCATION_MZONE,0,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_FACEUP) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do local f=Effect.CreateEffect(c) f:SetType(EFFECT_TYPE_SINGLE) f:SetCode(code) f:SetValue(500) f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(f) end
  Relic.Flash() busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available(p) then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 local fighter,fieldid=nil,nil
 reg(EVENT_BATTLED,function(e,p)
  local a,t=D.GetAttacker(),D.GetAttackTarget() fighter=nil
  if match(a,p) and a:IsControler(p) then fighter=a elseif match(t,p) and t:IsControler(p) then fighter=t end
  if fighter then fieldid=fighter:GetFieldID() end
 end)
 reg(EVENT_DAMAGE_STEP_END,function(e,p) local c=fighter fighter=nil if c and c:GetFieldID()==fieldid and face(c,p) and c:IsLocation(LOCATION_MZONE) and not c:IsStatus(STATUS_BATTLE_DESTROYED) then reward(e,p) end end)
 end
end

-- Relic Atlas roster pack. Generated source; exact original identities and per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x53037069
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[95956346]=true,[45939611]=true}
 local targets={[82085619]=true,[45939611]=true}
 local needed={}
 local function match(c,p) return c and c:IsOwner(p) and source[c:GetOriginalCodeRule()]==true end
 local function face(c,p) return c and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_ONFIELD) end
 local function field(p) return next(needed)==nil or D.IsExistingMatchingCard(function(c) return face(c,p) and needed[c:GetOriginalCodeRule()]==true end,p,LOCATION_ONFIELD,0,1,nil) end
 local used=-1
 local function available(p) return used~=0 and field(p) end
 local function mark() used=0 end
 local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
 local busy=false
 local function reward(e,p)
  if busy or not available(p) then return end
  if D.GetLocationCount(p,LOCATION_MZONE)<=0 then return end
  local function eligible(c) return c:IsOwner(p) and targets[c:GetOriginalCodeRule()]==true and not c:IsHasEffect(EFFECT_NECRO_VALLEY) and c:IsMonster() and c:GetLevel()>0 and c:GetLevel()<=4 and c:IsCanBeSpecialSummoned(e,0,p,false,false,POS_FACEUP_DEFENSE) end
  local g=D.GetMatchingGroup(eligible,p,LOCATION_GRAVE,0,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_SPSUMMON) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true if D.SpecialSummon(c,0,p,p,false,false,POS_FACEUP_DEFENSE)>0 then Relic.Flash() end busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available(p) then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_DESTROYED,function(e,p,eg)
  for c in eg:Iter() do if match(c,p) and c:IsPreviousControler(p) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_EFFECT|REASON_BATTLE) and c:GetReasonPlayer()==(1-p) then queue(e,p) return end end
 end)
 end
end
