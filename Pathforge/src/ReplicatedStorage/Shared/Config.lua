-- Central tuning. Distances in studs; cell coordinates are 1-based.
return {
 GridSize=40, CellSize=4, StartMoney=2000, BaseHealth=100, WallCost=25,
 WallHealth=1000, MaxWalls=80, MaxTowers=30, MinSeparation=12,
 WaveCount=20, PeacefulThreshold=0.5, DecisionCooldown=1.5,
 Tick=0.1, SnapshotInterval=0.35, SpawnInterval=0.9,
 SellFraction=0.7, RepairCostPerHP=0.2, WaveReward=150,
 MaxSummonsPerTower=12, MaxEnemies=250,
 XP={Damage=1, Income=1, Repair=1},
 Camera={Speed=65, MinZoom=45, MaxZoom=220, DefaultZoom=145},
 Controls={Forward="W",Back="S",Left="A",Right="D",Rotate="R",Cancel="Escape",TowerKeys={"One","Two","Three","Four","Five"},Wall="Six"},
}
