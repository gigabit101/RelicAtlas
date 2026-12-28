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

-- Relic Atlas: Miracle Vanguard (fusion-exclusive bonus).
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414B0C)==0 then
  Duel.RegisterFlagEffect(0,0x52414B0C,0,0,1)
  local used=false
  local pending=nil
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg,ep,ev,re)
   if used or pending or not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
   local spell=re:GetHandler()
   if not spell or spell:GetOriginalCode()~=45906428 or not spell:IsSpell() or not spell:IsOwner(tp) then return end
   if not spell:IsLocation(LOCATION_SZONE|LOCATION_GRAVE) then return end
   for c in eg:Iter() do
    if c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsType(TYPE_FUSION)
       and c:IsSetCard(0x3008) and c:GetReasonEffect()==re then
     -- CardID follows one physical copy. FieldID changes when it moves zones.
     pending={card=spell,id=spell:GetCardID(),field=spell:GetFieldID(),grave=spell:IsLocation(LOCATION_GRAVE)}
     return
    end
   end
  end)
  register(EVENT_MOVE,function(e,tp,eg)
   if not pending or not eg then return end
   for c in eg:Iter() do
    if c==pending.card and c:GetCardID()==pending.id then
     if not pending.grave and c:IsLocation(LOCATION_GRAVE) and c:IsPreviousLocation(LOCATION_SZONE)
        and c:IsPreviousControler(tp) and c:IsOwner(tp) and c:IsReason(REASON_RULE) then
      -- Normal spell cleanup after this activation; remember the exact grave instance.
      pending.grave=true
      pending.field=c:GetFieldID()
     elseif not pending.grave or not c:IsLocation(LOCATION_GRAVE) or c:GetFieldID()~=pending.field then
      pending=nil
     end
     return
    end
   end
  end)
  register(EVENT_CHAIN_END,function(e,tp)
   local claim=pending
   pending=nil
   if used or not claim or not claim.grave then return end
   local c=claim.card
   if c:GetCardID()~=claim.id or c:GetFieldID()~=claim.field or not c:IsOwner(tp)
      or not c:IsLocation(LOCATION_GRAVE) or not c:IsAbleToHand() then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local chosen=Group.FromCards(c):Select(tp,0,1,nil):GetFirst()
   if not chosen then return end
   if D.SendtoHand(chosen,tp,REASON_EFFECT)>0 and chosen:IsLocation(LOCATION_HAND) and chosen:IsOwner(tp) then
    used=true
    Relic.Flash()
    D.ConfirmCards(1-tp,chosen)
   end
  end)
 end
end
