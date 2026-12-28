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

-- Scarlet Reassembly: a real DARK Dragon Synchro upgrade protects itself this turn.
do
 if Duel.GetFlagEffect(0,0x52414A08)==0 then
  Duel.RegisterFlagEffect(0,0x52414A08,0,0,1)
  local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
  local marker=0x52414A58
  local function dark_dragon_synchro(c)
   return c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK)
  end
  local function upgraded(c)
   for mat in c:GetMaterial():Iter() do
    if mat:IsPreviousLocation(LOCATION_MZONE) then
     if mat:IsPreviousTypeOnField(TYPE_SYNCHRO) and mat:IsPreviousRaceOnField(RACE_DRAGON)
       and mat:IsPreviousAttributeOnField(ATTRIBUTE_DARK) then return true end
    elseif dark_dragon_synchro(mat) then return true end
   end
   return false
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   local flashed=false
   for c in eg:Iter() do
    if c:IsFaceup() and c:IsControler(0) and c:IsSummonPlayer(0)
      and c:IsSummonType(SUMMON_TYPE_SYNCHRO) and dark_dragon_synchro(c)
      and c:GetFlagEffect(marker)==0 and upgraded(c) then
     c:RegisterFlagEffect(marker,reset,0,1)
     local p=Effect.CreateEffect(c)
     p:SetType(EFFECT_TYPE_SINGLE)
     p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
     p:SetRange(LOCATION_MZONE)
     p:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
     p:SetCountLimit(1)
     p:SetValue(function(e,re,r,rp)
      return re~=nil and (r&REASON_EFFECT)~=0 and rp~=e:GetHandlerPlayer() and rp<2
     end)
     p:SetReset(reset)
     c:RegisterEffect(p)
     flashed=true
    end
   end
   if flashed then Relic.Flash() end
  end)
  Duel.RegisterEffect(e,0)
 end
end

-- Crimson Overdrive: Archfiend Ascension fusion-exclusive bonus.
do
 if Duel.GetFlagEffect(0,0x52414A0A)==0 then
  Duel.RegisterFlagEffect(0,0x52414A0A,0,0,1)
  local used=false
  local reset=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
  local function resonator(c)
   for mat in c:GetMaterial():Iter() do
    if mat:IsType(TYPE_MONSTER) and mat:IsSetCard(0x57) then return true end
   end
   return false
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_SPSUMMON_SUCCESS)
  e:SetOperation(function(e,tp,eg)
   if used then return end
   for c in eg:Iter() do
    if c:IsFaceup() and c:IsControler(0) and c:IsSummonPlayer(0)
      and c:IsSummonType(SUMMON_TYPE_SYNCHRO) and c:IsType(TYPE_SYNCHRO)
      and c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK) and resonator(c) then
     used=true
     local a=Effect.CreateEffect(c)
     a:SetType(EFFECT_TYPE_SINGLE)
     a:SetCode(EFFECT_UPDATE_ATTACK)
     a:SetValue(1500)
     a:SetReset(reset)
     c:RegisterEffect(a)
     local b=Effect.CreateEffect(c)
     b:SetType(EFFECT_TYPE_SINGLE)
     b:SetCode(EFFECT_EXTRA_ATTACK)
     b:SetValue(1)
     b:SetReset(reset)
     c:RegisterEffect(b)
     Relic.Flash()
     break
    end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
