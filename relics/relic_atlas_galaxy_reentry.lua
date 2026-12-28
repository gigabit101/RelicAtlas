-- Galaxy Reentry: the same Photon Dragon actually returns after its own temporary banishment.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414E05)==0 then
  Duel.RegisterFlagEffect(0,0x52414E05,0,0,1)
  local used=-1
  local pending={}
  local function photon(c)
   return c and (c.GetOriginalCodeRule and c:GetOriginalCodeRule()==93717133
      or c:GetOriginalCode()==93717133)
  end
  local function own_effect(c,re,tp)
   return re and re:GetHandler()==c and re:IsMonsterEffect()
      and re:IsHasType(EFFECT_TYPE_QUICK_O) and re:GetCode()==EVENT_FREE_CHAIN
      and c:GetReasonPlayer()==tp
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_REMOVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if not eg then return end
   for c in eg:Iter() do
    local reason=c:GetReasonEffect()
    if photon(c) and c:IsOwner(tp) and c:IsFaceup() and c:IsPreviousLocation(LOCATION_MZONE)
      and c:IsPreviousControler(tp) and c:IsReason(REASON_EFFECT) and c:IsReason(REASON_TEMPORARY)
      and own_effect(c,reason,tp) and re==reason and D.IsBattlePhase() then
     pending[c:GetCardID()]={field=c:GetFieldID(),effect=reason,turn=D.GetTurnCount()}
    end
   end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_MOVE)
  f:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if not eg then return end
   for c in eg:Iter() do
    local k=c:GetCardID()
    local rec=pending[k]
    if rec then
     if c:IsLocation(LOCATION_REMOVED) and c:GetFieldID()==rec.field then
      -- The original banishment's own move happens immediately after EVENT_REMOVE.
     else
      pending[k]=nil
      -- Native ReturnToField retains the removal reason-effect and the card's
      -- own temporary-return flag. Generic summons use another reason-effect.
      if used~=D.GetTurnCount() and rec.turn==D.GetTurnCount()
        and photon(c) and c:IsOwner(tp) and c:IsControler(tp) and c:IsFaceup()
        and c:IsLocation(LOCATION_MZONE) and c:IsPreviousLocation(LOCATION_REMOVED)
        and c:GetFlagEffect(93717133)>0 and c:GetReasonEffect()==rec.effect and re==rec.effect
        and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_SPSUMMON)
        and D.GetCurrentPhase()==PHASE_BATTLE and D.GetCurrentChain()==0 then
       used=D.GetTurnCount()
       Relic.Flash()
       D.Recover(tp,800,REASON_EFFECT)
      end
     end
    end
   end
  end)
  Duel.RegisterEffect(f,0)
  local cleanup=Effect.GlobalEffect()
  cleanup:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  cleanup:SetCode(EVENT_PHASE|PHASE_END)
  cleanup:SetCountLimit(1)
  cleanup:SetOperation(function() pending={} end)
  Duel.RegisterEffect(cleanup,0)
 end
end
