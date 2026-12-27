do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.level_ladder then
    __relic_atlas_v1.level_ladder=true
local function qualifies(e,c)
    if not c:IsFaceup() or c:IsType(TYPE_TOKEN) then return false end
    local seq=c:GetSequence()
if seq>4 or c:IsType(TYPE_XYZ|TYPE_LINK) or c:GetLevel()<1 then return false end
for _,n in ipairs({seq-1,seq+1}) do
 if n>=0 and n<=4 then local a=Duel.GetFieldCard(0,LOCATION_MZONE,n)
  if a and a:IsFaceup() and not a:IsType(TYPE_TOKEN|TYPE_XYZ|TYPE_LINK) and a:GetLevel()>0 and math.abs(a:GetLevel()-c:GetLevel())==1 then return true end
 end
end
return false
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
  apply(EFFECT_UPDATE_ATTACK,300)
  apply(EFFECT_UPDATE_DEFENSE,300)
  end
end

do
  __relic_atlas_v1=__relic_atlas_v1 or {}
  if not __relic_atlas_v1.rank_bridge then
    __relic_atlas_v1.rank_bridge=true
local function qualifies(e,c)
    if not c:IsFaceup() or c:IsType(TYPE_TOKEN) then return false end
    return c:IsType(TYPE_XYZ) and c:GetRank()>0 and Duel.IsExistingMatchingCard(function(a,r) return a:IsFaceup() and not a:IsType(TYPE_XYZ|TYPE_LINK|TYPE_TOKEN) and a:GetLevel()==r end,0,LOCATION_MZONE,0,1,c,c:GetRank())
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
  apply(EFFECT_UPDATE_ATTACK,500)

  end
end
