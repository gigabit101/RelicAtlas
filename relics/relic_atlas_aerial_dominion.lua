-- Winged Formation: 300 ATK per distinct OTHER original Harpie name, maximum 900.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414F05)==0 then
  Duel.RegisterFlagEffect(0,0x52414F05,0,0,1)
  local function harpie(c,tp)
   return c:IsFaceup() and c:IsMonster() and c:IsOwner(tp) and c:IsControler(tp)
     and (c:GetOriginalType()&TYPE_MONSTER)~=0 and c:IsOriginalSetCard(0x64)
  end
  local function original(c)
   local printed=c:GetOriginalCode()
   -- These four printed monsters are rule-treated as Harpie Lady, but
   -- have different printed names. Keep them distinct, unlike alt art.
   if printed==91932350 or printed==27927359 or printed==54415063 or printed==80316585 then
    return printed
   end
   if c.GetOriginalCodeRule then
    local code=c:GetOriginalCodeRule()
    if code and code~=0 then return code end
   end
   return printed
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD)
  e:SetCode(EFFECT_UPDATE_ATTACK)
  e:SetTargetRange(LOCATION_MZONE,0)
  e:SetTarget(function(e,c) return harpie(c,e:GetHandlerPlayer()) end)
  e:SetValue(function(e,c)
   local tp=e:GetHandlerPlayer()
   local own=original(c)
   local seen,n={},0
   for other in D.GetMatchingGroup(harpie,tp,LOCATION_MZONE,0,c,tp):Iter() do
    local code=original(other)
    if code~=0 and code~=own and not seen[code] then
     seen[code]=true
     n=n+1
     if n>=3 then return 900 end
    end
   end
   return n*300
  end)
  Duel.RegisterEffect(e,0)
 end
end

-- Hunting Season: reward a successful opposing-card destruction by the actual Hunting Ground trigger.
do
 local D=(_G and _G.Duel) or Duel
 if Duel.GetFlagEffect(0,0x52414F06)==0 then
  Duel.RegisterFlagEffect(0,0x52414F06,0,0,1)
  local used=-1
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_DESTROYED)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used==D.GetTurnCount() or not eg or rp~=tp or not re
     or not re:IsHasType(EFFECT_TYPE_TRIGGER_F) or re:GetCode()~=(EVENT_CUSTOM+75782277) then return end
   local h=re:GetHandler()
   if not h or h:GetOriginalCode()~=75782277 or not h:IsControler(tp)
     or re:GetHandlerPlayer()~=tp or not h:IsSpell() then return end
   for c in eg:Iter() do
    if c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousControler(tp~1)
      and c:IsReason(REASON_EFFECT) and c:GetReasonEffect()==re and c:GetReasonPlayer()==tp then
     used=D.GetTurnCount()
     Relic.Flash()
     D.Recover(tp,600,REASON_EFFECT)
     break
    end
   end
  end)
  Duel.RegisterEffect(e,0)
 end
end
