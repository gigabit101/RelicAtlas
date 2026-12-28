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

do
 local guard=0x52414904
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local function eligible(c,e)
   return c:IsFaceup() and c:IsMonster() and c:IsPosition(POS_FACEUP_ATTACK)
    and c:IsControler(1) and not c:IsType(TYPE_LINK)
    and not c:IsStatus(STATUS_BATTLE_DESTROYED) and not c:IsHasEffect(EFFECT_CANNOT_CHANGE_POSITION)
    and not c:IsImmuneToEffect(e)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_BATTLE_DESTROYED)
  e:SetOperation(function(e,tp,eg)
   local turn=Duel.GetTurnCount()
   if used==turn then return end
   local victim=nil
   for t in eg:Iter() do
    if t:IsPreviousControler(1) and t:IsPreviousLocation(LOCATION_MZONE) and t:IsReason(REASON_BATTLE) then
     local c=t:GetReasonCard()
     if c and c:IsSetCard(0x33) and c:IsType(TYPE_SYNCHRO)
      and ((c:IsLocation(LOCATION_MZONE) and c:IsControler(0) and c:IsFaceup())
       or (c:IsReason(REASON_BATTLE) and c:IsPreviousLocation(LOCATION_MZONE)
        and c:IsPreviousControler(0) and c:IsPreviousPosition(POS_FACEUP))) then
      victim=t
      break
     end
    end
   end
   if not victim then return end
   local g=Duel.GetMatchingGroup(eligible,0,0,LOCATION_MZONE,victim,e)
   if #g==0 then return end
   Relic.Show()
   Duel.Hint(HINT_SELECTMSG,0,HINTMSG_POSCHANGE)
   local c=g:Select(0,0,1,nil):GetFirst()
   if not c or not eligible(c,e) then return end
   local change=Duel.ChangePosition
   if change(c,POS_FACEUP_DEFENSE)>0 then
    used=turn
    Relic.Flash()
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
