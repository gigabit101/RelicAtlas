do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.last_page then
  __relic_atlas_v3.last_page=true
local used=false
local function able(c) return not c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN) and c:IsAbleToDeck() end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PREDRAW)  e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=0 or Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>1 then return end
 local n=math.min(5,Duel.GetMatchingGroupCount(able,0,LOCATION_GRAVE,0,nil))
 if n<1 then return end
 Relic.Show() Duel.Hint(HINT_SELECTMSG,0,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(0,able,0,LOCATION_GRAVE,0,0,n,nil)
 if #g>0 then used=true Relic.Flash() Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) Duel.ShuffleDeck(0) end
end) Duel.RegisterEffect(e,0) end
 end
end
