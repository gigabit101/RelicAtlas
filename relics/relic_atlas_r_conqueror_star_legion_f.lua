-- Relic Atlas roster pack. Generated source; exact original identities and per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x53375056
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[7443908]=true,[33837653]=true,[60822251]=true}
 local targets={[7443908]=true,[33837653]=true,[60822251]=true}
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
  mark() busy=true for _,code in ipairs({EFFECT_UPDATE_DEFENSE}) do local f=Effect.CreateEffect(c) f:SetType(EFFECT_TYPE_SINGLE) f:SetCode(code) f:SetValue(600) f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(f) end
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
 for _,code in ipairs({EVENT_SPSUMMON_SUCCESS}) do reg(code,function(e,p,eg)
  if not available(p) then return end
  for c in eg:Iter() do if match(c,p) and c:IsControler(p) and c:IsSummonPlayer(p) then queue(e,p) return end end
 end) end
 end
end

-- Relic Atlas roster pack. Generated source; exact original identities and per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5374de0b
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[96220350]=true,[32615065]=true,[59934749]=true}
 local targets={[96220350]=true,[32615065]=true,[59934749]=true}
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
  mark() busy=true for _,code in ipairs({EFFECT_UPDATE_ATTACK}) do local f=Effect.CreateEffect(c) f:SetType(EFFECT_TYPE_SINGLE) f:SetCode(code) f:SetValue(700) f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(f) end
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
 for _,code in ipairs({EVENT_SUMMON_SUCCESS,EVENT_SPSUMMON_SUCCESS,EVENT_FLIP_SUMMON_SUCCESS}) do reg(code,function(e,p,eg)
  if not available(p) then return end
  for c in eg:Iter() do if match(c,p) and c:IsControler(p) and c:IsSummonPlayer(p) then queue(e,p) return end end
 end) end
 end
end

-- Relic Atlas roster pack. Generated source; exact original identities and per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x53225320
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[96220350]=true,[32615065]=true}
 local targets={[7443908]=true,[33837653]=true,[60822251]=true}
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
  local function eligible(c) return c:IsOwner(p) and targets[c:GetOriginalCodeRule()]==true and not c:IsHasEffect(EFFECT_NECRO_VALLEY) and c:IsAbleToHand() end
  local g=D.GetMatchingGroup(eligible,p,LOCATION_GRAVE,0,nil)
  if #g==0 then return end
  Relic.Show() if not D.SelectYesNo(p,94) then return end
  D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND) local c=g:Select(p,1,1,nil):GetFirst()
  if not c or not eligible(c) then return end
  mark() busy=true if D.SendtoHand(c,p,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then Relic.Flash() D.ConfirmCards(1-p,c) end busy=false
 end
 local pending=false
 local function queue(e,p)
  if busy or not available(p) then return end
  if D.GetCurrentChain()>0 or D.GetCurrentPhase()==PHASE_DAMAGE or D.GetCurrentPhase()==PHASE_DAMAGE_CAL then pending=true else reward(e,p) end
 end
 local function flush(e,p) local ok=pending pending=false if ok then reward(e,p) end end
 reg(EVENT_CHAIN_END,function(e,p) if D.GetCurrentPhase()~=PHASE_DAMAGE and D.GetCurrentPhase()~=PHASE_DAMAGE_CAL then flush(e,p) end end)
 reg(EVENT_DAMAGE_STEP_END,flush)
 reg(EVENT_BATTLE_DAMAGE,function(e,p,eg,ep,ev)
  if ep~=(1-p) or ev<=0 then return end
  local a,t=D.GetAttacker(),D.GetAttackTarget()
  if (match(a,p) and a:IsControler(p) and eg:IsContains(a)) or (match(t,p) and t:IsControler(p) and eg:IsContains(t)) then if available(p) then pending=true end end
 end)
 end
end
