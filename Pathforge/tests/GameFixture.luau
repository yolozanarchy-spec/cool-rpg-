local Game=require('../src/ServerScriptService/Services/GameService')
local Fixture={}
function Fixture.new(owner,options)
 local g=Game.new(owner,options);assert(g:action(owner,"buildMode",{active=true}));return g
end
return Fixture
