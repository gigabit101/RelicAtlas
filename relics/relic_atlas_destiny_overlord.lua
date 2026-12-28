-- Malicious Loop: recover the same Destiny HERO that banished itself as its own effect cost.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414D06)==0 then
  Duel.RegisterFlagEffect(0,0x52414D06,0,0,1)
  local used=-1
  local pending={}
  local busy=false
  local function eligible(c,tp)
   return c:IsOwner(tp) and c:IsFaceup() and c:IsLocation(LOCATION_REMOVED)
     and c:IsOriginalSetCard(SET_DESTINY_HERO) and c:IsMonster() and c:IsAbleToGrave()
  end
  local function finish(tp)
   if busy or used==D.GetTurnCount() or not next(pending) or D.GetCurrentChain()~=0 then return end
   local candidates=pending
   pending={}
   local g=D.GetMatchingGroup(function(c)
    return eligible(c,tp) and candidates[c:GetCardID()]==c:GetFieldID()
   end,tp,LOCATION_REMOVED,0,nil)
   if #g==0 then return end
   busy=true
   local c=g:GetFirst()
   if #g>1 then
    Relic.Show()
    D.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    c=g:Select(tp,1,1,nil):GetFirst()
   end
   if c and D.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
    used=D.GetTurnCount()
    Relic.Flash()
   end
   busy=false
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_REMOVE)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if busy or used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    local reason=c:GetReasonEffect()
    if eligible(c,tp) and c:IsPreviousLocation(LOCATION_GRAVE)
      and c:IsPreviousControler(tp) and c:GetReasonPlayer()==tp and c:IsReason(REASON_COST)
      and reason and reason:GetHandler()==c and reason:GetHandlerPlayer()==tp then
     pending[c:GetCardID()]=c:GetFieldID()
    end
   end
  end)
  Duel.RegisterEffect(e,0)
  for _,event in ipairs({EVENT_CHAIN_END,EVENT_ADJUST}) do
   local f=Effect.GlobalEffect()
   f:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   f:SetCode(event)
   f:SetOperation(function(e,tp) finish(tp) end)
   Duel.RegisterEffect(f,0)
  end
 end
end

-- Relic Atlas: Destiny Ledger.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414D08)==0 then
  Duel.RegisterFlagEffect(0,0x52414D08,0,0,1)
  local used=false
  local pending=nil
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_DRAW,function(e,tp,eg,ep,ev,re,r,rp)
   if used or pending or ep~=tp or rp~=tp or (r&REASON_EFFECT)==0 or not re
      or not re:IsHasType(EFFECT_TYPE_ACTIVATE) or not eg or eg:GetCount()==0 then return end
   local spell=re:GetHandler()
   if not spell or spell:GetOriginalCode()~=45809008 or not spell:IsSpell() or not spell:IsOwner(tp)
      or not spell:IsLocation(LOCATION_SZONE|LOCATION_GRAVE) then return end
   for c in eg:Iter() do
    if c:GetReasonEffect()==re and c:GetReasonPlayer()==tp then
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

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414D0B
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local recipes={[76263644]=true}
  local n=1
  local given={}
  local used=false
  local function candidate(c,fc,tp)
   return c:IsFaceup() and c:IsMonster() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and c:IsReleasable() and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_FUSION|MATERIAL_FUSION) and c:IsCode(83965310,17132130)
  end
  local function valid(fc,tp,e)
   local g=D.GetMatchingGroup(candidate,tp,LOCATION_MZONE,0,nil,fc,tp)
   local function rescon(sg,e,p,mg)
    return D.GetLocationCountFromEx(p,p,sg,fc)>0
   end
   return g,rescon
  end
  local function grant()
   if not aux.SelectUnselectGroup or not EFFECT_SPSUMMON_PROC then return end
   for fc in Duel.GetMatchingGroup(Card.IsType,0,LOCATION_EXTRA,0,nil,TYPE_FUSION):Iter() do
    if not given[fc] and recipes[fc:GetOriginalCode()] then
     -- Known recipes have no additional summon condition or inherent summon procedure.
     -- Never rewrite or circumvent any unknown/native restriction introduced by an update.
     if not fc:GetCardEffect(EFFECT_SPSUMMON_CONDITION) and not fc:GetCardEffect(EFFECT_SPSUMMON_PROC) then
      given[fc]=true
      local proc=Effect.CreateEffect(fc)
      proc:SetType(EFFECT_TYPE_FIELD)
      proc:SetCode(EFFECT_SPSUMMON_PROC)
      proc:SetProperty(EFFECT_FLAG_UNCOPYABLE)
      proc:SetRange(LOCATION_EXTRA)
      proc:SetValue(SUMMON_TYPE_FUSION)
      proc:SetCondition(function(e,c)
       if not c then return true end
       if used or not recipes[c:GetOriginalCode()] or c:GetCardEffect(EFFECT_SPSUMMON_CONDITION) then return false end
       for _,other in ipairs({c:GetCardEffect(EFFECT_SPSUMMON_PROC)}) do if other~=e then return false end end
       local tp=c:GetControler()
       local g,rescon=valid(c,tp,e)
       return aux.SelectUnselectGroup(g,e,tp,n,n,rescon,0)
      end)
      proc:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,c)
       if used or not c then return false end
       local g,rescon=valid(c,tp,e)
       if not aux.SelectUnselectGroup(g,e,tp,n,n,rescon,0) then return false end
       local sg=aux.SelectUnselectGroup(g,e,tp,n,n,rescon,1,tp,HINTMSG_RELEASE,nil,nil,true)
       if not sg or #sg~=n or not rescon(sg,e,tp,g) then return false end
       sg:KeepAlive()
       e:SetLabelObject(sg)
       return true
      end)
      proc:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c)
       local materials=e:GetLabelObject()
       if not materials then return end
       used=true
       c:SetMaterial(materials)
       D.Release(materials,REASON_COST|REASON_MATERIAL|REASON_FUSION)
       materials:DeleteGroup()
       e:SetLabelObject(nil)
       Relic.Flash()
      end)
      fc:RegisterEffect(proc)
     end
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
