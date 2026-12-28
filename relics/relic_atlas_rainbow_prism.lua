do
 local guard=0x52414B08
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local function stored(c)
   return c:IsFaceup() and c:IsLocation(LOCATION_SZONE) and c:GetSequence()<5
    and not c:IsLocation(LOCATION_PZONE)
    and c:IsType(TYPE_SPELL) and c:IsType(TYPE_CONTINUOUS)
    and not c:IsType(TYPE_EQUIP|TYPE_PENDULUM)
    and c:IsOriginalType(TYPE_MONSTER) and c:IsOriginalSetCard(0x1034)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c)
   return c:IsFaceup() and c:IsMonster() and c:IsSetCard(0x2034)
  end)
  e:SetValue(function()
   local names={}
   local n=0
   for c in Duel.GetMatchingGroup(stored,0,LOCATION_SZONE,0,nil):Iter() do
    local code=c:GetOriginalCodeRule()
    if code and code>0 and not names[code] then
     names[code]=true
     n=n+1
    end
   end
   return n*300
  end)
  Duel.RegisterEffect(e,0)
 end
end
