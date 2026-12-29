-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415308
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function normal(c) return c:IsMonster() and c:IsType(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN) and c:IsLevelBelow(4) and not piece(c) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_DRAW,function(e,tp,eg,ep,ev,re,r,rp)
 if used==D.GetTurnCount() or ep~=tp or rp~=tp or D.GetTurnPlayer()~=tp or not re or #eg==0 then return end
 local h=re:GetHandler()
 if not h or h:GetOriginalCodeRule()~=35762283 or not h:IsOwner(tp) or re:GetCode()~=EVENT_DRAW then return end
 local extra=Effect.GlobalEffect() extra:SetDescription(91) extra:SetType(EFFECT_TYPE_FIELD)
 extra:SetCode(EFFECT_EXTRA_SUMMON_COUNT) extra:SetTargetRange(LOCATION_HAND|LOCATION_MZONE,0)
 extra:SetTarget(function(_,c) return normal(c) end)
 extra:SetReset(RESET_PHASE|PHASE_END) D.RegisterEffect(extra,tp)
 used=D.GetTurnCount() Relic.Flash()
end)
 end
end
