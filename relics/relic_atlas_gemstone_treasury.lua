-- Prismatic Dividend: crossing the threshold of three different stored Crystal Beasts.
do
 if Duel.GetFlagEffect(0,0x52414B05)==0 then
  Duel.RegisterFlagEffect(0,0x52414B05,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local pending,known,settled={},{},{}
  local function crystal(c)
   return c:IsOriginalType(TYPE_MONSTER) and c:IsSetCard(0x1034)
  end
  local function stored(c)
   return c:IsFaceup() and crystal(c) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_CONTINUOUS)
  end
  local function distinct()
   local names,n={},0
   for _,name in pairs(known) do
    if not names[name] then names[name]=true n=n+1 end
   end
   return n
  end
  local function evaluate(tp)
   for c in D.GetMatchingGroup(stored,tp,LOCATION_SZONE,0,nil):Iter() do
    local id=c:GetCardID()
    local p=pending[id]
    if p and p.fid==c:GetFieldID() then
     local before=distinct()
     known[id]=c:GetOriginalCodeRule()
     pending[id]=nil
     settled[id]=c:GetFieldID()
     if p.before<3 and before<3 and distinct()>=3 and used~=D.GetTurnCount() then
      used=D.GetTurnCount()
      Relic.Flash()
      D.Recover(tp,700,REASON_EFFECT)
     end
    end
   end
  end
  local function sync(tp)
   local current={}
   for c in D.GetMatchingGroup(stored,tp,LOCATION_SZONE,0,nil):Iter() do
    local id=c:GetCardID()
    if not pending[id] then current[id]=c:GetOriginalCodeRule() end
   end
   known=current
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_MOVE,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local before=distinct()
    pending[id]=nil
    if not (c:IsControler(tp) and c:IsLocation(LOCATION_SZONE) and stored(c)) then known[id]=nil end
    if c:IsControler(tp) and c:IsLocation(LOCATION_SZONE) and c:IsFaceup()
      and not c:IsPreviousLocation(LOCATION_SZONE) and crystal(c)
      and settled[id]~=c:GetFieldID() then
     pending[id]={fid=c:GetFieldID(),before=before}
    end
   end
   evaluate(tp)
  end)
  register(EVENT_ADJUST,function(e,tp)
   evaluate(tp)
   sync(tp)
   if D.GetCurrentChain()==0 then pending={} end
  end)
  register(EVENT_CHAIN_END,function(e,tp)
   evaluate(tp)
   sync(tp)
   pending={}
  end)
  -- Genuine Crystal Beast effects signal this event after the type change.
  if CARD_CRYSTAL_TREE then
   register(EVENT_CUSTOM+CARD_CRYSTAL_TREE,function(e,tp,eg)
    for c in eg:Iter() do
     local id=c:GetCardID()
     if c:IsControler(tp) and c:IsLocation(LOCATION_SZONE) and c:IsFaceup()
       and not c:IsPreviousLocation(LOCATION_SZONE) and crystal(c)
       and settled[id]~=c:GetFieldID() and not pending[id] then
      pending[id]={fid=c:GetFieldID(),before=distinct()}
     end
    end
    evaluate(tp)
   end)
  end
 end
end

-- Sapphire Reserve: opponents destroy stored Crystal Beast, one draw per turn.
do
 if Duel.GetFlagEffect(0,0x52414B06)==0 then
  Duel.RegisterFlagEffect(0,0x52414B06,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used,pending=-1,false
  local spellType=TYPE_SPELL|TYPE_CONTINUOUS
  local function reward(tp)
   if not pending then return end
   pending=false
   if used==D.GetTurnCount() or D.GetFieldGroupCount(tp,LOCATION_DECK,0)<2
     or not D.IsPlayerCanDraw(tp,1) then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.Draw(tp,1,REASON_EFFECT)
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_DESTROYED,function(e,tp,eg)
   if used==D.GetTurnCount() or pending then return end
   for c in eg:Iter() do
    if c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp
      and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_SZONE)
      and c:IsPreviousPosition(POS_FACEUP)
      and c:IsOriginalType(TYPE_MONSTER) and c:IsSetCard(0x1034)
      and (c:GetPreviousTypeOnField()&spellType)==spellType then
     pending=true
     break
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
