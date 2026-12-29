-- Relic Atlas roster pack. Generated source; exact original identities and per-side guard.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x533322f2
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local source={[63012333]=true,[77044671]=true,[17259470]=true,[71200730]=true,[55696885]=true,[62782218]=true,[92826944]=true,[53839837]=true,[6021033]=true,[33420078]=true}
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
  mark() busy=true Relic.Flash() D.Recover(p,500,REASON_EFFECT) busy=false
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
  for c in eg:Iter() do if match(c,p) and c:IsControler(p) and c:IsSummonPlayer(p) and c:IsSummonLocation(LOCATION_GRAVE) then queue(e,p) return end end
 end) end
 end
end
