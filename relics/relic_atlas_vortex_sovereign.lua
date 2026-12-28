-- Spiral Reversal: trigger only on real Odd-Eyes Pendulum Dragon doubled battle damage.
do
 if Duel.GetFlagEffect(0,0x52415007)==0 then
  Duel.RegisterFlagEffect(0,0x52415007,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local pending=nil
  local function eligible(c,tp)
   return c:IsFaceup() and c:IsLocation(LOCATION_EXTRA) and c:IsOwner(tp)
    and c:IsMonster() and c:IsType(TYPE_PENDULUM)
    and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN) and c:IsAbleToHand()
  end
  local function nativeDouble(c,opponent)
   if (c:GetOriginalCode()~=16178681 and c:GetOriginalCodeRule()~=16178681) or c:IsDisabled() then return false end
   for _,e in ipairs({c:IsHasEffect(EFFECT_CHANGE_BATTLE_DAMAGE)}) do
    if e:GetOwner()==c and e:GetHandler()==c and e:IsHasType(EFFECT_TYPE_SINGLE) then
     local condition,value=e:GetCondition(),e:GetValue()
     if type(condition)=="function" and type(value)=="function" then
      local ok,active=pcall(condition,e)
      local vok,multiplier=pcall(value,e,opponent)
      if ok and active and vok and multiplier==DOUBLE_DAMAGE then return true end
     end
    end
   end
   return false
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_PRE_BATTLE_DAMAGE,function(e,tp,eg,ep,ev)
   pending=nil
   local opponent=1-tp
   if used==D.GetTurnCount() or ep~=opponent or ev<=0 then return end
   local a,b=D.GetAttacker(),D.GetAttackTarget()
   if not a or not b or not a:IsFaceup() or not b:IsFaceup() then return end
   local c,other=a,b
   if not a:IsControler(tp) then c,other=b,a end
   if not c:IsControler(tp) or not other:IsControler(1-tp) or not nativeDouble(c,ep) then return end
   local base=math.abs(a:GetAttack()-(b:IsDefensePos() and b:GetDefense() or b:GetAttack()))
   if base>0 and ev==2*base then pending={card=c,damage=ev,opponent=ep} end
  end)
  register(EVENT_BATTLE_DAMAGE,function(e,tp,eg,ep,ev)
   local p=pending
   pending=nil
   if not p or not eg:IsContains(p.card) or ep~=p.opponent or ev~=p.damage or used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(eligible,tp,LOCATION_EXTRA,0,nil,tp)
   if #g==0 then return end
   Relic.Show()
   if not D.SelectYesNo(tp,96) then return end
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and eligible(c,tp) and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    used=D.GetTurnCount()
    D.ConfirmCards(1-tp,c)
    Relic.Flash()
   end
  end)
  register(EVENT_DAMAGE_STEP_END,function() pending=nil end)
 end
end

-- Shattered Pendulum: recover the exact destroyed Odd-Eyes from the Extra Deck.
do
 if Duel.GetFlagEffect(0,0x52415008)==0 then
  Duel.RegisterFlagEffect(0,0x52415008,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local leaving,pending={},{}
  local function odd(c,tp)
   return c:IsOwner(tp) and c:IsSetCard(0x99) and c:IsOriginalType(TYPE_MONSTER)
    and c:IsOriginalType(TYPE_PENDULUM)
    and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)
  end
  local function reward(tp)
   local claims=pending
   pending={}
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(function(c)
    return c:IsFaceup() and odd(c,tp) and c:IsAbleToHand()
     and claims[c:GetCardID()]==c:GetFieldID()
   end,tp,LOCATION_EXTRA,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    used=D.GetTurnCount()
    D.ConfirmCards(1-tp,c)
    Relic.Flash()
   end
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_LEAVE_FIELD_P,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    leaving[id]=nil
    if c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_PZONE) and odd(c,tp)
      and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp then
     leaving[id]=c:GetReasonEffect()
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local source=leaving[id]
    leaving[id]=nil
    if used~=D.GetTurnCount() and source and c:GetReasonEffect()==source
      and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp
      and c:IsPreviousControler(tp) and c:IsPreviousPosition(POS_FACEUP)
      and c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() and odd(c,tp) then
     pending[id]=c:GetFieldID()
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) leaving={} end)
 end
