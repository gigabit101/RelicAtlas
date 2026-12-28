-- Relic Atlas: Black Metal Cache.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414F03)==0 then
  Duel.RegisterFlagEffect(0,0x52414F03,0,0,1)
  local function red(c) return c:IsSetCard(0x3b) or c:IsCode(74677422,64335804) or c:GetOriginalCode()==74677422 or c:GetOriginalCode()==64335804 end
  local used=-1
  local leaving={}
  local pending={}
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
    return c:IsOwner(p) and c:GetFieldID()==candidates[c:GetCardID()] and c:IsAbleToHand()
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
  register(EVENT_LEAVE_FIELD_P,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    leaving[id]=nil
    if c:IsLocation(LOCATION_SZONE) and c:IsFaceup() and c:IsSpell() and c:IsType(TYPE_EQUIP)
     and c:IsOwner(tp) and c:IsControler(tp) and c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT)
     and c:GetReasonPlayer()==1-tp then
     local target=c:GetEquipTarget()
     if target and target:IsLocation(LOCATION_MZONE) and target:IsFaceup() and target:IsControler(tp)
       and red(target) then
      leaving[id]=true
     end
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local qualified=leaving[id]
    leaving[id]=nil
    if qualified and used~=D.GetTurnCount() and c:IsLocation(LOCATION_GRAVE) and c:IsOwner(tp)
     and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_SZONE)
     and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp then
      pending[id]=c:GetFieldID()
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_LEAVE_GRAVE,function(e,tp,eg)
   for c in eg:Iter() do pending[c:GetCardID()]=nil end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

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

-- Relic Atlas: Meteor Emperor (fusion-exclusive bonus).
-- An additional, native rule Fusion Summon using one printed recipe material.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414F09)==0 then
  Duel.RegisterFlagEffect(0,0x52414F09,0,0,1)
  local given={}
  local used=false
  local function printed(c,code)
   return c:GetOriginalCode()==code or c:IsOriginalCodeRule(code)
  end
  local function recipe(fc,ownProc)
   -- Fusion.AddProcMix publishes its two-card recipe as native card metadata.
   -- Only recognize the known Meteor Black Dragon implementation; fail closed on
   -- extra procedures, custom summon condition, or material-check additions.
   if not printed(fc,90660762) or not fc:IsType(TYPE_FUSION)
      or fc.material_count~=2 or fc.min_material_count~=2 or fc.max_material_count~=2
      or type(fc.material)~="table" or #fc.material~=2
      or not ((fc.material[1]==74677422 and fc.material[2]==64271667)
           or (fc.material[1]==64271667 and fc.material[2]==74677422)) then return false end
   local mats={fc:GetCardEffect(EFFECT_FUSION_MATERIAL)}
   if #mats~=1 or type(mats[1]:GetCondition())~="function" or type(mats[1]:GetOperation())~="function"
      or not fc:GetCardEffect(EFFECT_REVIVE_LIMIT) then return false end
   if fc:GetCardEffect(EFFECT_SPSUMMON_CONDITION) or fc:GetCardEffect(EFFECT_MATERIAL_CHECK) then return false end
   for _,proc in ipairs({fc:GetCardEffect(EFFECT_SPSUMMON_PROC)}) do
    if proc~=ownProc then return false end
   end
   return true
  end
  local function candidate(c,fc,tp,must,only)
   return c:IsFaceup() and c:IsMonster() and c:IsOwner(tp) and c:IsControler(tp)
     and (printed(c,74677422) or printed(c,64271667))
     and c:IsCode(74677422,64271667)
     and c:IsReleasable() and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_FUSION|MATERIAL_FUSION)
     and not c:IsHasEffect(EFFECT_FUSION_MAT_RESTRICTION) and not c:IsHasEffect(EFFECT_RELEASE_REPLACE)
     and (not must or #must==0 or (#must==1 and must:IsContains(c)))
     and (not only or only:IsContains(c))
     and D.GetLocationCountFromEx(tp,tp,c,fc)>0
  end
  local function choices(fc,tp,must,only)
   if type(aux.GetMustBeMaterialGroup)~="function" then return Group.CreateGroup() end
   local g=D.GetMatchingGroup(candidate,tp,LOCATION_MZONE,0,nil,fc,tp,must,only)
   local all=D.GetMatchingGroup(Card.IsMonster,tp,LOCATION_MZONE,0,nil)
   local required=aux.GetMustBeMaterialGroup(tp,all,tp,fc,g,REASON_FUSION)
   if #required>1 then return Group.CreateGroup() end
   if #required==1 then return g:Filter(function(c) return required:IsContains(c) end,nil) end
   return g
  end
  local function grant()
   for fc in Duel.GetMatchingGroup(Card.IsType,0,LOCATION_EXTRA,0,nil,TYPE_FUSION):Iter() do
    if not given[fc] and recipe(fc,nil) then
     local proc=Effect.CreateEffect(fc)
     proc:SetType(EFFECT_TYPE_FIELD)
     proc:SetCode(EFFECT_SPSUMMON_PROC)
     proc:SetProperty(EFFECT_FLAG_UNCOPYABLE)
     proc:SetRange(LOCATION_EXTRA)
     proc:SetValue(SUMMON_TYPE_FUSION)
     proc:SetCondition(function(e,c,must,only,minc,maxc)
      if not c then return true end
      if used or not recipe(c,e) or (minc and minc>1) or (maxc and maxc<1) then return false end
      local tp=c:GetControler()
      if not c:IsOwner(tp) then return false end
      return #choices(c,tp,must,only)>0
     end)
     proc:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c,must,only,minc,maxc)
      if not c or used or not recipe(c,e) or (minc and minc>1) or (maxc and maxc<1) then return false end
      local g=choices(c,tp,must,only)
      if #g==0 then return false end
      Relic.Show()
      D.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
      local selected=g:Select(tp,1,1,D.IsSummonCancelable(),nil)
      if not selected or #selected~=1 then return false end
      selected:KeepAlive()
      e:SetLabelObject(selected)
      return true
     end)
     proc:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
      local materials=e:GetLabelObject()
      if not materials then return end
      c:SetMaterial(materials)
      D.Release(materials,REASON_COST|REASON_MATERIAL|REASON_FUSION)
      materials:DeleteGroup()
      e:SetLabelObject(nil)
      -- Native rule summon sets procedure-complete status only after success.
      -- Never call CompleteProcedure here (a summon may still be negated).
     end)
     fc:RegisterEffect(proc)
     given[fc]=proc
    end
   end
  end
  grant()
  for _,code in ipairs({EVENT_PHASE_START+PHASE_DRAW,EVENT_TO_DECK}) do
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(grant)
   Duel.RegisterEffect(e,0)
  end
  local success=Effect.GlobalEffect()
  success:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  success:SetCode(EVENT_SPSUMMON_SUCCESS)
  success:SetOperation(function(e,tp,eg,ep,ev,re)
   if used then return end
   for c in eg:Iter() do
    local proc=given[c]
    if proc and c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_FUSION)
       and c:GetReasonEffect()==proc then
     used=true
     Relic.Flash()
     return
    end
   end
  end)
  Duel.RegisterEffect(success,0)
 end
end
