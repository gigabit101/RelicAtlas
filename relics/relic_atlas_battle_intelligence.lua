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

do
 __relic_atlas_v2=__relic_atlas_v2 or {}
 if not __relic_atlas_v2.second_opinion then
  __relic_atlas_v2.second_opinion=true
local used,a,b,battled=false,nil,nil,false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_ATTACK_ANNOUNCE)  e:SetOperation(function()
 a,b,battled=nil,nil,false
 if used then return end
 local x,y=Duel.GetAttacker(),Duel.GetAttackTarget()
 if x and y and x:IsControler(0) and y:IsControler(1) and y:IsFacedown() then a,b=x,y end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_ATTACK_DISABLED)  e:SetOperation(function() a,b,battled=nil,nil,false end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_BATTLED)  e:SetOperation(function()
 if a and b and Duel.GetAttacker()==a and Duel.GetAttackTarget()==b then battled=true end
end) Duel.RegisterEffect(e,0) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_DAMAGE_STEP_END)  e:SetOperation(function()
 if not used and battled and a and b and a:IsLocation(LOCATION_MZONE) and b:IsLocation(LOCATION_MZONE) and a:IsControler(0) and b:IsControler(1) then if Duel.GetFieldGroupCount(0,LOCATION_DECK,0)>1 then used=true Relic.Flash() Duel.Draw(0,1,REASON_EFFECT) end end
 a,b,battled=nil,nil,false
end) Duel.RegisterEffect(e,0) end
 end
end
