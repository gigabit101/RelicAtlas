do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414D03
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local tracked,pending={},{}
  local function magic(re,p)
   local h=re and re:GetHandler()
   if h and h:GetOriginalCodeRule()==24643836 and h:IsSpell() and h:IsOwner(p)
    and h:IsLocation(LOCATION_GRAVE) and re:GetCode()==EVENT_TO_GRAVE
    and re:IsHasType(EFFECT_TYPE_TRIGGER_F) and re:GetHandlerPlayer()==p then
    return h
   end
  end
  local function register(code,op)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(op)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_CHAINING,function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() or rp~=tp then return end
   local h=magic(re,tp)
   if h then
    tracked[re]={card=h,id=h:GetCardID(),field=h:GetFieldID()}
   end
  end)
  register(EVENT_TO_HAND,function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() or #eg~=3 or rp~=tp then return end
   local h=magic(re,tp)
   local record=tracked[re]
   if not h or not record or record.card~=h or record.id~=h:GetCardID()
    or record.field~=h:GetFieldID() then return end
   local seen={}
   for c in eg:Iter() do
    local code=c:GetCode()
    if (code~=12482652 and code~=42941100 and code~=79335209) or seen[code]
      or not c:IsControler(tp) or not c:IsLocation(LOCATION_HAND)
      or not c:IsPreviousControler(tp) or not c:IsPreviousLocation(LOCATION_DECK)
      or c:GetReasonPlayer()~=tp or not c:IsReason(REASON_EFFECT)
      or c:GetReasonEffect()~=re then return end
    seen[code]=true
   end
   if seen[12482652] and seen[42941100] and seen[79335209] then
    pending[record.id]=record.field
   end
  end)
  register(EVENT_CHAIN_END,function(e,tp)
   local cards=pending
   tracked,pending={},{}
   local turn=D.GetTurnCount()
   if used==turn or not next(cards) then return end
   local g=D.GetMatchingGroup(function(c)
    return c:GetOriginalCodeRule()==24643836 and c:IsOwner(tp)
     and cards[c:GetCardID()]==c:GetFieldID() and c:IsAbleToDeck()
     and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
   end,tp,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
   local c=g:Select(tp,0,1,nil):GetFirst()
   if not c or not c:IsLocation(LOCATION_GRAVE) or cards[c:GetCardID()]~=c:GetFieldID()
    or not c:IsAbleToDeck() or c:IsHasEffect(EFFECT_NECRO_VALLEY) then return end
   if D.SendtoDeck(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 and c:IsLocation(LOCATION_DECK) then
    used=turn
    Relic.Flash()
   end
  end)
 end
end

-- Neighborhood Recycling: return one exact Ojama Fusion material.
do
 if Duel.GetFlagEffect(0,0x52414D04)==0 then
  Duel.RegisterFlagEffect(0,0x52414D04,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local pending={}
  local function eligible(c,tp)
   return c:IsLocation(LOCATION_GRAVE) and c:IsOwner(tp)
    and c:IsOriginalType(TYPE_MONSTER) and c:IsOriginalType(TYPE_NORMAL)
    and not c:IsOriginalType(TYPE_TOKEN) and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK)
    and c:IsSetCard(0xf) and c:IsAbleToHand()
  end
  local function reward(tp)
   if not next(pending) then return end
   local claims=pending
   pending={}
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(function(c)
    return eligible(c,tp) and claims[c:GetCardID()]==c:GetFieldID()
   end,tp,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    D.ConfirmCards(1-tp,c)
    used=D.GetTurnCount()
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
  register(EVENT_SPSUMMON_SUCCESS,function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    if c:IsFaceup() and c:IsControler(tp) and c:IsSummonPlayer(tp)
      and c:IsType(TYPE_FUSION) and c:IsSummonType(SUMMON_TYPE_FUSION) and c:IsSetCard(0xf) then
     for m in c:GetMaterial():Iter() do
      if eligible(m,tp) and m:IsReason(REASON_MATERIAL) and m:IsReason(REASON_FUSION)
        and m:GetReasonCard()==c and m:GetReasonPlayer()==tp then
       pending[m:GetCardID()]=m:GetFieldID()
      end
     end
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414D09
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local recipes={[90140980]=true,[40391316]=true}
  local n=1
  local given={}
  local used=false
  local function candidate(c,fc,tp)
   return c:IsFaceup() and c:IsMonster() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and c:IsReleasable() and c:IsCanBeFusionMaterial(fc,SUMMON_TYPE_FUSION|MATERIAL_FUSION) and not c:IsType(TYPE_TOKEN) and ((fc:GetOriginalCode()==90140980 and c:IsCode(12482652,42941100,79335209)) or (fc:GetOriginalCode()==40391316 and c:IsType(TYPE_NORMAL) and c:IsSetCard(0xF)))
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
