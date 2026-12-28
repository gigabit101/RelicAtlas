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
