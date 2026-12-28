do
 local guard=0x52414805
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local function eligible(c)
   return c:IsCode(63035430,47596607) and c:IsAbleToHand()
  end
  local function add()
   local g=Duel.GetMatchingGroup(eligible,0,LOCATION_DECK,0,nil)
   if #g==0 then return end
   local chosen=g:GetFirst()
   if #g>1 and g:IsExists(function(c) return not c:IsCode(chosen:GetCode()) end,1,nil) then
    Relic.Show()
    Duel.Hint(HINT_SELECTMSG,0,HINTMSG_ATOHAND)
    chosen=g:Select(0,1,1,nil):GetFirst()
   end
   local send=Duel.SendtoHand
   if chosen and send(chosen,nil,REASON_EFFECT)>0 then
    Relic.Flash()
    Duel.ConfirmCards(1,chosen)
   end
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_STARTUP)
  e:SetOperation(function(e)
   e:Reset()
   -- Match native starting-hand relics: expose each Tag seat's deck, then
   -- restore the initial active seat before the duel proceeds.
   local n=Duel.GetPlayersCount and Duel.GetPlayersCount(0) or 1
   if n>1 and not Duel.TagSwap then return end
   for i=1,n do
    add()
    if n>1 then Duel.TagSwap(0) end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
