-- Relic Atlas: Hope's Last Stand.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414E03)==0 then
  Duel.RegisterFlagEffect(0,0x52414E03,0,0,1)
  local used=false
  local pending=nil
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  local function genuine(re)
   if not re or re:GetCode()~=EVENT_BE_BATTLE_TARGET or re:GetDescription()~=aux.Stringid(84013237,1)
       or not re:IsHasCategory(CATEGORY_DESTROY) then return false end
   local script=_G["c84013237"]
   if not script or not script.desop or re:GetOperation()~=script.desop then return false end
   local c=re:GetHandler()
   return c and (c:GetOriginalCode()==84013237 or c:IsOriginalCodeRule(84013237))
  end
  register(EVENT_CHAINING,function(e,tp,eg,ep,ev,re,r,rp)
   if used or pending or rp~=tp or not genuine(re) then return end
   local c=re:GetHandler()
   local attacker=D.GetAttacker()
   if c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
      and c:GetOverlayCount()==0 and D.GetAttackTarget()==c and attacker and attacker:IsControler(1-tp) then
    pending={card=c,field=c:GetFieldID(),effect=re,link=ev,prevented=false}
   end
  end)
  local function matches(re,ev)
   return pending and pending.effect==re and pending.link==ev
  end
  register(EVENT_CHAIN_SOLVING,function(e,tp,eg,ep,ev,re)
   if used or not matches(re,ev) or not genuine(re) then return end
   local claim=pending
   local c=claim.card
   if not c:IsFaceup() or not c:IsControler(tp) or not c:IsLocation(LOCATION_MZONE)
      or c:GetFieldID()~=claim.field or not c:IsRelateToEffect(re) then pending=nil return end
   local protect=Effect.CreateEffect(c)
   protect:SetType(EFFECT_TYPE_SINGLE)
   protect:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
   protect:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
   protect:SetValue(function(e,te)
    if te~=claim.effect then return false end
    claim.prevented=true
    return true
   end)
   protect:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_CONTROL|RESET_CHAIN)
   c:RegisterEffect(protect)
  end)
  register(EVENT_CHAIN_DISABLED,function(e,tp,eg,ep,ev,re) if matches(re,ev) then pending=nil end end)
  register(EVENT_CHAIN_NEGATED,function(e,tp,eg,ep,ev,re) if matches(re,ev) then pending=nil end end)
  register(EVENT_CHAIN_SOLVED,function(e,tp,eg,ep,ev,re)
   if not matches(re,ev) then return end
   local claim=pending
   pending=nil
   if used or not claim.prevented then return end
   used=true
   Relic.Flash()
   local c=claim.card
   if not c:IsFaceup() or not c:IsControler(tp) or not c:IsLocation(LOCATION_MZONE)
      or c:GetFieldID()~=claim.field then return end
   local candidates=D.GetMatchingGroup(function(m)
    return m:IsFaceup() and m:IsOwner(tp) and m:IsType(TYPE_MONSTER)
      and (m:IsSetCard(0x54) or m:IsSetCard(0x59) or m:IsSetCard(0x82) or m:IsSetCard(0x8f) or m:IsSetCard(0x139))
      and not m:IsType(TYPE_TOKEN) and not m:IsHasEffect(EFFECT_NECRO_VALLEY)
      and m:IsCanBeXyzMaterial(c,tp,REASON_EFFECT)
   end,tp,LOCATION_GRAVE,0,nil)
   if #candidates==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
   local material=candidates:Select(tp,1,1,nil):GetFirst()
   if material and material:IsLocation(LOCATION_GRAVE) and material:IsOwner(tp) and not material:IsHasEffect(EFFECT_NECRO_VALLEY) then
    D.Overlay(c,material)
   end
  end)
  register(EVENT_CHAIN_END,function() pending=nil end)
 end
end

-- ZW Repair Kit: recover the precise ZW destroyed from a surviving Utopia.
do
 if Duel.GetFlagEffect(0,0x52414E04)==0 then
  Duel.RegisterFlagEffect(0,0x52414E04,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local leaving,pending={},{}
  local function utopia(c,tp)
   return c and c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and (c:IsSetCard(0x107f) or c:GetOriginalCode()==21521304)
  end
  local function zw(c,tp)
   return c:IsOwner(tp) and c:IsOriginalType(TYPE_MONSTER)
    and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN)
    and c:IsSetCard(0x107e)
  end
  local function reward(tp)
   local claims=pending
   pending={}
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(function(c)
    local p=claims[c:GetCardID()]
    return p and zw(c,tp) and c:IsAbleToHand() and c:GetFieldID()==p.field
      and utopia(p.host,tp) and p.host:GetFieldID()==p.hostfield
   end,tp,LOCATION_GRAVE,0,nil)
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
    local h=c:GetEquipTarget()
    if c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_SZONE)
      and zw(c,tp) and utopia(h,tp) then
     leaving[id]={host=h,hostfield=h:GetFieldID()}
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local p=leaving[id]
    leaving[id]=nil
    if used~=D.GetTurnCount() and p and c:IsLocation(LOCATION_GRAVE) and zw(c,tp)
      and c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousControler(tp)
      and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp
      and c:IsPreviousPosition(POS_FACEUP) and utopia(p.host,tp) and p.host:GetFieldID()==p.hostfield then
     pending[id]={host=p.host,hostfield=p.hostfield,field=c:GetFieldID()}
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_MOVE,function(e,tp,eg)
   for id,p in pairs(pending) do
    if not utopia(p.host,tp) or p.host:GetFieldID()~=p.hostfield then pending[id]=nil end
   end
  end)
  register(EVENT_CHANGE_POS,function(e,tp,eg)
   for id,p in pairs(pending) do
    if not utopia(p.host,tp) then pending[id]=nil end
   end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) leaving={} end)
 end
