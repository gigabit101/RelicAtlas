-- Galaxy Reentry: the same Photon Dragon actually returns after its own temporary banishment.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414E05)==0 then
  Duel.RegisterFlagEffect(0,0x52414E05,0,0,1)
  local used=-1
  local pending={}
  local function photon(c)
   return c and (c.GetOriginalCodeRule and c:GetOriginalCodeRule()==93717133
      or c:GetOriginalCode()==93717133)
  end
  local function own_effect(c,re,tp)
   return re and re:GetHandler()==c and re:IsMonsterEffect()
      and re:IsHasType(EFFECT_TYPE_QUICK_O) and re:GetCode()==EVENT_FREE_CHAIN
      and c:GetReasonPlayer()==tp
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_REMOVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if not eg then return end
   for c in eg:Iter() do
    local reason=c:GetReasonEffect()
    if photon(c) and c:IsOwner(tp) and c:IsFaceup() and c:IsPreviousLocation(LOCATION_MZONE)
      and c:IsPreviousControler(tp) and c:IsReason(REASON_EFFECT) and c:IsReason(REASON_TEMPORARY)
      and own_effect(c,reason,tp) and re==reason and D.IsBattlePhase() then
     pending[c:GetCardID()]={field=c:GetFieldID(),effect=reason,turn=D.GetTurnCount()}
    end
   end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_MOVE)
  f:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if not eg then return end
   for c in eg:Iter() do
    local k=c:GetCardID()
    local rec=pending[k]
    if rec then
     if c:IsLocation(LOCATION_REMOVED) and c:GetFieldID()==rec.field then
      -- The original banishment's own move happens immediately after EVENT_REMOVE.
     else
      pending[k]=nil
      -- Native ReturnToField retains the removal reason-effect and the card's
      -- own temporary-return flag. Generic summons use another reason-effect.
      if used~=D.GetTurnCount() and rec.turn==D.GetTurnCount()
        and photon(c) and c:IsOwner(tp) and c:IsControler(tp) and c:IsFaceup()
        and c:IsLocation(LOCATION_MZONE) and c:IsPreviousLocation(LOCATION_REMOVED)
        and c:GetFlagEffect(93717133)>0 and c:GetReasonEffect()==rec.effect and re==rec.effect
        and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_SPSUMMON)
        and D.GetCurrentPhase()==PHASE_BATTLE and D.GetCurrentChain()==0 then
       used=D.GetTurnCount()
       Relic.Flash()
       D.Recover(tp,800,REASON_EFFECT)
      end
     end
    end
   end
  end)
  Duel.RegisterEffect(f,0)
  local cleanup=Effect.GlobalEffect()
  cleanup:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  cleanup:SetCode(EVENT_PHASE|PHASE_END)
  cleanup:SetCountLimit(1)
  cleanup:SetOperation(function() pending={} end)
  Duel.RegisterEffect(cleanup,0)
 end
end

-- Galaxy Mass Driver: snapshot the exact opposing Xyz immediately before temporary removal.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414E06)==0 then
  Duel.RegisterFlagEffect(0,0x52414E06,0,0,1)
  local turn=-1
  local paid,queued=0,0
  local pending,targets={},{}
  local busy=false
  local function photon(c)
   return c and (c.GetOriginalCodeRule and c:GetOriginalCodeRule()==93717133
      or c:GetOriginalCode()==93717133)
  end
  local function refresh()
   if turn~=D.GetTurnCount() then
    turn=D.GetTurnCount()
    paid,queued=0,0
    pending={}
    targets={}
   end
  end
  local function actual(re,tp)
   local h=re and re:GetHandler()
   return photon(h) and re:IsMonsterEffect() and re:IsHasType(EFFECT_TYPE_QUICK_O)
     and re:GetCode()==EVENT_FREE_CHAIN and re:GetHandlerPlayer()==tp and D.IsBattlePhase()
  end
  local chain=Effect.GlobalEffect()
  chain:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  chain:SetCode(EVENT_CHAINING)
  chain:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   refresh()
   if busy or paid+queued>=1200 or rp~=tp or not actual(re,tp) then return end
   local g=D.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
   if not g then return end
   for c in g:Iter() do
    if c:IsControler(tp) then
     -- the source is not a damage target
    else
     targets[c:GetCardID()]={effect=re,field=c:GetFieldID()}
    end
   end
  end)
  Duel.RegisterEffect(chain,0)
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_LEAVE_FIELD_P)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   refresh()
   if busy or paid+queued>=1200 or not eg or rp~=tp or not actual(re,tp) then return end
   for c in eg:Iter() do
    local reason=c:GetReasonEffect()
    local target=targets[c:GetCardID()]
    if c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and not c:IsControler(tp)
      and c:IsType(TYPE_XYZ) and c:IsReason(REASON_EFFECT) and c:IsReason(REASON_TEMPORARY)
      and reason==re and c:GetReasonPlayer()==tp and target and target.effect==re and target.field==c:GetFieldID() then
     local count=c:GetOverlayCount()
     if count>0 then pending[c:GetCardID()]={effect=reason,count=count} end
    end
   end
  end)
  Duel.RegisterEffect(e,0)
  local f=Effect.GlobalEffect()
  f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  f:SetCode(EVENT_REMOVE)
  f:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   refresh()
   if busy or paid+queued>=1200 or not eg or rp~=tp or not actual(re,tp) then return end
   for c in eg:Iter() do
    local k=c:GetCardID()
    local rec=pending[k]
    pending[k]=nil
    if rec and rec.effect==re and c:GetReasonEffect()==re and c:IsFaceup()
      and c:IsPreviousLocation(LOCATION_MZONE) and not c:IsPreviousControler(tp)
      and c:IsLocation(LOCATION_REMOVED) and c:IsReason(REASON_EFFECT)
      and c:IsReason(REASON_TEMPORARY) and c:GetReasonPlayer()==tp then
     queued=math.min(1200-paid,queued+rec.count*300)
    end
   end
  end)
  Duel.RegisterEffect(f,0)
  local function finish(tp)
   refresh()
   if busy or queued<=0 or D.GetCurrentChain()~=0 then return end
   local amount=queued
   queued=0
   paid=paid+amount
   busy=true
   Relic.Flash()
   D.Damage(tp~1,amount,REASON_EFFECT)
   busy=false
  end
  for _,event in ipairs({EVENT_CHAIN_END,EVENT_ADJUST}) do
   local z=Effect.GlobalEffect()
   z:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   z:SetCode(event)
   z:SetOperation(function(e,tp) finish(tp) if event==EVENT_CHAIN_END then pending={}
    targets={} end end)
   Duel.RegisterEffect(z,0)
  end
 end
end

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414E0A
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local recipes={[18963306]=2,[39030163]=3,[31801517]=2,[39272762]=3,[8165596]=2,[88177324]=2}
  local level=8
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
     and c:IsCode(93717133) and native(c,fc,tp)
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
