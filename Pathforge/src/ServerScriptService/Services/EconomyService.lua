local E={}
function E.spend(game,amount)
 if type(amount)~="number" or amount<0 or amount~=amount or game.money<amount then return false end
 game.money-=amount;return true
end
function E.reward(game,amount) if amount>0 then game.money+=amount end end
return E
