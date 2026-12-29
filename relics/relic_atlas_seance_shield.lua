-- Relic Atlas: Yami Bakura.
do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52415401
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
local function letter(c) local k=c:GetOriginalCodeRule() return k==31893528 or k==67287533 or k==94772232 or k==30170981 end
local function board(c) return c:GetOriginalCodeRule()==94212438 end
local function message(c) return board(c) or letter(c) end
local function field(c,p) return c:IsFaceup() and c:IsOwner(p) and c:IsControler(p) and c:IsLocation(LOCATION_ONFIELD) end
local function reg(code,op) local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(code) e:SetOperation(op) Duel.RegisterEffect(e,0) end
local used=false
local selected,source={},nil
local declined,link=nil,nil
local function eligible(c,p,re)
 return field(c,p) and message(c) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_BATTLE|REASON_REPLACE)
 and c:GetReasonPlayer()==(1-p) and c:GetReasonEffect()==re
end
local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EFFECT_DESTROY_REPLACE)
e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
 if used or not re or rp~=(1-tp) or (declined==re and link==D.GetCurrentChain()) or not eg:IsExists(eligible,1,nil,tp,re) then return false end
 if chk==0 then return true end
 Relic.Show()
 if not D.SelectYesNo(tp,96) then if D.GetCurrentChain()>0 then declined,link=re,D.GetCurrentChain() end return false end
 local g=eg:Filter(eligible,nil,tp,re)
 if D.GetFlagEffect(tp,0x52415409)==0 then
  D.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE) g=g:Select(tp,1,1,nil)
 end
 selected={} source=re
 for c in g:Iter() do selected[c:GetCardID()]=c end
 return next(selected)~=nil
end)
e:SetValue(function(e,c) return selected[c:GetCardID()]==c and eligible(c,e:GetHandlerPlayer(),source) end)
e:SetOperation(function() if next(selected) then used=true Relic.Flash() selected,source={},nil end end)
Duel.RegisterEffect(e,0)
for _,code in ipairs({EVENT_CHAIN_SOLVED,EVENT_CHAIN_END}) do reg(code,function() declined,link=nil,nil end) end
 end
end
