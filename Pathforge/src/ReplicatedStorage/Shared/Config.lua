-- Central tuning. Distances in studs; cell coordinates are 1-based.
return {
 PortalInterval=5,PortalWarning=12,MaxExtraPortals=4,
 BuildDuringWaves=true, MilestoneInterval=10, MilestoneOfferCount=3, AutoSkipDelay=3, MaxSpeed=5,
 GridSize=40, CellSize=4, StartMoney=2000, BaseHealth=100, WallCost=25,
 FreeWalls=25, WallHealth=1000, MaxWalls=80, MaxTowers=30, MinSeparation=12,
 WaveCount=20, PeacefulThreshold=0.5, DecisionCooldown=1.5,
 Tick=0.1, SnapshotInterval=0.35, SpawnInterval=0.9,
 SellFraction=0.7, RepairCostPerHP=0.2, WaveReward=150,
 MaxSummonsPerTower=12, MaxMarchingAllies=36, AllyFieldBudget=4, MaxEnemies=250,
 XP={Damage=1, Income=1, Repair=1},
 Player={WalkSpeed=16,SprintSpeed=24,InteractionRange=14,BuildRange=32},
 StationRange=20,InteractionRange=20,
 Stations={Blacksmith={x=6,z=44},Mining={x=20,z=44},CoreCharging={x=34,z=44}},
 PracticeMiniGames=false, -- Developer setting: allow station practice in preparation, with no rewards.
 MiniGames={Blacksmith={Position={x=6,z=44},Cooldown=60,Duration=20},Mining={Position={x=20,z=44},Cooldown=60,Duration=12},CoreCharging={Position={x=34,z=44},Cooldown=90,Duration=20}},
 ManualRepair={Rate=5,CostPerHP=.5,HeartbeatTimeout=.9},
 Rally={Bonus=.20,Duration=8,Radius=20,Cooldown=45},
 BuffCaps={Damage=.5,AttackSpeed=.5,Range=.5,Repair=.5,MovementSpeed=.5,Income=1,XP=1},
 Camera={Speed=65, MinZoom=45, MaxZoom=220, DefaultZoom=145},
 Controls={Forward="W",Back="S",Left="A",Right="D",Rotate="R",Cancel="Escape",TowerKeys={"One","Two","Three","Four","Five","Six"},Wall="Seven"},
}
