-- Malicious Loop: recover the same Destiny HERO that banished itself as its own effect cost.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414D06)==0 then
  Duel.RegisterFlagEffect(0,0x52414D06,0,0,1)
  local used=-1
  local pending={}
  local busy=false
  local function eligible(c,tp)
   return c:IsOwner(tp) and c:IsFaceup() and c:IsLocation(LOCATION_REMOVED)
     and c:IsOriginalSetCard(SET_DESTINY_HERO) and c:IsMonster() and c:IsAbleToGrave()
  end
  local function finish(tp)
   if busy or used==D.GetTurnCount() or not next(pending) or D.GetCurrentChain()~=0 then return end
   local candidates=pending
   pending={}
   local g=D.GetMatchingGroup(function(c)
    return eligible(c,tp) and candidates[c:GetCardID()]==c:GetFieldID()
   end,tp,LOCATION_REMOVED,0,nil)
   if #g==0 then return end
   busy=true
   local c=g:GetFirst()
   if #g>1 then
    Relic.Show()
    D.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    c=g:Select(tp,1,1,nil):GetFirst()
   end
   if c and D.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
    used=D.GetTurnCount()
    Relic.Flash()
   end
   busy=false
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_REMOVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if busy or used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    local reason=c:GetReasonEffect()
    if eligible(c,tp) and c:IsPreviousLocation(LOCATION_GRAVE)
      and c:IsPreviousControler(tp) and c:GetReasonPlayer()==tp and c:IsReason(REASON_COST)
      and reason and reason:GetHandler()==c and reason:GetHandlerPlayer()==tp then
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
