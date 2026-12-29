-- Relic Atlas: Mako Tsunami.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415606
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function fisherman(c,p) return c and c:GetOriginalCodeRule()==3643300 and c:IsFaceup() and c:IsOwner(p) and c:IsControler(p) and c:IsLocation(LOCATION_MZONE) end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
e:SetCondition(function() return D.IsEnvironment(22702055) end)
e:SetTarget(function(e,c) return fisherman(c,e:GetHandlerPlayer()) end) e:SetValue(700) Duel.RegisterEffect(e,0)
 end
end
