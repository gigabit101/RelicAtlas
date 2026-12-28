-- Feather Reclamation: after a real Harpie summon, optionally recover one
-- of your own face-up banished Harpie monsters to the GY.
do
 if Duel.GetFlagEffect(0,0x52414F07)==0 then
  Duel.RegisterFlagEffect(0,0x52414F07,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used,pending=-1,false
  local function harpie(c)
   return c:IsFaceup() and c:IsMonster() and c:IsSetCard(0x64)
  end
  local function eligible(c,tp)
   return c:IsLocation(LOCATION_REMOVED) and c:IsOwner(tp) and harpie(c) and c:IsAbleToGrave()
  end
  local function reward(tp)
   if not pending then return end
   pending=false
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(eligible,tp,LOCATION_REMOVED,0,nil,tp)
   if #g==0 then return end
   Relic.Show()
   if not D.SelectYesNo(tp,96) then return end
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and eligible(c,tp) and D.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
    used=D.GetTurnCount()
    Relic.Flash()
   end
  end
  local function summoned(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if harpie(c) and c:IsControler(tp) and c:IsSummonPlayer(tp) then
     pending=true
     break
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_SUMMON_SUCCESS,summoned)
  register(EVENT_SPSUMMON_SUCCESS,summoned)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
