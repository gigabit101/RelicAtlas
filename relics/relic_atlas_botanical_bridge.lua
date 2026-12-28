do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414A03
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local records={}
  local leaving={}
  local pending={}
  local function eligible(c,p)
   return c:IsLocation(LOCATION_GRAVE) and c:IsOwner(p) and c:IsMonster()
     and (c:GetOriginalType()&(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK))==0 and c:IsAbleToHand()
  end
  local function plant(c)
   if c:IsPreviousLocation(LOCATION_MZONE) then
    return (c:GetPreviousRaceOnField()&RACE_PLANT)~=0
   end
   return c:IsRace(RACE_PLANT)
  end
  local function reward(p)
   if used==D.GetTurnCount() or not next(pending) then return end
   local candidates=pending
   pending={}
   local g=D.GetMatchingGroup(function(c)
    return eligible(c,p) and candidates[c:GetCardID()]==c:GetFieldID()
   end,p,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
   local c=g:Select(p,1,1,nil):GetFirst()
   if not c then return end
   used=D.GetTurnCount()
   Relic.Flash()
   if D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then D.ConfirmCards(1-p,c) end
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    records[id]=nil
    if c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_SYNCHRO) and c:IsSetCard(0x1123) then
     local materials={}
     for m in c:GetMaterial():Iter() do
      if m:IsLocation(LOCATION_GRAVE) and m:IsOwner(tp) and m:IsMonster() and plant(m)
       and m:IsReason(REASON_SYNCHRO) and m:IsReason(REASON_MATERIAL) then
       materials[m:GetCardID()]=m:GetFieldID()
      end
     end
     if next(materials) then records[id]={field=c:GetFieldID(),materials=materials} end
    end
   end
  end)
  Duel.RegisterEffect(e,0)
  local pre=Effect.GlobalEffect()
  pre:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  pre:SetCode(EVENT_LEAVE_FIELD_P)
  pre:SetOperation(function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local record=records[id]
    records[id]=nil
    leaving[id]=nil
    -- Capture only this incarnation as it actually leaves the field.
    if record and record.field==c:GetFieldID() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
      and c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT|REASON_BATTLE) then
     leaving[id]=record.materials
    end
   end
  end)
  Duel.RegisterEffect(pre,0)
  local x=Effect.GlobalEffect()
  x:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  x:SetCode(EVENT_DESTROYED)
  x:SetOperation(function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local materials=leaving[id]
    leaving[id]=nil
    local reason=c:GetReasonCard()
    if materials and used~=D.GetTurnCount() and c:IsPreviousControler(tp)
      and c:IsPreviousLocation(LOCATION_MZONE) and
      ((c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
       or (c:IsReason(REASON_BATTLE) and reason and reason:IsControler(1-tp))) then
     for mid,fid in pairs(materials) do pending[mid]=fid end
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  Duel.RegisterEffect(x,0)
  local g=Effect.GlobalEffect()
  g:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  g:SetCode(EVENT_LEAVE_GRAVE)
  g:SetOperation(function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    pending[id]=nil
    for _,record in pairs(records) do record.materials[id]=nil end
    for _,materials in pairs(leaving) do materials[id]=nil end
   end
  end)
  Duel.RegisterEffect(g,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_CHAIN_END)
  f:SetOperation(function(e,tp) reward(tp) end)
  Duel.RegisterEffect(f,0)
 end
end
