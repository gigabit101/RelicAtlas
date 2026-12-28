-- Eternal Guard: prevent ONLY the own Eternal Soul's forced leave-field wipe.
do
 if Duel.GetFlagEffect(0,0x52414C06)==0 then
  Duel.RegisterFlagEffect(0,0x52414C06,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=false
  local active=nil
  local function soul(re,tp)
   local c=re and re:GetHandler()
   return c and c:GetOriginalCode()==48680970 and c:IsOriginalType(TYPE_TRAP)
    and c:IsOwner(tp) and c:IsPreviousControler(tp)
    and c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousPosition(POS_FACEUP)
    and re:GetCode()==EVENT_LEAVE_FIELD and re:IsHasType(EFFECT_TYPE_TRIGGER_F)
    and re:IsHasCategory(CATEGORY_DESTROY)
  end
  local function eligible(c,tp,re)
   return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and c:IsMonster() and c:IsRace(RACE_SPELLCASTER)
    and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_BATTLE|REASON_REPLACE)
    and c:GetReasonPlayer()==tp and c:GetReasonEffect()==re
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EFFECT_DESTROY_REPLACE)
  e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
   if used or rp~=tp or not soul(re,tp) or not eg:IsExists(eligible,1,nil,tp,re) then return false end
   if chk==0 then return true end
   used=true
   active=re
   Relic.Flash()
   return true
  end)
  e:SetValue(function(e,c)
   return active and eligible(c,e:GetHandlerPlayer(),active)
  end)
  e:SetOperation(function() active=nil end)
  Duel.RegisterEffect(e,0)
 end
end
