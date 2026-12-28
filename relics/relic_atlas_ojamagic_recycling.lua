do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414D03
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local tracked,pending={},{}
  local function magic(re,p)
   local h=re and re:GetHandler()
   if h and h:GetOriginalCodeRule()==24643836 and h:IsSpell() and h:IsOwner(p)
    and h:IsLocation(LOCATION_GRAVE) and re:GetCode()==EVENT_TO_GRAVE
    and re:IsHasType(EFFECT_TYPE_TRIGGER_F) and re:GetHandlerPlayer()==p then
    return h
   end
  end
  local function register(code,op)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(op)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_CHAINING,function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() or rp~=tp then return end
   local h=magic(re,tp)
   if h then
    tracked[re]={card=h,id=h:GetCardID(),field=h:GetFieldID()}
   end
  end)
  register(EVENT_TO_HAND,function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() or #eg~=3 or rp~=tp then return end
   local h=magic(re,tp)
   local record=tracked[re]
   if not h or not record or record.card~=h or record.id~=h:GetCardID()
    or record.field~=h:GetFieldID() then return end
   local seen={}
   for c in eg:Iter() do
    local code=c:GetCode()
    if (code~=12482652 and code~=42941100 and code~=79335209) or seen[code]
      or not c:IsControler(tp) or not c:IsLocation(LOCATION_HAND)
      or not c:IsPreviousControler(tp) or not c:IsPreviousLocation(LOCATION_DECK)
      or c:GetReasonPlayer()~=tp or not c:IsReason(REASON_EFFECT)
      or c:GetReasonEffect()~=re then return end
    seen[code]=true
   end
   if seen[12482652] and seen[42941100] and seen[79335209] then
    pending[record.id]=record.field
   end
  end)
  register(EVENT_CHAIN_END,function(e,tp)
   local cards=pending
   tracked,pending={},{}
   local turn=D.GetTurnCount()
   if used==turn or not next(cards) then return end
   local g=D.GetMatchingGroup(function(c)
    return c:GetOriginalCodeRule()==24643836 and c:IsOwner(tp)
     and cards[c:GetCardID()]==c:GetFieldID() and c:IsAbleToDeck()
     and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
   end,tp,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
   local c=g:Select(tp,0,1,nil):GetFirst()
   if not c or not c:IsLocation(LOCATION_GRAVE) or cards[c:GetCardID()]~=c:GetFieldID()
    or not c:IsAbleToDeck() or c:IsHasEffect(EFFECT_NECRO_VALLEY) then return end
   if D.SendtoDeck(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 and c:IsLocation(LOCATION_DECK) then
    used=turn
    Relic.Flash()
   end
  end)
 end
end
