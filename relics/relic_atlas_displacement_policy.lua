do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.recall_insurance then
    __relic_atlas_v1.recall_insurance=true
local used,pending=false,false
local function reward()
 if used or not pending then return end
 pending=false
 if Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>1 then used=true Relic.Flash() Duel.Draw(0,1,REASON_EFFECT) end
end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_TO_HAND)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or pending or rp~=1 then return end
 local n=0
 for c in eg:Iter() do if c:IsPreviousControler(0) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsControler(0) and c:IsReason(REASON_EFFECT) then n=n+1 end end
 if n>=2 then pending=true end
end) Duel.RegisterEffect(e,0)
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END)  e:SetOperation(reward) Duel.RegisterEffect(e,0)
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1) e:SetOperation(reward) Duel.RegisterEffect(e,0)
  end
end

do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.exile_insurance then
    __relic_atlas_v1.exile_insurance=true
local last=-1
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_REMOVE)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if rp~=1 or last==Duel.GetTurnCount() then return end
 local n=0
 for c in eg:Iter() do if c:IsPreviousControler(0) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_EFFECT) then n=n+1 end end
 if n>=2 then last=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,800,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0)
  end
end
