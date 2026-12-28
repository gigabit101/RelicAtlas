do
 local guard=0x52414E07
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c)
   return c:IsFaceup() and c:IsType(TYPE_XYZ) and (c:IsSetCard(0x55) or c:IsSetCard(0x7B))
  end)
  e:SetValue(function(e,c) return math.min(5,c:GetOverlayCount())*200 end)
  Duel.RegisterEffect(e,0)
 end
end

do
 local D=(_G and _G.Duel) or Duel
 local guard=0x52414E08
 if Duel.GetFlagEffect(0,guard)==0 then
  Duel.RegisterFlagEffect(0,guard,0,0,1)
  local used=-1
  local captured,pending={},{}
  local function material(c,p)
   return c:IsOwner(p) and c:IsOriginalType(TYPE_MONSTER)
    and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN)
    and (c:IsOriginalSetCard(0x55) or c:IsOriginalSetCard(0x7B))
  end
  local function legal(c,p,records)
   return c:IsLocation(LOCATION_GRAVE) and material(c,p)
    and records[c:GetCardID()]==c:GetFieldID() and c:IsAbleToHand()
    and not c:IsHasEffect(EFFECT_NECRO_VALLEY)
  end
  local function finish(p)
   local turn=D.GetTurnCount()
   if used==turn or not next(pending) then return end
   local records=pending
   pending={}
   local g=D.GetMatchingGroup(legal,p,LOCATION_GRAVE,0,nil,p,records)
   if #g==0 then return end
   Relic.Show()
   D.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)
   local c=g:Select(p,0,1,nil):GetFirst()
   if not c or not legal(c,p,records) then return end
   if D.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then
    used=turn
    Relic.Flash()
    D.ConfirmCards(1-p,c)
   end
  end
  local function register(code,op)
   local e=Effect.GlobalEffect()
   e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
   e:SetCode(code)
   e:SetOperation(op)
   Duel.RegisterEffect(e,0)
  end
  -- Capture the actual overlay group before the host leaves. Native rule
  -- cleanup is AFTER DESTROYED for effect destruction, but BEFORE DESTROYED
  -- for battle destruction; wait for both, in either order.
  register(EVENT_LEAVE_FIELD_P,function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for x in eg:Iter() do
    if x:IsLocation(LOCATION_MZONE) and x:IsControler(tp) and x:IsFaceup()
     and x:IsType(TYPE_XYZ) and (x:IsSetCard(0x55) or x:IsSetCard(0x7B))
     and x:IsReason(REASON_DESTROY) and x:GetReasonPlayer()==1-tp then
     local host=x:GetCardID()
     for m in x:GetOverlayGroup():Iter() do
      if material(m,tp) then captured[m:GetCardID()]={host=host,field=m:GetFieldID()} end
     end
    end
   end
  end)
  register(EVENT_DESTROYED,function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for x in eg:Iter() do
    if x:IsPreviousControler(tp) and x:IsPreviousLocation(LOCATION_MZONE)
     and x:IsPreviousPosition(POS_FACEUP) and x:IsReason(REASON_DESTROY)
     and x:GetReasonPlayer()==1-tp then
     local host=x:GetCardID()
     -- Effect destruction: material is still attached at this event.
     for m in x:GetOverlayGroup():Iter() do
      local record=captured[m:GetCardID()]
      if record and record.host==host and record.field==m:GetFieldID() then
       record.confirmed=true
      end
     end
     -- Battle destruction: the captured material already reached the GY.
     for id,record in pairs(captured) do
      if record.host==host and record.grave then
       pending[id]=record.grave
       captured[id]=nil
      end
     end
    end
   end
   if D.GetCurrentChain()==0 then finish(tp) end
  end)
  register(EVENT_TO_GRAVE,function(e,tp,eg)
   if used==D.GetTurnCount() then return end
   for c in eg:Iter() do
    local id=c:GetCardID()
    local record=captured[id]
    captured[id],pending[id]=nil,nil
    if record and not record.grave and c:IsPreviousLocation(LOCATION_OVERLAY)
     and c:IsReason(REASON_RULE) and c:IsReason(REASON_LOST_TARGET)
     and c:IsLocation(LOCATION_GRAVE) and material(c,tp) then
     record.grave=c:GetFieldID()
     if record.confirmed then pending[id]=record.grave else captured[id]=record end
    end
   end
   if D.GetCurrentChain()==0 then finish(tp) end
  end)
  local function forget(e,tp,eg)
   for c in eg:Iter() do
    local id=c:GetCardID()
    captured[id],pending[id]=nil,nil
   end
  end
  register(EVENT_TO_HAND,forget)
  register(EVENT_TO_DECK,forget)
  register(EVENT_REMOVE,forget)
  register(EVENT_CHAIN_END,function(e,tp)
   finish(tp)
   captured,pending={},{}
  end)
 end
end
