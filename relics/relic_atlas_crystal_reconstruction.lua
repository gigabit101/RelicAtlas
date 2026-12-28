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
