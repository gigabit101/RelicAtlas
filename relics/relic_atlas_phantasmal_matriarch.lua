-- Feather Reclamation: after a real Harpie summon, optionally recover one
-- of your own face-up banished Harpie monsters to the GY.
do
 if Duel.GetFlagEffect(0,0x52414F07)==0 then
  Duel.RegisterFlagEffect(0,0x52414F07,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used,pending=-1,false
  local function harpie(c)
   return c:IsFaceup() and c:IsMonster() and c:IsSetCard(0x64)
  end
  local function eligible(c,tp)
   return c:IsLocation(LOCATION_REMOVED) and c:IsOwner(tp) and harpie(c) and c:IsAbleToGrave()
  end
  local function reward(tp)
   if not pending then return end
   pending=false
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(eligible,tp,LOCATION_REMOVED,0,nil,tp)
   if #g==0 then return end
   Relic.Show()
   if not D.SelectYesNo(tp,96) then return end
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and eligible(c,tp) and D.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
    used=D.GetTurnCount()
    Relic.Flash()
   end
  end
  local function summoned(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if harpie(c) and c:IsControler(tp) and c:IsSummonPlayer(tp) then
     pending=true
     break
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_SUMMON_SUCCESS,summoned)
  register(EVENT_SPSUMMON_SUCCESS,summoned)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

-- Storm Warning: prevent one chosen Harpie's actual opposing card-effect destruction.
do
 if Duel.GetFlagEffect(0,0x52414F08)==0 then
  Duel.RegisterFlagEffect(0,0x52414F08,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=false
  local chosen,source=nil,nil
  local declined,declinedLink=nil,nil
  local function eligible(c,tp,re)
   return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
    and c:IsMonster() and c:IsSetCard(0x64)
    and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_BATTLE|REASON_REPLACE)
    and c:GetReasonPlayer()==1-tp and c:GetReasonEffect()==re
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EFFECT_DESTROY_REPLACE)
  e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
   local opponent=1-tp
   if used or not re or rp~=opponent or (declined==re and declinedLink==D.GetCurrentChain())
     or not eg:IsExists(eligible,1,nil,tp,re) then return false end
   if chk==0 then return true end
   Relic.Show()
   if not D.SelectYesNo(tp,96) then
    if D.GetCurrentChain()>0 then declined,declinedLink=re,D.GetCurrentChain() end
    return false
   end
   local g=eg:Filter(eligible,nil,tp,re)
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if not c or not eligible(c,tp,re) then return false end
   chosen,source=c,re
   return true
  end)
  e:SetValue(function(e,c)
   return chosen==c and eligible(c,e:GetHandlerPlayer(),source)
  end)
  e:SetOperation(function()
   if chosen then
    used=true
    Relic.Flash()
    chosen,source=nil,nil
   end
  end)
  Duel.RegisterEffect(e,0)
  local function clear()
   declined,declinedLink=nil,nil
  end
  for _,code in ipairs({EVENT_CHAIN_SOLVED,EVENT_CHAIN_END}) do
   local f=Effect.GlobalEffect()
   f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   f:SetCode(code)
   f:SetOperation(clear)
   Duel.RegisterEffect(f,0)
  end
 end
end

-- Exclusive Phantasmal Matriarch bonus: one real alternative Xyz Summon.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414F0A
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local target,level=85909450,4
  local given,pending={},{}
  local used=false
  local function known(fc,ourproc)
   local params=fc.xyz_parameters
   if fc:GetOriginalCodeRule()~=target or not fc:IsType(TYPE_XYZ) or fc:GetRank()~=level
    or type(params)~="table" or fc:GetCardEffect(EFFECT_SPSUMMON_CONDITION)
    or type(params[1])~="function" or params[1]~=fc.xyz_filter
    or params[2]~=level or params[3]~=3 or params[6]~=3
    or params[4] or params[5] or params[7] or params[8] or params[9] then return false end
   local normal=0
   for _,proc in ipairs({fc:GetCardEffect(EFFECT_SPSUMMON_PROC)}) do
    if proc~=ourproc then
     local label=proc:GetLabelObject()
     local ok,code=pcall(function() return label and label:GetCode() end)
     if proc:GetValue()~=SUMMON_TYPE_XYZ or not ok or code~=946 or proc:GetDescription()~=1173 then return false end
     normal=normal+1
    end
   end
   return normal==1
  end
  local function native(c,fc,tp)
   return c:IsCanBeXyzMaterial(fc,tp) and fc.xyz_parameters[1](c,false,fc,tp)
  end
  local function candidate(c,fc,tp)
   return c:IsFaceup() and c:IsMonster() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and c:GetLevel()==level and c:IsAttribute(ATTRIBUTE_WIND) and c:IsSetCard(0x64)
    and not c:IsType(TYPE_TOKEN|TYPE_XYZ|TYPE_LINK) and c:GetOverlayCount()==0
    and not c:IsHasEffect(EFFECT_ORICHALCUM_CHAIN) and native(c,fc,tp)
  end
  local function materials(fc,tp)
   local all=Xyz.GetMaterials(tp,fc)
   local nativeg=all:Filter(native,nil,fc,tp)
   local must=aux.GetMustBeMaterialGroup(tp,all,tp,fc,nativeg,REASON_XYZ)
   return D.GetMatchingGroup(function(c)
    if not candidate(c,fc,tp) then return false end
    local g=Group.FromCards(c)
    return Xyz.CheckMaterialSet(g,fc,tp,nil,must,level) and D.GetLocationCountFromEx(tp,tp,g,fc)>0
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
      if used or next(pending) or must or og or (min and min>1) or (max and max<1) or not known(c,e) then return false end
      return #materials(c,c:GetControler())>0
     end)
     proc:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c,must,og,min,max)
      if used or next(pending) or not c or must or og or (min and min>1) or (max and max<1) or not known(c,e) then return false end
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
      pending[c]=sg:GetFirst():GetCardID()
      c:SetMaterial(sg)
      D.Overlay(c,sg,true)
      sg:DeleteGroup()
      e:SetLabelObject(nil)
     end)
     fc:RegisterEffect(proc)
    end
   end
  end
  local function register(code,op)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(op)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
   for c in eg:Iter() do
    local id=pending[c]
    pending[c]=nil
    if not used and id and c:IsSummonPlayer(tp) and c:IsSummonType(SUMMON_TYPE_XYZ)
     and c:GetMaterialCount()==1 and c:GetMaterial():GetFirst():GetCardID()==id then
     used=true
     Relic.Flash()
    end
   end
  end)
  local function clear(e,tp,eg)
   for c in eg:Iter() do pending[c]=nil end
  end
  for _,code in ipairs({EVENT_SPSUMMON_NEGATED,EVENT_TO_GRAVE,EVENT_REMOVE,EVENT_TO_HAND,EVENT_TO_DECK}) do
   register(code,clear)
  end
  grant()
  for _,code in ipairs({EVENT_PHASE_START|PHASE_DRAW,EVENT_TO_DECK}) do register(code,grant) end
 end
end
