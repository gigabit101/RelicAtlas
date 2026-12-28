do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414A02
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local pending=false
  local function eligible(c,p)
   return c:IsFaceup() and c:IsOwner(p) and c:IsMonster()
     and c:IsRace(RACE_PLANT) and c:IsAbleToGrave()
  end
  local function reward(p)
   if not pending or used==D.GetTurnCount() then return end
   pending=false
   if not D.IsExistingMatchingCard(eligible,p,LOCATION_REMOVED,0,1,nil,p) then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
   local c=D.SelectMatchingCard(p,eligible,p,LOCATION_REMOVED,0,1,1,nil,p):GetFirst()
   if not c then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.SendtoGrave(c,REASON_EFFECT)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_DESTROYED)
  e:SetOperation(function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    local re=c:GetReasonEffect()
    local h=re and re:GetHandler()
    if c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp and c:IsPreviousControler(1-tp)
      and h and h:IsMonster() and h:IsSetCard(0x1123) then
     pending=true
     break
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_CHAIN_END)
  f:SetOperation(function(e,tp) reward(tp) end)
  Duel.RegisterEffect(f,0)
 end
end
