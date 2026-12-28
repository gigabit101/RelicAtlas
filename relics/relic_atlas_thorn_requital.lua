do
 local guard=0x52414A04
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local turn,paid=-1,0
  local function qualifies(c,tp)
   if not c:IsPreviousControler(1) or not c:IsPreviousLocation(LOCATION_SZONE|LOCATION_FZONE|LOCATION_PZONE)
    or not c:IsPreviousTypeOnField(TYPE_SPELL|TYPE_TRAP)
    or not c:IsReason(REASON_DESTROY) or not c:IsReason(REASON_EFFECT)
    or c:GetReasonPlayer()~=tp then return false end
   local re=c:GetReasonEffect()
   local h=re and re:GetHandler()
   return h and h:IsSetCard(0x1123) and h:IsMonster()
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_DESTROYED)
  e:SetOperation(function(e,tp,eg)
   local t=Duel.GetTurnCount()
   if t~=turn then turn=t paid=0 end
   local n=eg:FilterCount(qualifies,nil,tp)
   local amount=math.min(900-paid,n*300)
   if amount<=0 then return end
   paid=paid+amount
   Relic.Flash()
   local damage=Duel.Damage
   damage(1,amount,REASON_EFFECT)
  end)
  Duel.RegisterEffect(e,0)
 end
end
