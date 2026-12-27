do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.backrow_bunker then
    __relic_atlas_v1.backrow_bunker=true
local function qualifies(e,c)
    if not c:IsFaceup() or c:IsType(TYPE_TOKEN) then return false end
    local seq=c:GetSequence()
if seq>4 then return false end
local back=Duel.GetFieldCard(0,LOCATION_SZONE,seq)
return back and back:IsFacedown()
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

  apply(EFFECT_UPDATE_DEFENSE,500)
  end
end

do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.hostile_column then
    __relic_atlas_v1.hostile_column=true
local function qualifies(e,c)
    if not c:IsFaceup() or c:IsType(TYPE_TOKEN) then return false end
    local seq=c:GetSequence()
if seq>4 then return false end
local back=Duel.GetFieldCard(1,LOCATION_SZONE,4-seq)
return back and back:IsFaceup()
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

  end
end
