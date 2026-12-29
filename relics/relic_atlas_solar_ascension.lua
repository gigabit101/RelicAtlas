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

-- Relic Atlas: Marik Ishtar.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415502
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function ra(c) return c and c:GetOriginalCodeRule()==10000010 end
local function own(c,p) return ra(c) and c:IsOwner(p) and c:IsControler(p) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=false
local revived,field=nil,nil
-- Native Ra condition recognizes the Millennium Revelation player effect.
-- Grant that permission only until one actual Monster Reborn revival succeeds.
local permission=Effect.GlobalEffect() permission:SetType(EFFECT_TYPE_FIELD) permission:SetProperty(EFFECT_FLAG_PLAYER_TARGET) permission:SetCode(41044418) permission:SetTargetRange(1,0) Duel.RegisterEffect(permission,0)
local function boost(c,n)
 for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do local f=Effect.CreateEffect(c) f:SetType(EFFECT_TYPE_SINGLE) f:SetCode(code) f:SetValue(n) f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(f) end
end
reg(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
 if used then return end
 for c in eg:Iter() do
  local re=c:GetReasonEffect() local h=re and re:GetHandler()
  if own(c,tp) and c:IsSummonPlayer(tp) and c:IsSummonLocation(LOCATION_GRAVE) and c:IsSummonType(SUMMON_TYPE_SPECIAL+SUMMON_WITH_MONSTER_REBORN) and h and h:GetOriginalCodeRule()==83764718 then
   used=true permission:Reset() revived,field=c,c:GetFieldID() Relic.Flash() boost(c,1500)
   if D.GetFlagEffect(tp,0x52415509)>0 and D.GetFlagEffect(tp,0x52415519)==0 then D.RegisterFlagEffect(tp,0x52415519,0,0,1) boost(c,2000) end
   return
  end
 end
end)
local expiry=Effect.GlobalEffect() expiry:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) expiry:SetCode(EVENT_PHASE+PHASE_END) expiry:SetCountLimit(1)
expiry:SetOperation(function(e,tp)
 local c=revived revived=nil
 if c and c:GetFieldID()==field and c:IsLocation(LOCATION_MZONE) then D.SendtoGrave(c,REASON_RULE,PLAYER_NONE,tp) end
end)
Duel.RegisterEffect(expiry,0)
 end
end

Duel.RegisterFlagEffect(0,0x52415509,0,0,1)
