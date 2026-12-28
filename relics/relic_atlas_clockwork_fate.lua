-- Clockwork Fate: one native Clock Counter for a Destiny HERO sent by effect.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414D05)==0 then
  Duel.RegisterFlagEffect(0,0x52414D05,0,0,1)
  local used=-1
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_TO_GRAVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() then return end
   local tower=D.GetFieldCard(tp,LOCATION_FZONE,0)
   if not tower or tower:GetOriginalCode()~=75041269 or not tower:IsOwner(tp)
     or not tower:IsControler(tp) or not tower:IsFaceup() or tower:IsDisabled()
     or not tower:IsCanAddCounter(0x1b,1) then return end
   for c in eg:Iter() do
    local reason=c:GetReasonEffect()
    local handler=reason and reason:GetHandler()
    if c:IsOwner(tp) and c:IsControler(tp) and c:IsLocation(LOCATION_GRAVE)
      and c:IsOriginalSetCard(SET_DESTINY_HERO) and c:IsMonster()
      and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_COST|REASON_RULE)
      and handler and handler:GetOriginalCode()~=0 then
     local before=tower:GetCounter(0x1b)
     tower:AddCounter(0x1b,1)
     if tower:GetCounter(0x1b)>before then
      used=D.GetTurnCount()
      Relic.Flash()
     end
     break
    end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
