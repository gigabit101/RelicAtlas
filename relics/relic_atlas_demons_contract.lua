-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415407
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_DESTROYED,function(e,tp,eg)
 if used==D.GetTurnCount() then return end
 for c in eg:Iter() do
  local re=c:GetReasonEffect() local h=re and re:GetHandler()
  if h and h:GetOriginalCodeRule()==4335645 and h:IsOwner(tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(1-tp) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp then used=D.GetTurnCount() Relic.Flash() D.Recover(tp,500,REASON_EFFECT) break end
 end
end)
 end
end

-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415408
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function small(c,p) return c:IsOwner(p) and c:IsRace(RACE_FIEND) and c:IsMonster() and c:GetLevel()>0 and c:GetLevel()<=4 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
reg(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
 if used==D.GetTurnCount() then return end
 local revived,source={},nil
 for c in eg:Iter() do
  local re=c:GetReasonEffect() local h=re and re:GetHandler()
  if h and h:GetOriginalCodeRule()==41442341 and h:IsOwner(tp) and c:IsOwner(tp) and c:IsControler(tp) and c:IsSummonPlayer(tp) and c:IsSummonLocation(LOCATION_GRAVE) and c:IsRace(RACE_FIEND) and c:GetReasonPlayer()==tp and (not source or source==re) then source=re revived[#revived+1]=c end
 end
 if #revived~=2 then return end
 used=D.GetTurnCount() Relic.Flash()
 for _,c in ipairs(revived) do
  for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do
   local f=Effect.GlobalEffect() f:SetType(EFFECT_TYPE_SINGLE) f:SetCode(code) f:SetValue(500)
   f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_SELF_TURN,D.GetTurnPlayer()==tp and 2 or 1) c:RegisterEffect(f)
  end
 end
 if D.GetFlagEffect(tp,0x5241540c)>0 and D.GetFlagEffect(tp,0x5241541c)==0 then
  local g=D.GetMatchingGroup(function(c) return small(c,tp) and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) end,tp,LOCATION_GRAVE,0,nil)
  if #g>0 then
   Relic.Show()
   if D.SelectYesNo(tp,94) then
    D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND) local c=g:Select(tp,1,1,nil):GetFirst()
    if c and D.SendtoHand(c,tp,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then D.RegisterFlagEffect(tp,0x5241541c,0,0,1) Relic.Flash() D.ConfirmCards(1-tp,c) end
   end
  end
 end
end)
 end
end

Duel.RegisterFlagEffect(0,0x5241540c,0,0,1)
