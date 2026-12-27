do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.repeat_offender then
  __relic_atlas_v2.repeat_offender=true
local turn,seen,used,pending=-1,{},false,false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAINING)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if rp~=1 or not re then return end
 if turn~=Duel.GetTurnCount() then turn,seen,used,pending=Duel.GetTurnCount(),{},false,false end
 if used then return end
 local c=re:GetHandler()
 if not c then return end
 local code=c:GetOriginalCode()
 if code==0 then return end
 if seen[code] then pending=true else seen[code]=true end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END)  e:SetOperation(function()
 if pending and not used then pending=false used=true Relic.Flash() Duel.Damage(1,400,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.stolen_property then
  __relic_atlas_v2.stolen_property=true
local turn=-1
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CONTROL_CHANGED)  e:SetOperation(function(e,tp,eg)
 if turn==Duel.GetTurnCount() then return end
 for c in eg:Iter() do
  if c:IsMonster() and c:IsOwner(0) and c:IsPreviousControler(0) and c:IsControler(1) then
   turn=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,600,REASON_EFFECT) return
  end
 end
end) Duel.RegisterEffect(e,0) end
 end
end
