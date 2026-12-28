do
 __relic_atlas_v7=__relic_atlas_v7 or {}
 if not __relic_atlas_v7.forced_march then
  __relic_atlas_v7.forced_march=true
local paid=-1
local before={}
local link=0
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_SOLVING) e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 before={} link=0
 if paid==Duel.GetTurnCount() or rp~=1 or not re then return end
 link=ev
 for c in Duel.GetFieldGroup(0,LOCATION_MZONE,0):Iter() do
  before[c:GetCardID()]={field=c:GetFieldID(),sequence=c:GetSequence()}
 end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_SOLVED) e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if ev~=link or link==0 then return end
 link=0
 for c in Duel.GetFieldGroup(0,LOCATION_MZONE,0):Iter() do
  local prior=before[c:GetCardID()]
  if prior and prior.field==c:GetFieldID() and prior.sequence~=c:GetSequence() then
   before={} paid=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,500,REASON_EFFECT) return
  end
 end
 before={}
end) Duel.RegisterEffect(e,0) end
 end
end
