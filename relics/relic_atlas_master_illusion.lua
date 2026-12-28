-- Circle of Dusk: reward the real Dark Magical Circle banish.
do
 if Duel.GetFlagEffect(0,0x52414C05)==0 then
  Duel.RegisterFlagEffect(0,0x52414C05,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used,pending=-1,false
  local function reward(tp)
   if not pending then return end
   pending=false
   if used==D.GetTurnCount() then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.Recover(tp,800,REASON_EFFECT)
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_REMOVE,function(e,tp,eg)
   if used==D.GetTurnCount() or pending then return end
   for c in eg:Iter() do
    if c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp
      and c:IsPreviousControler(1-tp) and c:IsPreviousLocation(LOCATION_ONFIELD) then
     local re=c:GetReasonEffect()
     local h=re and re:GetHandler()
     if h and h:GetOriginalCode()==47222536 and h:IsOriginalType(TYPE_SPELL)
       and re:IsHasType(EFFECT_TYPE_TRIGGER_O)
       and (re:GetCode()==EVENT_SUMMON_SUCCESS or re:GetCode()==EVENT_SPSUMMON_SUCCESS)
       and re:IsHasCategory(CATEGORY_REMOVE) then
      pending=true
      break
     end
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

-- Magician's Counterseal: negate one actual opposing Spell/Trap card activation.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414C08)==0 then
  Duel.RegisterFlagEffect(0,0x52414C08,0,0,1)
  local used=false
  local function original(c)
   if c.GetOriginalCodeRule then
    local k=c:GetOriginalCodeRule()
    if k and k~=0 then return k end
   end
   return c:GetOriginalCode()
  end
  local function named(c,k)
   return c:IsFaceup() and c:IsMonster() and original(c)==k
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_CHAINING)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used or rp==tp or rp>1 or not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE)
      or not D.IsChainNegatable(ev) then return end
   local h=re:GetHandler()
   if not h or (h:GetOriginalType()&(TYPE_SPELL|TYPE_TRAP))==0 or not h:IsSpellTrap() then return end
   if not D.IsExistingMatchingCard(named,tp,LOCATION_MZONE,0,1,nil,46986414)
     or not D.IsExistingMatchingCard(named,tp,LOCATION_MZONE,0,1,nil,38033121) then return end
   Relic.Show()
   if not D.SelectYesNo(tp,94) then return end
   if D.IsChainNegatable(ev) and D.NegateActivation(ev) then
    used=true
    Relic.Flash()
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414C0A
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local recipes={[50237654]=true}
  local n=1
  local given={}
  local used=false
  local function candidate(c,fc,tp)
   return c:IsFaceup() and c:IsMonster() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and c:IsReleasable() and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_FUSION|MATERIAL_FUSION) and c:IsCode(46986414,38033121)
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
