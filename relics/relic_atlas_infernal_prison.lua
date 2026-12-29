-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415508
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function lava(c,p) return c and c:GetOriginalCodeRule()==102380 and c:IsOwner(p) and c:IsControler(1-p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1)
e:SetOperation(function(e,tp)
 if D.GetTurnPlayer()~=(1-tp) or not D.IsExistingMatchingCard(function(c) return lava(c,tp) end,tp,0,LOCATION_MZONE,1,nil) then return end
 Relic.Flash() D.Recover(tp,500,REASON_EFFECT)
end)
Duel.RegisterEffect(e,0)
 end
end
