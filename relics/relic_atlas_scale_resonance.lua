-- Scale Resonance: current live Pendulum Scale difference, 100 ATK per point (max 800).
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52415005)==0 then
  Duel.RegisterFlagEffect(0,0x52415005,0,0,1)
  local function odd(c,tp)
   return c:IsFaceup() and c:IsMonster() and c:IsOwner(tp) and c:IsControler(tp)
     and (c:GetOriginalType()&TYPE_MONSTER)~=0 and c:IsOriginalSetCard(0x99)
  end
  local function scale(c,tp)
   return c and c:IsFaceup() and c:IsControler(tp) and c:IsType(TYPE_PENDULUM)
     and c:IsLocation(LOCATION_PZONE)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c) return odd(c,e:GetHandlerPlayer()) end)
  e:SetValue(function(e,c)
   local tp=e:GetHandlerPlayer()
   local left=D.GetFieldCard(tp,LOCATION_PZONE,0)
   local right=D.GetFieldCard(tp,LOCATION_PZONE,1)
   if not scale(left,tp) or not scale(right,tp) then return 0 end
   return math.min(800,math.abs(left:GetLeftScale()-right:GetRightScale())*100)
  end)
  Duel.RegisterEffect(e,0)
 end
end
