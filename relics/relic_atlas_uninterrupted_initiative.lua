do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.silent_spell then
  __relic_atlas_v3.silent_spell=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAINING)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or rp~=0 or Duel.GetTurnPlayer()~=0 or not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
 local c=re:GetHandler()
 if c and c:IsType(TYPE_SPELL) and not c:IsType(TYPE_RITUAL|TYPE_QUICKPLAY|TYPE_CONTINUOUS|TYPE_EQUIP|TYPE_FIELD) then
  used=true Relic.Flash()
  Duel.SetChainLimit(function(_,rp,tp) return tp==0 end)
 end
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.summon_rebate then
  __relic_atlas_v3.summon_rebate=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SUMMON_NEGATED)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or Duel.GetTurnPlayer()~=0 then return end
 local own=false
 for c in eg:Iter() do if c:IsControler(0) or c:GetSummonPlayer()==0 then own=true break end end
 if not own then return end
 used=true Relic.Flash()
 local limit=1
 for _,existing in ipairs({Duel.GetPlayerEffect(0,EFFECT_SET_SUMMON_COUNT_LIMIT)}) do
  local n=existing:GetValue() if type(n)=="number" then limit=math.max(limit,n) end
 end
 local grant=Effect.GlobalEffect() grant:SetType(EFFECT_TYPE_FIELD) grant:SetCode(EFFECT_SET_SUMMON_COUNT_LIMIT)
 grant:SetProperty(EFFECT_FLAG_PLAYER_TARGET) grant:SetTargetRange(1,0) grant:SetValue(limit+1) grant:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(grant,0)
end) Duel.RegisterEffect(e,0) end
 end
end
