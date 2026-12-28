-- Royal Reckoning: two opposing monsters destroyed by one RDA effect.
do
 if Duel.GetFlagEffect(0,0x52414A07)==0 then
  Duel.RegisterFlagEffect(0,0x52414A07,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used,pending=-1,false
  local active,activeLink=nil,nil
  local seen={}
  local function royal(re)
   local c=re and re:GetHandler()
   return c and c:IsMonster() and c:IsSetCard(0x1045)
  end
  local function reward(tp)
   if not pending then return end
   pending=false
   if used==D.GetTurnCount() or D.GetFieldGroupCount(tp,LOCATION_DECK,0)<2
     or not D.IsPlayerCanDraw(tp,1) then return end
   used=D.GetTurnCount()
   Relic.Flash()
   D.Draw(tp,1,REASON_EFFECT)
  end
  local function register(code,operation)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(operation)
   Duel.RegisterEffect(e,0)
  end
  register(EVENT_CHAIN_SOLVING,function(e,tp,eg,ep,ev,re,r,rp)
   active,activeLink,seen=nil,nil,{}
   if rp==tp and royal(re) then active,activeLink=re,ev end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   if used==D.GetTurnCount() or pending then return end
   local byEffect={}
   for c in eg:Iter() do
    if c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==tp
      and c:IsPreviousControler(1-tp) and c:IsPreviousLocation(LOCATION_MZONE)
      and c:IsPreviousTypeOnField(TYPE_MONSTER) then
     local re=c:GetReasonEffect()
     if royal(re) then
      byEffect[re]=byEffect[re] or {}
      byEffect[re][c:GetCardID()]=true
     end
    end
   end
   for re,ids in pairs(byEffect) do
    if re==active then
     for id in pairs(ids) do seen[id]=true end
     ids=seen
    end
    local n=0
    for _ in pairs(ids) do n=n+1 end
    if n>=2 then pending=true break end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_CHAIN_SOLVED,function(e,tp,eg,ep,ev)
   if ev==activeLink then active,activeLink,seen=nil,nil,{} end
  end)
  register(EVENT_CHAIN_END,function(e,tp)
   active,activeLink,seen=nil,nil,{}
   reward(tp)
  end)
 end
end
