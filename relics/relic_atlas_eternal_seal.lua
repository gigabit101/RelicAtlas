do
 __relic_atlas_v5=__relic_atlas_v5 or {}
 if not __relic_atlas_v5.graveyard_locksmith then
  __relic_atlas_v5.graveyard_locksmith=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_SOLVING)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or rp~=1 or not re then return end
 local ok,g=Duel.GetOperationInfo(ev,CATEGORY_REMOVE)
 if not ok or not g then return end
 local c=g:Filter(function(c) return c:IsControler(0) and c:IsLocation(LOCATION_GRAVE) end,nil):GetFirst()
 if not c then return end
 used=true Relic.Flash()
 local q=Effect.GlobalEffect() q:SetType(EFFECT_TYPE_FIELD) q:SetCode(EFFECT_CANNOT_REMOVE)
 q:SetProperty(EFFECT_FLAG_PLAYER_TARGET) q:SetTargetRange(0,1)
 q:SetTarget(function(_,tc) return tc==c and tc:IsLocation(LOCATION_GRAVE) end)
 q:SetReset(RESET_CHAIN) Duel.RegisterEffect(q,0)
 local cleanup=Effect.GlobalEffect() cleanup:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) cleanup:SetCode(EVENT_CHAIN_SOLVED)
 cleanup:SetOperation(function(z,_,_,_,link) if link==ev then q:Reset() z:Reset() end end) cleanup:SetReset(RESET_CHAIN) Duel.RegisterEffect(cleanup,0)
end) Duel.RegisterEffect(e,0) end
 end
end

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
