-- Relic Atlas: Animated Arsenal.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52415004)==0 then
  Duel.RegisterFlagEffect(0,0x52415004,0,0,1)
  local function toon(c,p)
   return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsMonster()
    and c:IsOwner(p) and c:IsControler(p) and (c:GetOriginalType()&TYPE_TOON)~=0
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c)
   return toon(c,c:GetControler())
  end)
  e:SetValue(function(e,c)
   local p=c:GetControler()
   local own=c:GetOriginalCodeRule()
   local names={}
   local count=0
   for other in D.GetFieldGroup(p,LOCATION_MZONE,0):Iter() do
    if other~=c and toon(other,p) then
     local name=other:GetOriginalCodeRule()
     if name and name>0 and name~=own and not names[name] then
      names[name]=true
      count=count+1
     end
    end
   end
   return math.min(count,4)*200
  end)
  Duel.RegisterEffect(e,0)
 end
end
