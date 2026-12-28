-- Neighborhood Recycling: return one exact Ojama Fusion material.
do
 if Duel.GetFlagEffect(0,0x52414D04)==0 then
  Duel.RegisterFlagEffect(0,0x52414D04,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local pending={}
  local function eligible(c,tp)
   return c:IsLocation(LOCATION_GRAVE) and c:IsOwner(tp)
    and c:IsOriginalType(TYPE_MONSTER) and c:IsOriginalType(TYPE_NORMAL)
    and not c:IsOriginalType(TYPE_TOKEN) and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)
    and c:IsSetCard(0xf) and c:IsAbleToHand()
  end
  local function reward(tp)
   if not next(pending) then return end
   local claims=pending
   pending={}
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(function(c)
    return eligible(c,tp) and claims[c:GetCardID()]==c:GetFieldID()
   end,tp,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    D.ConfirmCards(1-tp,c)
    used=D.GetTurnCount()
    Relic.Flash()
   end
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if c:IsFaceup() and c:IsControler(tp) and c:IsSummonPlayer(tp)
      and c:IsType(TYPE_FUSION) and c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsSetCard(0xf) then
     for m in c:GetMaterial():Iter() do
      if eligible(m,tp) and m:IsReason(REASON_MATERIAL) and m:IsReason(REASON_FUSION)
        and m:GetReasonCard()==c and m:GetReasonPlayer()==tp then
       pending[m:GetCardID()]=m:GetFieldID()
      end
     end
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
