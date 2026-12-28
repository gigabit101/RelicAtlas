-- Relic Atlas: Elemental Convergence.
do
 if Duel.GetFlagEffect(0,0x52414801)==0 then
  Duel.RegisterFlagEffect(0,0x52414801,0,0,1)
  local function hero(c)
   return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x3008) and c:GetOwner()==0
  end
  local function bonus()
   local attrs=0
   for c in Duel.GetMatchingGroup(hero,0,LOCATION_GRAVE,0,nil):Iter() do
    attrs=attrs|c:GetOriginalAttribute()
   end
   local n=0
   for _,attr in ipairs({ATTRIBUTE_EARTH,ATTRIBUTE_WATER,ATTRIBUTE_FIRE,ATTRIBUTE_WIND,ATTRIBUTE_LIGHT,ATTRIBUTE_DARK,ATTRIBUTE_DIVINE}) do
    if (attrs&attr)~=0 then n=n+1 end
   end
   return math.min(n*200,1200)
  end
  local function target(e,c)
   return c:IsFaceup() and c:IsType(TYPE_FUSION) and c:IsSetCard(0x3008)
  end
  for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD)
   e:SetCode(code)
   e:SetTargetRange(LOCATION_MZONE,0)
   e:SetTarget(target)
   e:SetValue(bonus)
   Duel.RegisterEffect(e,0)
  end
 end
end
