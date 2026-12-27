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
