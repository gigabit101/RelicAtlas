do
 __relic_atlas_v7=__relic_atlas_v7 or {}
 if not __relic_atlas_v7.mutual_deterrence then
  __relic_atlas_v7.mutual_deterrence=true
local used=false
local mask=0
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DAMAGE) e:SetOperation(function(e,tp,eg,ep,ev,re,r)
 if used or Duel.GetCurrentChain()==0 or ev<=0 or ep~=0 and ep~=1 or r&REASON_EFFECT==0 then return end
 mask=mask|(1<<ep)
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAIN_END) e:SetOperation(function()
 local m=mask mask=0
 if not used and m==3 then used=true Relic.Flash() Duel.Recover(0,800,REASON_EFFECT) end
end) Duel.RegisterEffect(e,0) end
 end
end
