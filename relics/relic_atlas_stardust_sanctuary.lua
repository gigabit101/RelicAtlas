-- Stardust Sanctuary: original Stardust Dragon's own End Phase return.
do
 if Duel.GetFlagEffect(0,0x52414907)==0 then
  Duel.RegisterFlagEffect(0,0x52414907,0,0,1)
  local used=false
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used or not re or rp~=0 or re:GetCode()~=EVENT_PHASE+PHASE_END then return end
   for c in eg:Iter() do
    local player=c:GetControler()
    if c:IsFaceup() and c:IsControler(0) and c:IsSummonPlayer(0)
      and c:GetOriginalCode()==44508094 and c:IsSummonLocation(LOCATION_GRAVE)
      and re:GetHandler()==c and c:GetReasonEffect()==re
      and Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>=2 and Duel.IsPlayerCanDraw(player,1) then
     used=true
     Relic.Flash()
     Duel.Draw(0,1,REASON_EFFECT)
     break
    end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