end

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414E09
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local recipes={[84013237]=2}
  local level=4
  local given={}
  local used=false
  local function known(fc,ourproc)
   local count=recipes[fc:GetOriginalCode()]
   local params=fc.xyz_parameters
   if not count or fc:GetRank()~=level or type(params)~="table" or fc:GetCardEffect(EFFECT_SPSUMMON_CONDITION)
     or type(params[1])~="function" or params[2]~=level or params[3]~=count or params[6]~=count
     or params[7] or params[8] or params[9] then return false end
   local alternate=fc:GetOriginalCode()==39030163
   if alternate then
    if type(params[4])~="function" or params[5]~=aux.Stringid(39030163,0) then return false end
   elseif params[4] then return false end
   local normal,rankup=0,0
   for _,proc in ipairs({fc:GetCardEffect(EFFECT_SPSUMMON_PROC)}) do
    if proc~=ourproc then
     local label=proc:GetLabelObject()
     local ok,code=pcall(function() return label and label:GetCode() end)
     if proc:GetValue()~=SUMMON_TYPE_XYZ or not ok or code~=946 then return false end
     if proc:GetDescription()==1173 then normal=normal+1
     elseif alternate and proc:GetDescription()==aux.Stringid(39030163,0) then rankup=rankup+1
     else return false end
    end
   end
   return normal==1 and rankup==(alternate and 1 or 0)
  end
  local function native(c,fc,tp)
   return c:IsCanBeXyzMaterial(fc,tp) and fc.xyz_parameters[1](c,false,fc,tp)
  end
  local function candidate(c,fc,tp)
   return c:IsFaceup() and c:IsMonster() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
     and c:GetLevel()==level and not c:IsType(TYPE_TOKEN|TYPE_XYZ|TYPE_LINK)
     and c:GetOverlayCount()==0 and not c:IsHasEffect(EFFECT_ORICHALCUM_CHAIN)
     and (c:IsSetCard(0x54) or c:IsSetCard(0x59) or c:IsSetCard(0x82) or c:IsSetCard(0x8F) or c:IsSetCard(0x139)) and native(c,fc,tp)
  end
  local function materials(fc,tp)
   local all=Xyz.GetMaterials(tp,fc)
   local nativeg=all:Filter(native,nil,fc,tp)
   local must=aux.GetMustBeMaterialGroup(tp,all,tp,fc,nativeg,REASON_XYZ)
   return D.GetMatchingGroup(function(c)
    if not candidate(c,fc,tp) then return false end
    local g=Group.FromCards(c)
    return Xyz.CheckMaterialSet(g,fc,tp,nil,must,level)
      and D.GetLocationCountFromEx(tp,tp,g,fc)>0
   end,tp,LOCATION_MZONE,0,nil)
  end
  local function grant()
   if not Xyz or not Xyz.GetMaterials or not Xyz.CheckMaterialSet or not aux.GetMustBeMaterialGroup then return end
   for fc in Duel.GetMatchingGroup(Card.IsType,0,LOCATION_EXTRA,0,nil,TYPE_XYZ):Iter() do
    if not given[fc] and known(fc,nil) then
     given[fc]=true
     local proc=Effect.CreateEffect(fc)
     proc:SetType(EFFECT_TYPE_FIELD)
     proc:SetDescription(1173)
     proc:SetCode(EFFECT_SPSUMMON_PROC)
     proc:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
     proc:SetRange(LOCATION_EXTRA)
     proc:SetValue(SUMMON_TYPE_XYZ)
     proc:SetCondition(function(e,c,must,og,min,max)
      if not c then return true end
      if used or must or og or (min and min>1) or (max and max<1) or not known(c,e) then return false end
      return #materials(c,c:GetControler())>0
     end)
     proc:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c,must,og,min,max)
      if used or not c or must or og or (min and min>1) or (max and max<1) or not known(c,e) then return false end
      local g=materials(c,tp)
      if #g==0 then return false end
      Relic.Show()
      D.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
      local sg=g:Select(tp,1,1,D.IsSummonCancelable(),nil)
      if not sg or #sg~=1 then return false end
      sg:KeepAlive()
      e:SetLabelObject(sg)
      return true
     end)
     proc:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
      local sg=e:GetLabelObject()
      if not sg then return end
      used=true
      c:SetMaterial(sg)
      D.Overlay(c,sg,true)
      sg:DeleteGroup()
      e:SetLabelObject(nil)
      Relic.Flash()
     end)
     fc:RegisterEffect(proc)
    end
   end
  end
  grant()
  for _,code in ipairs({EVENT_PHASE_START|PHASE_DRAW,EVENT_TO_DECK}) do
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(grant)
   Duel.RegisterEffect(e,0)
  end
 end
end
