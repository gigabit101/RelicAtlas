do
 local guard=0x52414903
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=false
  local function eligible(c,tp)
   return c:IsCode(91351370) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_CONTINUOUS)
    and c:IsPreviousControler(0) and c:IsPreviousLocation(LOCATION_SZONE)
    and c:IsReason(REASON_EFFECT) and c:IsReason(REASON_DESTROY)
    and c:GetReasonPlayer()==1-tp and c:GetOwner()==tp
    and c:IsLocation(LOCATION_GRAVE) and not c:IsForbidden()
    and not c:IsHasEffect(EFFECT_NECRO_VALLEY) and c:CheckUniqueOnField(tp)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_DESTROYED)
  e:SetOperation(function(e,tp,eg)
   if used or Duel.GetLocationCount(0,LOCATION_SZONE)<=0 then return end
   local g=eg:Filter(eligible,nil,tp)
   if #g==0 then return end
   Relic.Show()
   Duel.Hint(HINT_SELECTMSG,0,HINTMSG_TOFIELD)
   local c=g:Select(0,0,1,nil):GetFirst()
   if not c or not eligible(c,tp) or Duel.GetLocationCount(0,LOCATION_SZONE)<=0 then return end
   -- Placing a Continuous Spell is not a card activation.
   local move=Duel.MoveToField
   if move(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
    used=true
    Relic.Flash()
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
