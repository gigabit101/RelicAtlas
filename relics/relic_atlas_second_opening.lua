do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.second_opening then
  __relic_atlas_v3.second_opening=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_STANDBY) e:SetCountLimit(1) e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=0 or Duel.GetTurnCount(0)~=1 then return end
 used=true
 local n=math.min(2,Duel.GetMatchingGroupCount(Card.IsAbleToDeck,0,LOCATION_HAND,0,nil),Duel.GetFieldGroupCount(0,LOCATION_DECK,0))
 if n<1 then return end
 Relic.Show() Duel.Hint(HINT_SELECTMSG,0,HINTMSG_TODECK)
 local pick=Duel.SelectMatchingCard(0,Card.IsAbleToDeck,0,LOCATION_HAND,0,0,n,nil)
 if #pick==0 then return end
 local send=Duel.SendtoDeck
 send(pick,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
 local moved=Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_DECK)
 if moved>0 then Relic.Flash() Duel.Draw(0,moved,REASON_EFFECT) Duel.ShuffleDeck(0) end
end) Duel.RegisterEffect(e,0) end
 end
end
