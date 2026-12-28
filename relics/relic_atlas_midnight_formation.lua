-- Relic Atlas: Midnight Formation.
do
 if Duel.GetFlagEffect(0,0x52414901)==0 then
  Duel.RegisterFlagEffect(0,0x52414901,0,0,1)
  local function blackwing(c)
   return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x33) and c:GetOwner()==0
  end
  local function bonus()
   local names,n={},0
   for c in Duel.GetMatchingGroup(blackwing,0,LOCATION_GRAVE,0,nil):Iter() do
    local code=c:GetOriginalCode()
    if code~=0 and not names[code] then names[code]=true n=n+1 end
    if n>=6 then return 1200 end
   end
   return n*200
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c)
   return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and c:IsSetCard(0x33)
  end)
  e:SetValue(bonus)
  Duel.RegisterEffect(e,0)
 end
end
