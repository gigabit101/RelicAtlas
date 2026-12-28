-- Hunting Season: reward a successful opposing-card destruction by the actual Hunting Ground trigger.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414F06)==0 then
  Duel.RegisterFlagEffect(0,0x52414F06,0,0,1)
  local used=-1
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_DESTROYED)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() or not eg or rp~=tp or not re
     or not re:IsHasType(EFFECT_TYPE_TRIGGER_F) or re:GetCode()~=(EVENT_CUSTOM+75782277) then return end
   local h=re:GetHandler()
   if not h or h:GetOriginalCode()~=75782277 or not h:IsControler(tp)
     or re:GetHandlerPlayer()~=tp or not h:IsSpell() then return end
   for c in eg:Iter() do
    if c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousControler(tp~1)
      and c:IsReason(REASON_EFFECT) and c:GetReasonEffect()==re and c:GetReasonPlayer()==tp then
     used=D.GetTurnCount()
     Relic.Flash()
     D.Recover(tp,600,REASON_EFFECT)
     break
    end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
