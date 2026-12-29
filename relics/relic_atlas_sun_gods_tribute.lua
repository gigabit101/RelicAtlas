-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415501
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function ra(c) return c and c:GetOriginalCodeRule()==10000010 end
local function own(c,p) return ra(c) and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_SUMMON_SUCCESS,function(e,tp,eg)
 if used==D.GetTurnCount() then return end
 local reason=REASON_RELEASE|REASON_MATERIAL|REASON_SUMMON
 for c in eg:Iter() do
  if own(c,tp) and c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_TRIBUTE) then
   local n=0
   for m in c:GetMaterial():Iter() do if m:IsMonster() and (m:GetReason()&reason)==reason and m:GetReasonPlayer()==tp and m:GetReasonCard()==c then n=n+1 end end
   if n>0 then used=D.GetTurnCount() Relic.Flash() D.Recover(tp,math.min(1200,400*n),REASON_EFFECT) return end
  end
 end
end)
 end
end
