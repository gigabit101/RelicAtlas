do
 local guard=0x52414A05
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=false
  local function eligible(c)
   return c:IsSpell() and c:IsCode(23008320,15576074,8559524) and c:IsAbleToHand()
  end
  local function resonator(c)
   return c:IsMonster() and c:IsSetCard(0x57)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used then return end
   local qualifying=false
   for c in eg:Iter() do
    if c:IsControler(0) and c:IsSummonPlayer(0) and c:IsSummonType(SUMMON_TYPE_SYNCHRO)
     and c:IsType(TYPE_SYNCHRO) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_DRAGON) then
     local materials=c:GetMaterial()
     if materials and materials:IsExists(resonator,1,nil) then qualifying=true break end
    end
   end
   if not qualifying then return end
   local g=Duel.GetMatchingGroup(eligible,0,LOCATION_DECK,0,nil)
   if #g==0 then return end
   Relic.Show()
   Duel.Hint(HINT_SELECTMSG,0,HINTMSG_ATOHAND)
   local c=g:Select(0,0,1,nil):GetFirst()
   if not c or not eligible(c) or not c:IsLocation(LOCATION_DECK) then return end
   local send=Duel.SendtoHand
   if send(c,nil,REASON_EFFECT)>0 then
    used=true
    Relic.Flash()
    Duel.ConfirmCards(1,c)
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
