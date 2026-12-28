do
 __relic_atlas_v7=__relic_atlas_v7 or {}
 if not __relic_atlas_v7.reinforced_scales then
  __relic_atlas_v7.reinforced_scales=true
local function qualifies(_,c)
 if not c:IsFaceup() or not c:IsType(TYPE_PENDULUM) then return false end
 local a,b=Duel.GetFieldCard(0,LOCATION_PZONE,0),Duel.GetFieldCard(0,LOCATION_PZONE,1)
 return a and b and a:IsFaceup() and b:IsFaceup() and a:GetLeftScale()==b:GetRightScale()
end
for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do
 local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(code) e:SetTargetRange(LOCATION_MZONE,0)
 e:SetTarget(qualifies) e:SetValue(300) Duel.RegisterEffect(e,0)
end
 end
end
