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
