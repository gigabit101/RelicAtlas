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
