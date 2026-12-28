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

do
 __relic_atlas_v4=__relic_atlas_v4 or {}
 if not __relic_atlas_v4.cross_type_exchange then
  __relic_atlas_v4.cross_type_exchange=true
local used=false
local function cat(c) local t=c:GetOriginalType() if t&TYPE_MONSTER~=0 then return TYPE_MONSTER elseif t&TYPE_SPELL~=0 then return TYPE_SPELL elseif t&TYPE_TRAP~=0 then return TYPE_TRAP end return 0 end
local function grave(c,k) return cat(c)~=0 and cat(c)~=k and c:IsAbleToHand() and not c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN) end
local function hand(c) return cat(c)~=0 and c:IsAbleToDeck() and Duel.IsExistingMatchingCard(grave,0,LOCATION_GRAVE,0,1,nil,cat(c)) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_STANDBY) e:SetCountLimit(1) e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=0 or not Duel.IsExistingMatchingCard(hand,0,LOCATION_HAND,0,1,nil) then return end
 Relic.Show() if not Duel.SelectYesNo(0,94) then return end
 Duel.Hint(HINT_SELECTMSG,0,HINTMSG_TODECK)
 local c=Duel.SelectMatchingCard(0,hand,0,LOCATION_HAND,0,1,1,nil):GetFirst()
 if not c then return end
 local k=cat(c)
 used=true Relic.Flash()
 local send=Duel.SendtoDeck
 if send(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)<=0 or not c:IsLocation(LOCATION_DECK) then return end
 if not Duel.IsExistingMatchingCard(grave,0,LOCATION_GRAVE,0,1,nil,k) then return end
 Duel.Hint(HINT_SELECTMSG,0,HINTMSG_ATOHAND)
 local pick=Duel.SelectMatchingCard(0,grave,0,LOCATION_GRAVE,0,1,1,nil,k):GetFirst()
 if pick then Duel.SendtoHand(pick,nil,REASON_EFFECT) Duel.ConfirmCards(1,pick) end
end) Duel.RegisterEffect(e,0) end
 end
end
