do
 local guard=0x52414E07
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c)
   return c:IsFaceup() and c:IsType(TYPE_XYZ) and (c:IsSetCard(0x55) or c:IsSetCard(0x7B))
  end)
  e:SetValue(function(e,c) return math.min(5,c:GetOverlayCount())*200 end)
  Duel.RegisterEffect(e,0)
 end
end
