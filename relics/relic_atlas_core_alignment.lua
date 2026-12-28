do
 local guard=0x52414B04
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local function family(c)
   -- Classic Cyber End/Twin only carry the generic Cyber set; their printed
   -- materials, as well as the Chimeratech recipes, identify the real family.
   local code=c:GetOriginalCodeRule()
   return c:IsOriginalSetCard(0x1093) or code==1546123 or code==74157028
    or code==82315403 or code==64599569 or code==79229522
    or code==84058253 or code==87116928 or code==30275298 or code==30275299
    or c:ListsCodeAsMaterial(70095154) or c:ListsArchetypeAsMaterial(0x1093)
  end
  local function target(e,c)
   return c:IsFaceup() and c:IsType(TYPE_FUSION) and c:GetSequence()<5 and family(c)
  end
  local function value(e,c)
   local seq=c:GetSequence()
   local n=0
   for i=seq-1,seq+1,2 do
    if i>=0 and i<5 then
     local a=Duel.GetFieldCard(0,LOCATION_MZONE,i)
     if a and a:IsFaceup() and a:IsMonster() and a:IsRace(RACE_MACHINE) then n=n+1 end
    end
   end
   return 300*n
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(target)
  e:SetValue(value)
  Duel.RegisterEffect(e,0)
 end
end
