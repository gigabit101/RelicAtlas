do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.trap_spark then
  __relic_atlas_v3.trap_spark=true
local used=false
local flag=0x72614201
local function normal(c) return c:IsType(TYPE_TRAP) and not c:IsType(TYPE_CONTINUOUS|TYPE_COUNTER) end
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_SSET)  e:SetOperation(function(e,tp,eg)
 if used then return end
 for c in eg:Iter() do if c:IsControler(0) and normal(c) then c:RegisterFlagEffect(flag,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end end
end) Duel.RegisterEffect(e,0) end
local grant=Effect.GlobalEffect() grant:SetType(EFFECT_TYPE_FIELD) grant:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
grant:SetProperty(EFFECT_FLAG_SET_AVAILABLE) grant:SetTargetRange(LOCATION_SZONE,0)
grant:SetTarget(function(e,c) return not used and normal(c) and c:GetFlagEffect(flag)>0 end)
Duel.RegisterEffect(grant,0)
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_CHAINING)  e:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
 if used or rp~=0 or not re or not re:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
 local c=re:GetHandler()
 if c and normal(c) and c:GetFlagEffect(flag)>0 then used=true Relic.Flash() end
end) Duel.RegisterEffect(e,0) end
 end
end

do
 __relic_atlas_v3=__relic_atlas_v3 or {}
 if not __relic_atlas_v3.flip_accelerator then
  __relic_atlas_v3.flip_accelerator=true
local used=false
do local e=Effect.GlobalEffect() e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) e:SetCode(EVENT_MSET)  e:SetOperation(function(e,tp,eg)
 if used or Duel.GetTurnPlayer()~=0 then return end
 local g=eg:Filter(function(c) return c:IsControler(0) and c:IsFacedown() and c:IsLocation(LOCATION_MZONE) end,nil)
 if #g==0 then return end
 Relic.Show()
 if not Duel.SelectYesNo(0,94) then return end
 local c=g:GetFirst()
 if #g>1 then Duel.Hint(HINT_SELECTMSG,0,HINTMSG_POSCHANGE) c=g:Select(0,1,1,nil):GetFirst() end
 if c then used=true Relic.Flash() Duel.ChangePosition(c,POS_FACEUP_DEFENSE) end
end) Duel.RegisterEffect(e,0) end
 end
end
