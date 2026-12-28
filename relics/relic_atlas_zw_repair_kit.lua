-- ZW Repair Kit: recover the precise ZW destroyed from a surviving Utopia.
do
 if Duel.GetFlagEffect(0,0x52414E04)==0 then
  Duel.RegisterFlagEffect(0,0x52414E04,0,0,1)
  local D=(_G and _G.Duel) or Duel
  local used=-1
  local leaving,pending={},{}
  local function utopia(c,tp)
   return c and c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE)
    and (c:IsSetCard(0x107f) or c:GetOriginalCode()==21521304)
  end
  local function zw(c,tp)
   return c:IsOwner(tp) and c:IsOriginalType(TYPE_MONSTER)
    and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN)
    and c:IsSetCard(0x107e)
  end
  local function reward(tp)
   local claims=pending
   pending={}
   if used==D.GetTurnCount() then return end
   local g=D.GetMatchingGroup(function(c)
    local p=claims[c:GetCardID()]
    return p and zw(c,tp) and c:IsAbleToHand() and c:GetFieldID()==p.field
      and utopia(p.host,tp) and p.host:GetFieldID()==p.hostfield
   end,tp,LOCATION_GRAVE,0,nil)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local c=g:Select(tp,1,1,nil):GetFirst()
   if c and D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    used=D.GetTurnCount()
    D.ConfirmCards(1-tp,c)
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
  register(EVENT_LEAVE_FIELD_P,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    leaving[id]=nil
    local h=c:GetEquipTarget()
    if c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_SZONE)
      and zw(c,tp) and utopia(h,tp) then
     leaving[id]={host=h,hostfield=h:GetFieldID()}
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    local p=leaving[id]
    leaving[id]=nil
    if used~=D.GetTurnCount() and p and c:IsLocation(LOCATION_GRAVE) and zw(c,tp)
      and c:IsPreviousLocation(LOCATION_SZONE) and c:IsPreviousControler(tp)
      and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp
      and c:IsPreviousPosition(POS_FACEUP) and utopia(p.host,tp) and p.host:GetFieldID()==p.hostfield then
     pending[id]={host=p.host,hostfield=p.hostfield,field=c:GetFieldID()}
    end
   end
   if D.GetCurrentChain()==0 then reward(tp) end
  end)
  register(EVENT_MOVE,function(e,tp,eg)
   for id,p in pairs(pending) do
    if not utopia(p.host,tp) or p.host:GetFieldID()~=p.hostfield then pending[id]=nil end
   end
  end)
  register(EVENT_CHANGE_POS,function(e,tp,eg)
   for id,p in pairs(pending) do
    if not utopia(p.host,tp) then pending[id]=nil end
   end
  end)
  register(EVENT_CHAIN_END,function(e,tp) reward(tp) leaving={} end)
 end
end
