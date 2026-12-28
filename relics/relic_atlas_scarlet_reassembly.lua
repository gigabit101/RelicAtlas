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
