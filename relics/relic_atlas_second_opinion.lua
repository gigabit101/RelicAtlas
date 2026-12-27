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
