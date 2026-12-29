-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415306
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function normal(c) return c:IsMonster() and c:IsType(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN) and c:IsLevelBelow(4) and not piece(c) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
reg(EVENT_SUMMON_SUCCESS,function(e,tp,eg)
 local flashed=false
 for c in eg:Iter() do
  if c:IsFaceup() and c:IsControler(tp) and c:IsSummonPlayer(tp) and c:IsOwner(tp) and normal(c)
   and D.IsExistingMatchingCard(function(m)
    return m:IsFaceup() and m:IsOwner(tp) and m:IsMonster() and m:IsType(TYPE_NORMAL) and not m:IsType(TYPE_TOKEN)
     and not piece(m) and m:GetOriginalCodeRule()~=c:GetOriginalCodeRule()
   end,tp,LOCATION_MZONE,0,1,c) then
   local q=Effect.CreateEffect(c) q:SetType(EFFECT_TYPE_SINGLE) q:SetCode(EFFECT_UPDATE_ATTACK) q:SetValue(500)
   q:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(q) flashed=true
  end
 end
 if flashed then Relic.Flash() end
end)
 end
end
