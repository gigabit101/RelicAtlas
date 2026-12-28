-- Relic Atlas: Thorned Sanctuary.
-- Apply only while the genuine Black Rose Dragon field-wipe chain link resolves.
do
 if Duel.GetFlagEffect(0,0x52414A01)==0 then
  Duel.RegisterFlagEffect(0,0x52414A01,0,0,1)
  local used=false
  local function eligible(c,rose)
   return c~=rose and c:IsFaceup() and c:IsRace(RACE_PLANT)
  end
  local e=Effect.GlobalEffect()
  e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e:SetCode(EVENT_CHAIN_SOLVING)
  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
   if used or rp~=0 or not re then return end
   -- Thorn Garden's fusion bonus takes precedence on its first wipe.
   if Duel.GetFlagEffect(0,0x52414A59)>0 and (Duel.GetFlagEffect(0,0x52414A19)==0 or Duel.GetFlagEffectLabel(rp,0x52414A29)==ev) then return end
   local rose=re:GetHandler()
   if not rose or rose:GetOriginalCode()~=73580471 or re:GetCode()~=EVENT_SPSUMMON_SUCCESS
      or re:GetDescription()~=aux.Stringid(73580471,0) or not re:IsHasCategory(CATEGORY_DESTROY) then return end
   local candidates=Duel.GetMatchingGroup(eligible,0,LOCATION_MZONE,0,nil,rose)
   if #candidates==0 then return end
   -- Group selection takes the absolute activating player, not a wrapped Duel API.
   Relic.Show()
   Duel.Hint(HINT_SELECTMSG,0,HINTMSG_FACEUP)
   local c=candidates:Select(rp,0,1,nil):GetFirst()
   if not c then return end
   local protect=Effect.CreateEffect(c)
   protect:SetType(EFFECT_TYPE_SINGLE)
   protect:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
   protect:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
   protect:SetValue(function(e,te) return te==re end)
   protect:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_CONTROL|RESET_CHAIN)
   c:RegisterEffect(protect)
   used=true
   Relic.Flash()
  end)
  Duel.RegisterEffect(e,0)
 end
end
