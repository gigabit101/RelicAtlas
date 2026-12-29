-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415403
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function letter(c) local k=c:GetOriginalCodeRule() return k==31893528 or k==67287533 or k==94772232 or k==30170981 end
local function board(c) return c:GetOriginalCodeRule()==94212438 end
local function message(c) return board(c) or letter(c) end
local function field(c,p) return c:IsFaceup() and c:IsOwner(p) and c:IsControler(p) and c:IsLocation(LOCATION_ONFIELD) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=false
local destroyed=false
local boards={}
reg(EVENT_TO_GRAVE,function(e,tp,eg)
 if used or D.GetCurrentChain()==0 then return end
 for c in eg:Iter() do
  if board(c) and c:IsOwner(tp) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP) then boards[c:GetCardID()]=c:GetFieldID() end
 end
end)
reg(EVENT_DESTROYED,function(e,tp,eg)
 if used or D.GetCurrentChain()==0 then return end
 for c in eg:Iter() do
  if message(c) and c:IsOwner(tp) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==(1-tp) then destroyed=true end
 end
end)
reg(EVENT_CHAIN_END,function(e,tp)
 local candidates,ok=boards,destroyed boards,destroyed={},false
 if used or not ok then return end
 local g=D.GetMatchingGroup(function(c) return board(c) and c:IsOwner(tp) and candidates[c:GetCardID()]==c:GetFieldID() and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Relic.Show() D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=g:Select(tp,1,1,nil):GetFirst()
 if c and D.SendtoHand(c,tp,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then used=true Relic.Flash() D.ConfirmCards(1-tp,c) end
end)
 end
end

-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415404
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local used=0
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_END) e:SetCountLimit(1)
e:SetOperation(function(e,tp)
 if used>=3 or D.GetTurnPlayer()~=tp then return end
 for _,f in ipairs({D.GetPlayerEffect(tp,95308449)}) do
  if f:GetOwnerPlayer()==tp and f:GetValue()<20 then used=used+1 Relic.Flash() D.Recover(tp,300,REASON_EFFECT) break end
 end
end)
Duel.RegisterEffect(e,0)
 end
end

-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x5241540a
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function letter(c) local k=c:GetOriginalCodeRule() return k==31893528 or k==67287533 or k==94772232 or k==30170981 end
local function board(c) return c:GetOriginalCodeRule()==94212438 end
local function message(c) return board(c) or letter(c) end
local function field(c,p) return c:IsFaceup() and c:IsOwner(p) and c:IsControler(p) and c:IsLocation(LOCATION_ONFIELD) end
local used=false
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_PHASE+PHASE_STANDBY) e:SetCountLimit(1)
e:SetOperation(function(e,tp)
 if used or D.GetTurnPlayer()~=tp or not D.IsExistingMatchingCard(function(c) return field(c,tp) and board(c) end,tp,LOCATION_ONFIELD,0,1,nil) then return end
 local g=D.GetMatchingGroup(function(c) return letter(c) and c:IsOwner(tp) and c:IsAbleToHand() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) and not D.IsExistingMatchingCard(function(m) return field(m,tp) and m:GetOriginalCodeRule()==c:GetOriginalCodeRule() end,tp,LOCATION_ONFIELD,0,1,nil) end,tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Relic.Show() if not D.SelectYesNo(tp,94) then return end
 D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local c=g:Select(tp,1,1,nil):GetFirst()
 if c and D.SendtoHand(c,tp,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then used=true Relic.Flash() D.ConfirmCards(1-tp,c) end
end)
Duel.RegisterEffect(e,0)
 end
end
