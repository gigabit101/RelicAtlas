-- Shattered Pendulum: recover the exact destroyed Odd-Eyes from the Extra Deck.
do
 if Duel.GetFlagEffect(0,0x52415008)==0 then
  Duel.RegisterFlagEffect(0,0x52415008,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local leaving,pending={},{}
  local function odd(c,tp)
   return c:IsOwner(tp) and c:IsSetCard(0x99) and c:IsOriginalType(TYPE_MONSTER)
    and c:IsOriginalType(TYPE_PENDULUM)
    and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)
  end
  local function reward(tp)
   local claims=pending
   pending={}
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(function(c)
    return c:IsFaceup() and odd(c,tp) and c:IsAbleToHand()
     and claims[c:GetCardID()]==c:GetFieldID()
   end,tp,LOCATION_EXTRA,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    used=D.GetTurnCount()
    D.ConfirmCards(1-tp,c)
    Relic.Flash()
   end
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_LEAVE_FIELD_P,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    leaving[id]=nil
    if c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_PZONE) and odd(c,tp)
      and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp then
     leaving[id]=c:GetReasonEffect()
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local source=leaving[id]
    leaving[id]=nil
    if used~=D.GetTurnCount() and source and c:GetReasonEffect()==source
      and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp
      and c:IsPreviousControler(tp) and c:IsPreviousPosition(POS_FACEUP)
      and c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() and odd(c,tp) then
     pending[id]=c:GetFieldID()
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) leaving={} end)
 end
end
