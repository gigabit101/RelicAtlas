do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414802
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local used=-1
 local pending={}
 local function miracle(re)
  local h=re and re:GetHandler()
  return h and h:IsCode(45906428) and h:IsSpell()
 end
 local function eligible(c,p)
  return c:IsLocation(LOCATION_REMOVED) and c:IsFaceup() and c:IsOwner(p)
    and c:IsMonster() and c:IsSetCard(SET_ELEMENTAL_HERO) and c:IsAbleToGrave()
 end
 local function reward(p)
  if used==D.GetTurnCount() or not next(pending) then return end
  local candidates=pending
  pending={}
  local g=D.GetMatchingGroup(function(c)
   return eligible(c,p) and candidates[c:GetCardID()]==c:GetFieldID()
  end,p,LOCATION_REMOVED,0,nil)
  if #g==0 then return end
  Relic.Show()
  D.Hint(HINT_SELECTMSG,p,HINTMSG_TOGRAVE)
  local c=g:Select(p,1,1,nil):GetFirst()
  if not c then return end
  used=D.GetTurnCount()
  Relic.Flash()
  D.SendtoGrave(c,REASON_EFFECT)
 end
 local e=Effect.GlobalEffect()
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
  if used==D.GetTurnCount() then return end
  for c in eg:Iter() do
   if c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_FUSION) then
    -- Only materials actually banished by Miracle Fusion for this successful summon.
    for m in c:GetMaterial():Iter() do
     if eligible(m,tp) and m:IsReason(REASON_FUSION) and m:IsReason(REASON_MATERIAL)
       and miracle(m:GetReasonEffect()) then
      pending[m:GetCardID()]=m:GetFieldID()
     end
    end
   end
  end
  if D.GetCurrentChain()==0 then reward(tp) end
 end)
 Duel.RegisterEffect(e,0)
 local f=Effect.GlobalEffect()
 f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 f:SetCode(EVENT_CHAIN_END)
 f:SetOperation(function(e,tp) reward(tp) end)
 Duel.RegisterEffect(f,0)
 end
end

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414803
 if Duel.GetFlagEffect(0,guard)==0 then
 Duel.RegisterFlagEffect(0,guard,0,0,1)
 local used,pending=false,false
 local function eligible(c,e,p)
  return c:IsFaceup() and c:IsOwner(p) and c:IsMonster() and c:IsSetCard(SET_ELEMENTAL_HERO)
    and c:GetLevel()>0 and c:GetLevel()<=4
    and c:IsCanBeSpecialSummoned(e,0,p,false,false)
 end
 local function reward(e,p)
  if used or not pending then return end
  pending=false
  if D.GetLocationCount(p,LOCATION_MZONE)<=0 then return end
  if not D.IsExistingMatchingCard(eligible,p,LOCATION_REMOVED,0,1,nil,e,p) then return end
  Relic.Show()
  D.Hint(HINT_SELECTMSG,p,HINTMSG_SPSUMMON)
  local c=D.SelectMatchingCard(p,eligible,p,LOCATION_REMOVED,0,0,1,nil,e,p):GetFirst()
  if not c then return end
  used=true
  Relic.Flash()
  D.SpecialSummon(c,0,p,p,false,false,POS_FACEUP)
 end
 local e=Effect.GlobalEffect()
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_DESTROYED)
 e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
  if used then return end
  for c in eg:Iter() do
   if c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
     and c:IsType(TYPE_FUSION) and c:IsSetCard(SET_ELEMENTAL_HERO) then
    local reason=c:GetReasonCard()
    if (c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
      or (c:IsReason(REASON_BATTLE) and reason and reason:IsControler(1-tp)) then
     pending=true
     break
    end
   end
  end
  if D.GetCurrentChain()==0 then reward(e,tp) end
 end)
 Duel.RegisterEffect(e,0)
 local f=Effect.GlobalEffect()
 f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 f:SetCode(EVENT_CHAIN_END)
 f:SetOperation(function(e,tp) reward(e,tp) end)
 Duel.RegisterEffect(f,0)
 end
end
