do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414B02
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local pending=false
  local family={[74157028]=true,[1546123]=true,[82315403]=true,[30275298]=true,[30275299]=true,
    [64599569]=true,[79229522]=true,[84058253]=true,[87116928]=true}
  local function fusion(c)
   return c:IsType(TYPE_FUSION) and (c:IsSetCard(0x1093) or family[c:GetOriginalCode()])
  end
  local function eligible(c,p)
   return c:IsFaceup() and c:IsOwner(p) and c:IsMonster() and c:IsSetCard(0x1093)
    and (c:GetOriginalType()&(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK))==0 and c:IsAbleToHand()
  end
  local function reward(p)
   if not pending or used==D.GetTurnCount() then return end
   pending=false
   if not D.IsExistingMatchingCard(eligible,p,LOCATION_REMOVED,0,1,nil,p) then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
   local c=D.SelectMatchingCard(p,eligible,p,LOCATION_REMOVED,0,1,1,nil,p):GetFirst()
   if not c then return end
   used=D.GetTurnCount()
   Relic.Flash()
   if D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then D.ConfirmCards(1-p,c) end
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_DESTROYED)
  e:SetOperation(function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE) and fusion(c) then
     local reason=c:GetReasonCard()
     if (c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
      or (c:IsReason(REASON_BATTLE) and reason and reason:IsControler(1-tp)) then
      pending=true
      break
     end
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
