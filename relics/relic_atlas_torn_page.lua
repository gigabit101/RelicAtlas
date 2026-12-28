-- Relic Atlas: Torn Page.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52415003)==0 then
  Duel.RegisterFlagEffect(0,0x52415003,0,0,1)
  local used=false
  local leaving={}
  local pending={}
  local function book(c)
   local code=c:GetOriginalCodeRule()
   return code==15259703 or code==43175858
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  local function reward(p)
   local candidates=pending
   pending={}
   if used or not next(candidates) then return end
   local g=D.GetMatchingGroup(function(c)
    return c:IsOwner(p) and candidates[c:GetCardID()]==c:GetFieldID() and c:IsAbleToHand()
   end,p,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
   local c=g:Select(p,0,1,nil):GetFirst()
   if c and D.SendtoHand(c,p,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) and c:IsOwner(p) then
    used=true
    Relic.Flash()
    D.ConfirmCards(1-p,c)
   end
  end
  register(EVENT_LEAVE_FIELD_P,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    leaving[id]=nil
    if not used and book(c) and c:IsLocation(LOCATION_SZONE|LOCATION_FZONE)
     and c:IsSpell() and c:IsFaceup() and c:IsOwner(tp) and c:IsControler(tp)
     and c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp then
     leaving[id]=true
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local qualified=leaving[id]
    leaving[id]=nil
    if qualified and not used and c:IsLocation(LOCATION_GRAVE) and c:IsOwner(tp)
     and c:IsPreviousLocation(LOCATION_SZONE|LOCATION_FZONE) and c:IsPreviousControler(tp)
     and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp then
     pending[id]=c:GetFieldID()
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_LEAVE_GRAVE,function(e,tp,eg)
   for c in eg:Iter() do pending[c:GetCardID()]=nil end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
