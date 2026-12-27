do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.central_anchor then
    __relic_atlas_v1.central_anchor=true
local function qualifies(e,c)
    if not c:IsFaceup() or c:IsType(TYPE_TOKEN) then return false end
    local a,b=Duel.GetFieldCard(0,LOCATION_MZONE,0),Duel.GetFieldCard(0,LOCATION_MZONE,4)
return c:GetSequence()==2 and a and b and a:IsFaceup() and b:IsFaceup() and not a:IsType(TYPE_TOKEN) and not b:IsType(TYPE_TOKEN)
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
  apply(EFFECT_UPDATE_ATTACK,400)
  apply(EFFECT_UPDATE_DEFENSE,400)
  end
end

do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.outer_outposts then
    __relic_atlas_v1.outer_outposts=true
local function qualifies(e,c)
    if not c:IsFaceup() or c:IsType(TYPE_TOKEN) then return false end
    local mid=Duel.GetFieldCard(0,LOCATION_MZONE,2)
return (c:GetSequence()==0 or c:GetSequence()==4) and mid and mid:IsFaceup() and not mid:IsType(TYPE_TOKEN)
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

  end
end
