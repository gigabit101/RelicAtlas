do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.dimensional_salvager then
  __relic_atlas_v2.dimensional_salvager=true
local used=false
local function able(c) return c:IsFaceup() and c:IsSpellTrap() and c:IsOwner(0) and c:IsAbleToDeck() end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_STANDBY) e:SetCountLimit(1) e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=0 or Duel.GetFieldGroupCount(0,LOCATION_DECK,0)<1 then return end
 if not Duel.IsExistingMatchingCard(able,0,LOCATION_REMOVED,0,1,nil) then return end
 Relic.Show() Duel.Hint(HINT_SELECTMSG,0,HINTMSG_TODECK)
 local c=Duel.SelectMatchingCard(0,able,0,LOCATION_REMOVED,0,0,1,nil):GetFirst()
 if not c then return end
 used=true Relic.Flash()
 local send=Duel.SendtoDeck
 if send(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 and c:IsLocation(LOCATION_DECK) and Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>1 then Duel.Draw(0,1,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.rebound_notice then
  __relic_atlas_v2.rebound_notice=true
local used,pending=false,false
local function able(c) return c:IsMonster() and not c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN) and c:GetLevel()>0 and c:GetLevel()<=4 and c:IsAbleToHand() end
local function finish()
 if used or not pending then return end
 pending=false
 if not Duel.IsExistingMatchingCard(able,0,LOCATION_GRAVE,0,1,nil) then return end
 Relic.Show() Duel.Hint(HINT_SELECTMSG,0,HINTMSG_ATOHAND)
 local c=Duel.SelectMatchingCard(0,able,0,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if c then used=true Relic.Flash() Duel.SendtoHand(c,nil,REASON_EFFECT) Duel.ConfirmCards(1,c) end
end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_TO_DECK)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or rp~=1 then return end
 for c in eg:Iter() do
  if c:IsOwner(0) and c:IsPreviousControler(0) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsLocation(LOCATION_EXTRA) and c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK) and c:IsReason(REASON_EFFECT) then pending=true return end
 end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END)  e:SetOperation(finish) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1) e:SetOperation(finish) Duel.RegisterEffect(e,0) end
 end
end
