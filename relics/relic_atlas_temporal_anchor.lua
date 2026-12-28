do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.temporal_anchor then
  __relic_atlas_v5.temporal_anchor=true
local used=false
local pending=nil
local banishedTurn=-1
local banishedPhase=0
local flag=0x72614211
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_REMOVE)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or pending or rp~=1 or not eg then return end
 for c in eg:Iter() do
  if c:IsReason(REASON_TEMPORARY) and c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(0) and c:IsPreviousPosition(POS_FACEUP) and not c:IsType(TYPE_TOKEN) and c:IsLocation(LOCATION_REMOVED) then
   pending=c
   banishedTurn=Duel.GetTurnCount() banishedPhase=Duel.GetCurrentPhase()
   c:RegisterFlagEffect(flag,RESET_EVENT|RESETS_STANDARD,0,1)
   return
  end
 end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_STANDBY) e:SetCountLimit(1) e:SetOperation(function()
 if used or not pending or (banishedTurn==Duel.GetTurnCount() and banishedPhase==PHASE_STANDBY) then return end
 local c=pending pending=nil
 if not c:IsLocation(LOCATION_REMOVED) or not c:IsReason(REASON_TEMPORARY) or c:GetFlagEffect(flag)==0 or Duel.GetLocationCount(0,LOCATION_MZONE)<=0 then return end
 c:ResetFlagEffect(flag)
 local ret=Duel.ReturnToField
 if ret(c) then used=true Relic.Flash() end
end) Duel.RegisterEffect(e,0) end
 end
end
