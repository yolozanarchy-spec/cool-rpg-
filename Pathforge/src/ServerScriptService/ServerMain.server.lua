-- One authoritative match per server; the first connected player defends.
local Players=game:GetService("Players");local RunService=game:GetService("RunService");local RS=game:GetService("ReplicatedStorage")
Players.CharacterAutoLoads=false
local remotes=RS:FindFirstChild("Remotes") or Instance.new("Folder");remotes.Name="Remotes";remotes.Parent=RS
local function remote(name) local r=remotes:FindFirstChild(name) or Instance.new("RemoteEvent");r.Name=name;r.Parent=remotes;return r end
local Action=remote("Action");local State=remote("State");local Feedback=remote("Feedback");local Effects=remote("Effects")
local Game=require(script.Parent.Services.GameService);local World=require(script.Parent.Services.WorldService)
local match=nil;local world=nil;local buckets={};local accumulator=0;local snapshotClock=0
local function join(player)
 if not match then match=Game.new(player.UserId);world=World.new(match);world:sync() end
 -- If a departed defender left spectators behind, ownership is handed over on leave below.
 buckets[player]={tokens=40,time=os.clock()}
end
Players.PlayerAdded:Connect(join);for _,p in ipairs(Players:GetPlayers()) do join(p) end
Players.PlayerRemoving:Connect(function(player)
 buckets[player]=nil
 if match and match.ownerID==player.UserId then
  local successor=nil;for _,p in ipairs(Players:GetPlayers()) do if p~=player then successor=p;break end end
  if successor then
   match.ownerID=successor.UserId
   for _,objects in ipairs({match.grid.towers,match.grid.walls}) do for _,obj in pairs(objects) do obj.owner=successor.UserId end end
  else match=nil;if world then world.root:Destroy();world=nil end end
 end
end)
Action.OnServerEvent:Connect(function(player,action,payload)
 if not match then return end
 local b=buckets[player];if not b then return end
 local now=os.clock();b.tokens=math.min(40,b.tokens+(now-b.time)*25);b.time=now
 if b.tokens<1 then return end;b.tokens-=1
 if type(payload)~="table" or type(action)~="string" or #action>24 then return end
 -- Flat, bounded payload. Client Instances, tables and extra fields never enter game state.
 local p={};for _,name in ipairs({"x","z","kind","side","stat","mode","rotation","wallOnly"}) do
  local v=payload[name]
  if type(v)=="string" then if #v<=32 then p[name]=v end
  elseif type(v)=="number" then if v==v and math.abs(v)<1e6 then p[name]=v end
  elseif type(v)=="boolean" then p[name]=v end
 end
 local ok,message=match:action(player.UserId,action,p)
 Feedback:FireClient(player,ok,message or (action=="place" and "Structure placed" or "Done"))
 snapshotClock=match.config.SnapshotInterval
end)
RunService.Heartbeat:Connect(function(dt)
 if not match then return end
 accumulator=math.min(accumulator+dt,.5);local steps=0
 while accumulator>=match.config.Tick and steps<5 do match:update(match.config.Tick);accumulator-=match.config.Tick;steps+=1 end
 if steps>0 or snapshotClock>=match.config.SnapshotInterval then world:sync() end;snapshotClock+=dt
 if snapshotClock>=match.config.SnapshotInterval then State:FireAllClients(match:snapshot());snapshotClock=0 end
 if #match.effects>0 then Effects:FireAllClients(match.effects);match.effects={} end
end)
