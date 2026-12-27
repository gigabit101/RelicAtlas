do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.deck_safeguard then
  __relic_atlas_v2.deck_safeguard=true
local used,pending=false,{}
local function finish()
 if used or #pending==0 then return end
 local group=Group.CreateGroup()
 for _,c in ipairs(pending) do if c:IsLocation(LOCATION_GRAVE) and c:IsControler(0) and c:IsAbleToDeck() then group:AddCard(c) end end
 pending={}
 if #group==0 then return end
 Relic.Show() Duel.Hint(HINT_SELECTMSG,0,HINTMSG_TODECK)
 local pick=group:Select(0,1,1,nil):GetFirst()
 if pick then used=true Relic.Flash() Duel.SendtoDeck(pick,nil,SEQ_DECKBOTTOM,REASON_EFFECT) end
end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_TO_GRAVE)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or rp~=1 then return end
 for c in eg:Iter() do
  if c:IsPreviousControler(0) and c:IsPreviousLocation(LOCATION_DECK) and c:IsReason(REASON_EFFECT) and c:IsControler(0) then pending[#pending+1]=c end
 end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END)  e:SetOperation(finish) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1) e:SetOperation(finish) Duel.RegisterEffect(e,0) end
 end
end
