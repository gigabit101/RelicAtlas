do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.scouts_lantern then
  __relic_atlas_v2.scouts_lantern=true
local turn=-1
local function scout(e,tp,eg)
 if turn==Duel.GetTurnCount() then return end
 local best=nil
 for c in eg:Iter() do
  if c:IsControler(0) and c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5 then
   local other=Duel.GetFieldCard(1,LOCATION_MZONE,4-c:GetSequence())
   if other and other:IsFacedown() and (not best or other:GetSequence()<best:GetSequence()) then best=other end
  end
 end
 if best then turn=Duel.GetTurnCount() Relic.Flash() Duel.ConfirmCards(0,best) end
end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SUMMON_SUCCESS)  e:SetOperation(scout) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SPSUMMON_SUCCESS)  e:SetOperation(scout) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_FLIP_SUMMON_SUCCESS)  e:SetOperation(scout) Duel.RegisterEffect(e,0) end
 end
end
