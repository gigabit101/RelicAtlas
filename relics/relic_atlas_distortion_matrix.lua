do
 __relic_atlas_v6=__relic_atlas_v6 or {}
 if not __relic_atlas_v6.link_defiance then
  __relic_atlas_v6.link_defiance=true
local function points(c,target)
 return c:IsFaceup() and c:IsType(TYPE_LINK) and c:GetLinkedGroup():IsContains(target)
end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK)
e:SetTargetRange(LOCATION_MZONE,0)
e:SetTarget(function(_,c) return c:IsFaceup() and Duel.IsExistingMatchingCard(points,0,0,LOCATION_MZONE,1,nil,c) end)
e:SetValue(500) Duel.RegisterEffect(e,0)
 end
end

do
 __relic_atlas_v6=__relic_atlas_v6 or {}
 if not __relic_atlas_v6.level_distortion then
  __relic_atlas_v6.level_distortion=true
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_DEFENSE)
e:SetTargetRange(LOCATION_MZONE,0)
e:SetTarget(function(_,c)
 if not c:IsFaceup() or c:IsType(TYPE_LINK|TYPE_XYZ) then return false end
 local a,b=c:GetLevel(),c:GetOriginalLevel()
 return a>0 and b>0 and math.abs(a-b)>=2
end)
e:SetValue(400) Duel.RegisterEffect(e,0)
 end
end
