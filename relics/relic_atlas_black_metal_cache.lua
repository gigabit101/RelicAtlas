-- Relic Atlas: Black Metal Cache.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414F03)==0 then
  Duel.RegisterFlagEffect(0,0x52414F03,0,0,1)
  local function red(c) return c:IsSetCard(0x3b) or c:IsCode(74677422,64335804) or c:GetOriginalCode()==74677422 or c:GetOriginalCode()==64335804 end
  local used=-1
  local leaving={}
  local pending={}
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
   if used==D.GetTurnCount() or not next(candidates) then return end
   local g=D.GetMatchingGroup(function(c)
    return c:IsOwner(p) and c:GetFieldID()==candidates[c:GetCardID()] and c:IsAbleToHand()
   end,p,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
   local c=g:Select(p,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,p,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) and c:IsOwner(p) then
    used=D.GetTurnCount()
    Relic.Flash()
    D.ConfirmCards(1-p,c)
   end
  end
  register(EVENT_LEAVE_FIELD_P,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    leaving[id]=nil
    if c:IsLocation(LOCATION_SZONE) and c:IsFaceup() and c:IsSpell() and c:IsType(TYPE_EQUIP)
     and c:IsOwner(tp) and c:IsControler(tp) and c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT)
     and c:GetReasonPlayer()==1-tp then
     local target=c:GetEquipTarget()
     if target and target:IsLocation(LOCATION_MZONE) and target:IsFaceup() and target:IsControler(tp)
       and red(target) then
      leaving[id]=true
     end
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local qualified=leaving[id]
    leaving[id]=nil
    if qualified and used~=D.GetTurnCount() and c:IsLocation(LOCATION_GRAVE) and c:IsOwner(tp)
     and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_SZONE)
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
