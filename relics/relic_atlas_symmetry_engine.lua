do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.equilibrium_stone then
    __relic_atlas_v1.equilibrium_stone=true
local function qualifies(e,c)
    if not c:IsFaceup() or c:IsType(TYPE_TOKEN) then return false end
    return not c:IsType(TYPE_LINK) and c:GetBaseAttack()>0 and c:GetBaseAttack()==c:GetBaseDefense()
  end
  local function apply(code,value)
    local e=Effect.GlobalEffect()
    e:SetType(EFFECT_TYPE_FIELD)
    e:SetCode(code)
    e:SetTargetRange(LOCATION_MZONE,0)
    e:SetTarget(qualifies)
    e:SetValue(value)
    Duel.RegisterEffect(e,0)
  end
  apply(EFFECT_UPDATE_ATTACK,350)
  apply(EFFECT_UPDATE_DEFENSE,350)
  end
end

do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.reverse_armor then
    __relic_atlas_v1.reverse_armor=true
local function apply(code,pos,compare)
 local e=Effect.GlobalEffect()
 e:SetType(EFFECT_TYPE_FIELD) e:SetCode(code) e:SetTargetRange(LOCATION_MZONE,0)
 e:SetTarget(function(e,c)
  return c:IsFaceup() and c:IsPosition(pos) and not c:IsType(TYPE_LINK|TYPE_TOKEN) and compare(c:GetBaseAttack(),c:GetBaseDefense())
 end)
 e:SetValue(500) Duel.RegisterEffect(e,0)
end
apply(EFFECT_UPDATE_ATTACK,POS_FACEUP_ATTACK,function(a,d) return d>a end)
apply(EFFECT_UPDATE_DEFENSE,POS_FACEUP_DEFENSE,function(a,d) return a>d end)
  end
end
