-- Crystal Reconstruction: recover one exact stored Crystal Beast spent this turn.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414B07)==0 then
  Duel.RegisterFlagEffect(0,0x52414B07,0,0,1)
  local used=-1
  local pending={}
  local busy=false
  local function mainbeast(c)
   local t=c:GetOriginalType()
   return c:IsOriginalSetCard(SET_CRYSTAL_BEAST) and (t&TYPE_MONSTER)~=0
     and (t&(TYPE_EXTRA|TYPE_TOKEN))==0
  end
  local function finish(tp)
   if busy or used==D.GetTurnCount() or not next(pending) or D.GetCurrentChain()~=0 then return end
   local candidates=pending
   pending={}
   local g=D.GetMatchingGroup(aux.NecroValleyFilter(function(c)
    return c:IsOwner(tp) and mainbeast(c) and c:IsAbleToHand()
      and candidates[c:GetCardID()]==c:GetFieldID()
   end),tp,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   busy=true
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    used=D.GetTurnCount()
    D.ConfirmCards(1-tp,c)
    Relic.Flash()
   end
   busy=false
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_TO_GRAVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if busy or used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    local prev=c:GetPreviousTypeOnField()
    if c:IsOwner(tp) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_SZONE)
      and c:IsPreviousPosition(POS_FACEUP) and (prev&(TYPE_SPELL|TYPE_CONTINUOUS))==(TYPE_SPELL|TYPE_CONTINUOUS)
      and mainbeast(c) and c:IsLocation(LOCATION_GRAVE)
      and c:GetReasonPlayer()==tp and c:GetReasonEffect()~=nil
      and (c:IsReason(REASON_COST) or c:IsReason(REASON_EFFECT)) then
     pending[c:GetCardID()]=c:GetFieldID()
    end
   end
  end)
  Duel.RegisterEffect(e,0)
  for _,event in ipairs({EVENT_CHAIN_END,EVENT_ADJUST}) do
   local f=Effect.GlobalEffect()
   f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   f:SetCode(event)
   f:SetOperation(function(e,tp) finish(tp) end)
   Duel.RegisterEffect(f,0)
  end
 end
end

do
 local guard=0x52414B08
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local function stored(c)
   return c:IsFaceup() and c:IsLocation(LOCATION_SZONE) and c:GetSequence()<5
    and not c:IsLocation(LOCATION_PZONE)
    and c:IsType(TYPE_SPELL) and c:IsType(TYPE_CONTINUOUS)
    and not c:IsType(TYPE_EQUIP|TYPE_PENDULUM)
    and c:IsOriginalType(TYPE_MONSTER) and c:IsOriginalSetCard(0x1034)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c)
   return c:IsFaceup() and c:IsMonster() and c:IsSetCard(0x2034)
  end)
  e:SetValue(function()
   local names={}
   local n=0
   for c in Duel.GetMatchingGroup(stored,0,LOCATION_SZONE,0,nil):Iter() do
    local code=c:GetOriginalCodeRule()
    if code and code>0 and not names[code] then
     names[code]=true
     n=n+1
    end
   end
   return n*300
  end)
  Duel.RegisterEffect(e,0)
 end
end

-- Rainbow Ascension: fusion-exclusive, once-per-duel optional preparation.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414B0A)==0 then
  Duel.RegisterFlagEffect(0,0x52414B0A,0,0,1)
  local used,busy,dirty=false,false,false
  local function beast(c)
   local t=c:GetOriginalType()
   return c:IsOriginalSetCard(SET_CRYSTAL_BEAST) and (t&TYPE_MONSTER)~=0
     and (t&(TYPE_EXTRA|TYPE_TOKEN))==0
  end
  -- Resolve printed alternate-art aliases without counting one name twice.
  local function original_name(c)
   if c.GetOriginalCodeRule then
    local code=c:GetOriginalCodeRule()
    if code and code~=0 then return code end
   end
   return c:GetOriginalCode()
  end
  local function names(tp)
   local seen,n={},0
   for c in D.GetMatchingGroup(function(c)
    return beast(c) and ((c:IsLocation(LOCATION_GRAVE) and c:IsOwner(tp))
      or (c:IsOnField() and c:IsFaceup()))
   end,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,nil):Iter() do
    local k=original_name(c)
    if k~=0 and not seen[k] then seen[k]=true n=n+1 end
   end
   return seen,n
  end
  local function missing(tp,seen)
   return D.GetMatchingGroup(function(c)
    return beast(c) and c:IsOwner(tp) and not seen[original_name(c)] and c:IsAbleToGrave()
   end,tp,LOCATION_DECK,0,nil)
  end
  local function dragon(tp)
   return D.GetMatchingGroup(function(c)
    return c:IsOwner(tp) and original_name(c)==79856792 and c:IsAbleToHand()
   end,tp,LOCATION_DECK,0,nil)
  end
  local function finish(tp)
   if used or busy or not dirty or D.GetCurrentChain()~=0 then return end
   dirty=false
   local seen,n=names(tp)
   if n<5 then return end
   if (n>=7 or #missing(tp,seen)==0) and #dragon(tp)==0 then return end
   busy=true
   Relic.Show()
   if not D.SelectYesNo(tp,94) then busy=false return end
   local changed=false
   for i=1,2 do
    seen,n=names(tp)
    if n>=7 then break end
    local g=missing(tp,seen)
    if #g==0 then break end
    D.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local c=g:Select(tp,1,1,nil):GetFirst()
    if not c or D.SendtoGrave(c,REASON_EFFECT)<=0 then break end
    changed=true
    if not c:IsLocation(LOCATION_GRAVE) then break end
   end
   local g=dragon(tp)
   if #g>0 then
    D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local c=g:Select(tp,1,1,nil):GetFirst()
    if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 then
     changed=true
     if c:IsLocation(LOCATION_HAND) then D.ConfirmCards(1-tp,c) end
    end
   end
   if changed then used=true Relic.Flash() end
   dirty=false
   busy=false
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_MOVE)
  e:SetOperation(function(e,tp,eg)
   if used or busy then return end
   for c in eg:Iter() do
    if beast(c) and ((c:IsControler(tp) and (c:IsOnField() or c:IsLocation(LOCATION_GRAVE)))
      or (c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD|LOCATION_GRAVE))) then
     dirty=true
     break
    end
   end
  end)
  Duel.RegisterEffect(e,0)
  -- Flip summons can make a new face-up name without a location move.
  for _,event in ipairs({EVENT_FLIP_SUMMON_SUCCESS,EVENT_CHANGE_POS}) do
   local flip=e:Clone()
   flip:SetCode(event)
   Duel.RegisterEffect(flip,0)
  end
  for _,event in ipairs({EVENT_CHAIN_END,EVENT_ADJUST}) do
   local f=Effect.GlobalEffect()
   f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   f:SetCode(event)
   f:SetOperation(function(e,tp) finish(tp) end)
   Duel.RegisterEffect(f,0)
  end
 end
end
