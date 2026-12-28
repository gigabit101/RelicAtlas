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
