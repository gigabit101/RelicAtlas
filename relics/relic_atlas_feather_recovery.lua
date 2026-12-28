-- Relic Atlas: Feather Recovery.
do
 if Duel.GetFlagEffect(0,0x52414902)==0 then
  Duel.RegisterFlagEffect(0,0x52414902,0,0,1)
  local last=-1
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_REMOVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if rp~=0 or not re or last==Duel.GetTurnCount() then return end
   local handler=re:GetHandler()
   if not handler or handler:GetOriginalCode()==0 then return end
   for c in eg:Iter() do
    if c:GetOwner()==0 and c:IsType(TYPE_MONSTER) and c:IsSetCard(0x33)
       and c:IsReason(REASON_COST) and c:GetReasonPlayer()==rp then
     last=Duel.GetTurnCount()
     Relic.Flash()
     Duel.Recover(0,500,REASON_EFFECT)
     return
    end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
