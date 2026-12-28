-- Relic Atlas: Destiny Ledger.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414D08)==0 then
  Duel.RegisterFlagEffect(0,0x52414D08,0,0,1)
  local used=false
  local pending=nil
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_DRAW,function(e,tp,eg,ep,ev,re,r,rp)
   if used or pending or ep~=tp or rp~=tp or (r&REASON_EFFECT)==0 or not re
      or not re:IsHasType(EFFECT_TYPE_ACTIVATE) or not eg or eg:GetCount()==0 then return end
   local spell=re:GetHandler()
   if not spell or spell:GetOriginalCode()~=45809008 or not spell:IsSpell() or not spell:IsOwner(tp)
      or not spell:IsLocation(LOCATION_SZONE|LOCATION_GRAVE) then return end
   for c in eg:Iter() do
    if c:GetReasonEffect()==re and c:GetReasonPlayer()==tp then
     pending={card=spell,id=spell:GetCardID(),field=spell:GetFieldID(),grave=spell:IsLocation(LOCATION_GRAVE)}
     return
    end
   end
  end)
  register(EVENT_MOVE,function(e,tp,eg)
   if not pending or not eg then return end
   for c in eg:Iter() do
    if c==pending.card and c:GetCardID()==pending.id then
     if not pending.grave and c:IsLocation(LOCATION_GRAVE) and c:IsPreviousLocation(LOCATION_SZONE)
        and c:IsPreviousControler(tp) and c:IsOwner(tp) and c:IsReason(REASON_RULE) then
      pending.grave=true
      pending.field=c:GetFieldID()
     elseif not pending.grave or not c:IsLocation(LOCATION_GRAVE) or c:GetFieldID()~=pending.field then
      pending=nil
     end
     return
    end
   end
  end)
  register(EVENT_CHAIN_END,function(e,tp)
   local claim=pending
   pending=nil
   if used or not claim or not claim.grave then return end
   local c=claim.card
   if c:GetCardID()~=claim.id or c:GetFieldID()~=claim.field or not c:IsOwner(tp)
      or not c:IsLocation(LOCATION_GRAVE) or not c:IsAbleToHand() then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local chosen=Group.FromCards(c):Select(tp,0,1,nil):GetFirst()
   if not chosen then return end
   if D.SendtoHand(chosen,tp,REASON_EFFECT)>0 and chosen:IsLocation(LOCATION_HAND) and chosen:IsOwner(tp) then
    used=true
    Relic.Flash()
    D.ConfirmCards(1-tp,chosen)
   end
  end)
 end
end
