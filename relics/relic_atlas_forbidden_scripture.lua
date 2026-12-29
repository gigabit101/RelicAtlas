-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415303
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function piece(c) local k=c:GetOriginalCodeRule() return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921 end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=-1
local pending=false
local function reward(p)
 if not pending then return end
 pending=false
 if used==D.GetTurnCount() then return end
 used=D.GetTurnCount() Relic.Flash() D.Recover(p,500,REASON_EFFECT)
end
reg(EVENT_TO_HAND,function(e,tp,eg,ep,ev,re,r,rp)
 if used==D.GetTurnCount() or rp~=tp or not re then return end
 local h=re:GetHandler()
 if not h or not h:IsOwner(tp) or not re:IsHasType(EFFECT_TYPE_TRIGGER_F) then return end
 local k=h:GetOriginalCodeRule()
 if k~=26202165 and k~=78010363 then return end
 for c in eg:Iter() do
  if piece(c) and c:IsOwner(tp) and c:IsControler(tp) and c:IsPreviousLocation(LOCATION_DECK)
   and c:IsReason(REASON_EFFECT) and c:GetReasonEffect()==re then pending=true break end
 end
 if D.GetCurrentChain()==0 then reward(tp) end
end)
reg(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

-- Relic Atlas: Solomon Muto.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415304
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used,pending=false,false
local function reward(p)
 if not pending then return end pending=false
 if used or D.GetFieldGroupCount(p,LOCATION_DECK,0)<2 or not D.IsPlayerCanDraw(p,1) then return end
 used=true Relic.Flash() D.Draw(p,1,REASON_EFFECT)
end
reg(EVENT_DRAW,function(e,tp,eg,ep,ev,re,r,rp)
 if used or ep~=tp or rp~=tp or not re or #eg==0 or not re:IsHasType(EFFECT_TYPE_IGNITION) then return end
 local h=re:GetHandler()
 if not h or h:GetOriginalCodeRule()~=70791313 or not h:IsOwner(tp) then return end
 pending=true
 if D.GetCurrentChain()==0 then reward(tp) end
end)
reg(EVENT_CHAIN_END,function(e,tp) reward(tp) end)
 end
end

-- Fusion-exclusive: one optional ignition effect on a real active-hand piece.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241530a
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=false
  local marker=0x5241532a
  local ids={33396948,7902349,70903634,44519536,8124921}
  local function piece(c)
   local k=c:GetOriginalCodeRule()
   return k==33396948 or k==7902349 or k==70903634 or k==44519536 or k==8124921
  end
  local function missing(p)
   local seen,shown={},Group.CreateGroup()
   for c in D.GetMatchingGroup(function(c) return c:IsOwner(p) and piece(c) end,p,LOCATION_HAND,0,nil):Iter() do
    local k=c:GetOriginalCodeRule()
    if not seen[k] then seen[k]=true shown:AddCard(c) end
   end
   if #shown~=4 then return nil end
   for _,k in ipairs(ids) do if not seen[k] then return k,shown end end
  end
  local function candidate(c,p,k)
   return c:IsOwner(p) and c:GetOriginalCodeRule()==k and c:IsLocation(LOCATION_DECK)
  end
  local function available(p)
   local k=missing(p)
   return not used and D.GetTurnPlayer()==p and D.GetLP(p)>2000 and D.CheckLPCost(p,2000)
    and k and D.IsExistingMatchingCard(candidate,p,LOCATION_DECK,0,1,nil,p,k)
  end
  local function grant(p)
   for c in D.GetMatchingGroup(function(c) return c:IsOwner(p) and piece(c) end,p,LOCATION_HAND,0,nil):Iter() do
    if c:GetFlagEffect(marker)==0 then
     local reset=RESET_EVENT|RESETS_STANDARD
     c:RegisterFlagEffect(marker,reset,0,1)
     local e=Effect.CreateEffect(c)
     e:SetType(EFFECT_TYPE_IGNITION)
     e:SetRange(LOCATION_HAND)
     e:SetDescription(aux.Stringid(33396948,0))
     e:SetCondition(function(e,tp) return available(tp) end)
     e:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk)
      if chk==0 then return available(tp) end
      local k,shown=missing(tp)
      used=true e:SetLabel(k)
      Relic.Show() D.ConfirmCards(1-tp,shown) D.PayLPCost(tp,2000)
     end)
     e:SetOperation(function(e,tp)
      local k=missing(tp)
      if k~=e:GetLabel() then return end
      local target=D.GetMatchingGroup(candidate,tp,LOCATION_DECK,0,nil,tp,k):GetFirst()
      if not target then return end
      D.ConfirmCards(1-tp,target)
      D.DisableShuffleCheck() D.MoveSequence(target,SEQ_DECKTOP)
      Relic.Flash()
     end)
     e:SetReset(reset)
     c:RegisterEffect(e)
    end
   end
  end
  local watch=Effect.GlobalEffect()
  watch:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  watch:SetCode(EVENT_ADJUST)
  watch:SetOperation(function(e,tp) if not used then grant(tp) end end)
  Duel.RegisterEffect(watch,0)
 end
end
