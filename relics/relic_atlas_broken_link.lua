do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.broken_link then
    __relic_atlas_v1.broken_link=true
local owners,negated={},false
local last=-1
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAINING)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp) owners[ev]=rp end) Duel.RegisterEffect(e,0)
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_NEGATED)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp) if owners[ev]==0 then negated=true end end) Duel.RegisterEffect(e,0)
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END)  e:SetOperation(function()
 local eligible=negated
 owners={} negated=false
 if eligible and last~=Duel.GetTurnCount() then last=Duel.GetTurnCount() Relic.Flash() Duel.Recover(0,500,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0)
  end
end
