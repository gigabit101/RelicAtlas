-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415301
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=false
local pending={}
local function ready(p)
 return not used
end
local function reward(p)
 local records=pending pending={}
 if not ready(p) then return end
 local g=D.GetMatchingGroup(function(c)
  return piece(c) and c:IsOwner(p) and records[c:GetCardID()]==c:GetFieldID()
    and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
 end,p,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Relic.Show()
 D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
 local c=g:Select(p,1,1,nil):GetFirst()
 if c and D.SendtoHand(c,p,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
  used=true
  Relic.Flash()
  D.ConfirmCards(1-p,c)
  -- Fusion-exclusive bonus is enabled by its independent native flag.
  if D.GetFlagEffect(p,0x52415309)>0 and D.GetFlagEffect(p,0x52415319)==0 then
   local previous=c:GetOriginalCodeRule()
   local other=D.GetMatchingGroup(function(m)
    return piece(m) and m:IsOwner(p) and m:GetOriginalCodeRule()~=previous
     and m:IsAbleToDeck() and not m:IsHasEffect(EFFECT_NECRO_VALLEY)
   end,p,LOCATION_GRAVE,0,nil)
   if #other>0 then
    Relic.Show() D.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)
    local m=other:Select(p,0,1,nil):GetFirst()
    if m then
     D.DisableShuffleCheck()
     if D.SendtoDeck(m,nil,SEQ_DECKTOP,REASON_EFFECT)>0 and m:IsLocation(LOCATION_DECK) then
      D.RegisterFlagEffect(p,0x52415319,0,0,1) Relic.Flash()
     end
    end
   end
  end
 end
end
reg(EVENT_TO_GRAVE,function(e,tp,eg,ep,ev,re,r,rp)
 if not ready(tp) then return end
 local opponent=1-tp
 for c in eg:Iter() do
  if piece(c) and c:IsOwner(tp) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_COST|REASON_RULE)
    and c:GetReasonPlayer()==opponent and c:IsLocation(LOCATION_GRAVE) and c:IsPreviousLocation(LOCATION_HAND) and c:IsReason(REASON_DISCARD) then
    pending[c:GetCardID()]=c:GetFieldID()
  end
 end
 if D.GetCurrentChain()==0 then reward(tp) end
end)
reg(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415302
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local pending={}
local function ready(p)
 return used~=D.GetTurnCount()
end
local function reward(p)
 local records=pending pending={}
 if not ready(p) then return end
 local g=D.GetMatchingGroup(function(c)
  return piece(c) and c:IsOwner(p) and records[c:GetCardID()]==c:GetFieldID()
    and c:IsFaceup() and c:IsAbleToGrave()
 end,p,LOCATION_REMOVED,0,nil)
 if #g==0 then return end
 Relic.Show()
 D.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
 local c=g:Select(p,1,1,nil):GetFirst()
 if c and D.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
  used=D.GetTurnCount()
  Relic.Flash()

  -- Fusion-exclusive bonus is enabled by its independent native flag.
  if D.GetFlagEffect(p,0x52415309)>0 and D.GetFlagEffect(p,0x52415319)==0 then
   local previous=c:GetOriginalCodeRule()
   local other=D.GetMatchingGroup(function(m)
    return piece(m) and m:IsOwner(p) and m:GetOriginalCodeRule()~=previous
     and m:IsAbleToDeck() and not m:IsHasEffect(EFFECT_NECRO_VALLEY)
   end,p,LOCATION_GRAVE,0,nil)
   if #other>0 then
    Relic.Show() D.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)
    local m=other:Select(p,0,1,nil):GetFirst()
    if m then
     D.DisableShuffleCheck()
     if D.SendtoDeck(m,nil,SEQ_DECKTOP,REASON_EFFECT)>0 and m:IsLocation(LOCATION_DECK) then
      D.RegisterFlagEffect(p,0x52415319,0,0,1) Relic.Flash()
     end
    end
   end
  end
 end
end
reg(EVENT_REMOVE,function(e,tp,eg,ep,ev,re,r,rp)
 if not ready(tp) then return end
 local opponent=1-tp
 for c in eg:Iter() do
  if piece(c) and c:IsOwner(tp) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_COST|REASON_RULE)
    and c:GetReasonPlayer()==opponent and c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() then
    pending[c:GetCardID()]=c:GetFieldID()
  end
 end
 if D.GetCurrentChain()==0 then reward(tp) end
end)
reg(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

-- Fusion-exclusive availability flag. Base effects share a once-per-duel guard.
do
 if Duel.GetFlagEffect(0,0x52415309)==0 then Duel.RegisterFlagEffect(0,0x52415309,0,0,1) end
end
