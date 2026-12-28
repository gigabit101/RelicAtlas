-- Relic Atlas: Ivory Restoration.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414C01)==0 then
  Duel.RegisterFlagEffect(0,0x52414C01,0,0,1)
  local used=-1
  local pending={}
  local busy=false
  local function eligible(c,p)
   return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() and c:IsOwner(p)
     and (c:GetOriginalCode()==89631139 or c:IsOriginalCodeRule(89631139))

  end
  local function reward(p)
   local candidates=pending
   pending={}
   if busy or used==D.GetTurnCount() or not next(candidates) then return end
   local g=D.GetMatchingGroup(function(c)
    return eligible(c,p) and c:IsAbleToGrave() and candidates[c:GetCardID()]==c:GetFieldID()
   end,p,LOCATION_REMOVED,0,nil)
   if #g==0 then return end
   local c
   if #g==1 then c=g:GetFirst()
   else
    Relic.Show()
    D.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
    c=g:Select(p,1,1,nil):GetFirst()
   end
   if not c then return end
   busy=true
   local moved=D.SendtoGrave(c,REASON_EFFECT)
   busy=false
   if moved>0 and c:IsLocation(LOCATION_GRAVE) then
    used=D.GetTurnCount()
    Relic.Flash()
   end
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_REMOVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if busy or used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if eligible(c,tp) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_COST)
       and c:GetReasonPlayer()==1-tp then
     pending[c:GetCardID()]=c:GetFieldID()
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_CHAIN_END)
  f:SetOperation(function(e,tp) reward(tp) end)
  Duel.RegisterEffect(f,0)
 end
end
