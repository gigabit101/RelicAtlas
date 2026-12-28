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
