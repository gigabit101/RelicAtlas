-- Relic Atlas: Meteor Rebirth.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414F04)==0 then
  Duel.RegisterFlagEffect(0,0x52414F04,0,0,1)
  local function red(c) return c:IsSetCard(0x3b) or c:IsCode(74677422,64335804) or c:GetOriginalCode()==74677422 or c:GetOriginalCode()==64335804 end
  local used=-1
  local records={}
  local leaving={}
  local pending={}
  -- These original Fusion Monsters explicitly use Red-Eyes materials but lack the Red-Eyes setcode.
  local related={[11901678]=true,[90660762]=true,[45349196]=true,[30086349]=true}
  local function main(c)
   return c:IsMonster() and red(c)
    and (c:GetOriginalType()&(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK))==0
  end
  local function eligible(c,p)
   return c:IsLocation(LOCATION_GRAVE) and c:IsOwner(p) and main(c) and c:IsAbleToHand()
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  local function reward(p)
   local candidates=pending
   pending={}
   if used==D.GetTurnCount() or not next(candidates) then return end
   local g=D.GetMatchingGroup(function(c)
    return eligible(c,p) and candidates[c:GetCardID()]==c:GetFieldID()
   end,p,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
   local c=g:Select(p,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,p,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) and c:IsOwner(p) then
    used=D.GetTurnCount()
    Relic.Flash()
    D.ConfirmCards(1-p,c)
   end
  end
  register(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    records[id]=nil
    if c:IsOwner(tp) and c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_FUSION)
      and c:IsType(TYPE_FUSION) and (red(c) or related[c:GetOriginalCode()]) then
     local materials={}
     for m in c:GetMaterial():Iter() do
      if m:IsLocation(LOCATION_GRAVE) and m:IsOwner(tp) and main(m)
       and m:IsReason(REASON_FUSION) and m:IsReason(REASON_MATERIAL) then
        materials[m:GetCardID()]=m:GetFieldID()
      end
     end
     if next(materials) then records[id]={field=c:GetFieldID(),materials=materials} end
    end
   end
  end)
  register(EVENT_LEAVE_FIELD_P,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local record=records[id]
    records[id]=nil
    leaving[id]=nil
    if record and record.field==c:GetFieldID() and c:IsOwner(tp) and c:IsControler(tp)
      and c:IsLocation(LOCATION_MZONE) and c:IsReason(REASON_DESTROY)
      and c:IsReason(REASON_EFFECT|REASON_BATTLE) then
     leaving[id]=record.materials
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local materials=leaving[id]
    leaving[id]=nil
    local reason=c:GetReasonCard()
    if materials and used~=D.GetTurnCount() and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
      and ((c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
       or (c:IsReason(REASON_BATTLE) and reason and reason:IsControler(1-tp))) then
     for mid,fid in pairs(materials) do pending[mid]=fid end
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_LEAVE_GRAVE,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    pending[id]=nil
    for _,record in pairs(records) do record.materials[id]=nil end
    for _,materials in pairs(leaving) do materials[id]=nil end
   end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end