end

-- Vortex Sovereign exclusive alternative native Fusion procedure.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241500A
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local given={}
  local used=false
  local target,dragon=53262004,16178681
  local sumtype=SUMMON_TYPE_FUSION|MATERIAL_FUSION
  local function printed(c,code)
   return c:GetOriginalCode()==code or c:IsOriginalCodeRule(code)
  end
  -- Function-material recipes do not publish a numeric material table.
  -- Pin the installed native Vortex initial_effect and native Fusion helpers
  -- (stripped bytecode fingerprints from 0.2.69) rather than guessing at an
  -- unknown function recipe. If dumping/metadata is unavailable, fail closed.
  local function fingerprint(f)
   if type(f)~="function" or type(string.dump)~="function" then return nil end
   local ok,s=pcall(string.dump,f,true)
   if not ok or type(s)~="string" then return nil end
   local h=2166136261
   for i=1,#s do h=((h~s:byte(i))*16777619)&0xffffffff end
   return string.format("%08x:%d",h,#s)
  end
  local function recipe(fc,ownProc)
   if not printed(fc,target) or not fc:IsType(TYPE_FUSION) or fc.material_count~=nil
    or fc.material~=nil or fc.min_material_count~=2 or fc.max_material_count~=2 then return false end
   if not Fusion or not aux or fingerprint(fc:GetMetatable().initial_effect)~="9386e34a:1052"
    or fingerprint(Fusion.AddProcMix)~="4f1d2bfc:1364"
    or fingerprint(aux.FilterBoolFunctionEx)~="043d98fd:166" then return false end
   local mats={fc:GetCardEffect(EFFECT_FUSION_MATERIAL)}
   if #mats~=1 or fingerprint(mats[1]:GetCondition())~="7a621dd0:1275"
    or fingerprint(mats[1]:GetOperation())~="9f336418:1799"
    or mats[1]:GetValue()~=0 or not fc:GetCardEffect(EFFECT_REVIVE_LIMIT) then return false end
   if fc:GetCardEffect(EFFECT_SPSUMMON_CONDITION) or fc:GetCardEffect(EFFECT_MATERIAL_CHECK) then return false end
   for _,proc in ipairs({fc:GetCardEffect(EFFECT_SPSUMMON_PROC)}) do
    if proc~=ownProc then return false end
   end
   return true
  end
  local function candidate(c,fc,tp,must,only)
   return c:IsFaceup() and c:IsMonster() and c:IsLocation(LOCATION_MZONE)
    and c:IsOwner(tp) and c:IsControler(tp) and printed(c,dragon)
    and c:IsSetCard(0x99,fc,sumtype,tp) and c:IsType(TYPE_PENDULUM,fc,sumtype,tp)
    and c:IsReleasable() and c:IsCanBeFusionMaterial(fc,sumtype)
    and not c:IsHasEffect(6205579)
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
      return c:IsOwner(tp) and #choices(c,tp,must,only)>0
     end)
     proc:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c,must,only,minc,maxc)
      if not c or used or not c:IsOwner(tp) or not recipe(c,e)
       or (minc and minc>1) or (maxc and maxc<1) then return false end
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
      -- Do not call CompleteProcedure: the actual native rule summon marks
      -- proper status only on success, including a genuine negation window.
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
  success:SetOperation(function(e,tp,eg)
   if used then return end
   for c in eg:Iter() do
    local proc=given[c]
    if proc and c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_FUSION)
     and c:GetReasonEffect()==proc and c:GetMaterialCount()==1 and c:IsStatus(STATUS_PROC_COMPLETE) then
     used=true
     Relic.Flash()
     return
    end
   end
  end)
  Duel.RegisterEffect(success,0)
 end
end
