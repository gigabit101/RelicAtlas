do
 __relic_atlas_v4=__relic_atlas_v4 or {}
 if not __relic_atlas_v4.retreat_order then
  __relic_atlas_v4.retreat_order=true
local turn=-1
local fought=nil
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_BATTLED)  e:SetOperation(function()
 local c=Duel.GetAttacker()
 if c and c:IsControler(0) and Duel.GetTurnPlayer()==0 then fought=c else fought=nil end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DAMAGE_STEP_END)  e:SetOperation(function()
 local c=fought fought=nil
 if turn==Duel.GetTurnCount() or not c or not c:IsControler(0) or not c:IsLocation(LOCATION_MZONE) or not c:IsPosition(POS_FACEUP_ATTACK) or c:IsType(TYPE_LINK) then return end
 if not c:IsCanChangePosition() then return end
 Relic.Show()
 if not Duel.SelectYesNo(0,94) then return end
 turn=Duel.GetTurnCount() Relic.Flash() Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v4=__relic_atlas_v4 or {}
 if not __relic_atlas_v4.tiebreaker then
  __relic_atlas_v4.tiebreaker=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PRE_DAMAGE_CALCULATE)  e:SetOperation(function()
 if used then return end
 local a,b=Duel.GetAttacker(),Duel.GetAttackTarget()
 if not a or not b or not a:IsPosition(POS_FACEUP_ATTACK) or not b:IsPosition(POS_FACEUP_ATTACK) or a:GetAttack()<=0 or a:GetAttack()~=b:GetAttack() then return end
 local own=a:IsControler(0) and a or (b:IsControler(0) and b or nil)
 if not own or a:IsControler(0)==b:IsControler(0) then return end
 used=true Relic.Flash()
 local e=Effect.CreateEffect(own)
 e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e:SetValue(1) e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
 own:RegisterEffect(e)
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v4=__relic_atlas_v4 or {}
 if not __relic_atlas_v4.position_exchange then
  __relic_atlas_v4.position_exchange=true
local used=false
local function able(c,p) return c:IsPosition(p) and not c:IsType(TYPE_LINK) and c:IsCanChangePosition() end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_STANDBY) e:SetCountLimit(1) e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=0 then return end
 if not Duel.IsExistingMatchingCard(able,0,LOCATION_MZONE,0,1,nil,POS_FACEUP_ATTACK) or not Duel.IsExistingMatchingCard(able,0,LOCATION_MZONE,0,1,nil,POS_FACEUP_DEFENSE) then return end
 Relic.Show() if not Duel.SelectYesNo(0,94) then return end
 Duel.Hint(HINT_SELECTMSG,0,HINTMSG_POSCHANGE)
 local a=Duel.SelectMatchingCard(0,able,0,LOCATION_MZONE,0,1,1,nil,POS_FACEUP_ATTACK):GetFirst()
 Duel.Hint(HINT_SELECTMSG,0,HINTMSG_POSCHANGE)
 local b=Duel.SelectMatchingCard(0,able,0,LOCATION_MZONE,0,1,1,nil,POS_FACEUP_DEFENSE):GetFirst()
 if a and b then used=true Relic.Flash() Duel.ChangePosition(Group.FromCards(a,b),POS_FACEUP_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK) end
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v4=__relic_atlas_v4 or {}
 if not __relic_atlas_v4.material_exchange then
  __relic_atlas_v4.material_exchange=true
local used=false
local function able(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:GetOverlayCount()>0 and c:CheckRemoveOverlayCard(0,1,REASON_EFFECT) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_STANDBY) e:SetCountLimit(1) e:SetOperation(function()
 if used or Duel.GetTurnPlayer()~=0 or Duel.GetFieldGroupCount(0,LOCATION_HAND,0)==0 or not Duel.IsExistingMatchingCard(able,0,LOCATION_MZONE,0,1,nil) then return end
 Relic.Show() if not Duel.SelectYesNo(0,94) then return end
 Duel.Hint(HINT_SELECTMSG,0,HINTMSG_FACEUP)
 local c=Duel.SelectMatchingCard(0,able,0,LOCATION_MZONE,0,1,1,nil):GetFirst()
 if not c then return end
 Duel.Hint(HINT_SELECTMSG,0,HINTMSG_XMATERIAL)
 local pick=Duel.SelectMatchingCard(0,aux.TRUE,0,LOCATION_HAND,0,1,1,nil):GetFirst()
 if not pick then return end
 used=true Relic.Flash()
 local before=c:GetOverlayCount()
 c:RemoveOverlayCard(0,1,1,REASON_EFFECT)
 if c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:GetOverlayCount()<before and pick:IsLocation(LOCATION_HAND) and pick:IsControler(0) then Duel.Overlay(c,pick) end
end) Duel.RegisterEffect(e,0) end
 end
end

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
