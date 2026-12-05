local C={}
function C.enemy(game,e,damage,source)
 if e.hp<=0 then return 0 end
 local actual=math.min(e.hp,math.max(0,damage));e.hp-=actual
 if source then game.upgrade.xp(source,actual*game.config.XP.Damage*game.buffs:factor("XP",source.id),game.config) end
 if e.hp<=0 and not e.paid then e.paid=true;game.money+=e.reward;game.kills+=1 end
 return actual
end
function C.tower(game,t,damage)
 if t.wall or t.hp<=0 then return 0 end
 local oldBucket=math.ceil(t.hp/math.max(1,t.stats.Health/4))
 local amount=math.min(t.hp,math.max(1,damage-(t.stats.Armour or 0)));t.hp-=amount
 if t.hp<=0 then game.building:removeTower(game.grid:key(t.x,t.z),false)
 elseif oldBucket~=math.ceil(t.hp/math.max(1,t.stats.Health/4)) then game.grid:touch() end
 return amount
end
return C
