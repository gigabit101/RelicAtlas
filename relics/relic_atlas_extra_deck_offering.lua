do
 __relic_atlas_v4=__relic_atlas_v4 or {}
 if not __relic_atlas_v4.extra_deck_offering then
  __relic_atlas_v4.extra_deck_offering=true
local used=false
local function able(c) return c:IsMonster() and c:IsAbleToGrave() end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_STANDBY) e:SetCountLimit(1) e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=0 or Duel.GetFieldGroupCount(0,LOCATION_DECK,0)<2 or not Duel.IsExistingMatchingCard(able,0,LOCATION_EXTRA,0,1,nil) then return end
 Relic.Show() if not Duel.SelectYesNo(0,94) then return end
 Duel.Hint(HINT_SELECTMSG,0,HINTMSG_TOGRAVE)
 local c=Duel.SelectMatchingCard(0,able,0,LOCATION_EXTRA,0,1,1,nil):GetFirst()
 if not c then return end
 used=true Relic.Flash()
 local send=Duel.SendtoGrave
 if send(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then Duel.Draw(0,1,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end
