-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415406
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function possessed(c,p)
 if not c:IsFaceup() or not c:IsControler(p) or c:IsOwner(p) then return false end
 local g=c:GetEquipGroup()
 return g:IsExists(function(m) return m:GetOriginalCodeRule()==31829185 and m:IsFaceup() and m:IsOwner(p) and m:IsControler(p) end,1,nil)
end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetTargetRange(LOCATION_MZONE,0)
e:SetTarget(function(e,c) return possessed(c,e:GetHandlerPlayer()) end) e:SetValue(800) Duel.RegisterEffect(e,0)
 end
end
