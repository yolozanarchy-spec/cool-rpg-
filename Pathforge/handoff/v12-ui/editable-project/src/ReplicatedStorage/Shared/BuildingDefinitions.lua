-- Supplies are match structures, separate from collectible tower units.
return {
 Order={"Wall","Gate","Spikes","Teleporter","Road"},
 Types={
 Wall={Cost=25,Limit=80,Blocking=true,Description="Blocks both armies. Supports a protected tower."},
 Gate={Cost=60,Limit=12,Blocking=true,Description="Allied troops pass through; enemies must route around. Cannot support a tower."},
 Spikes={Cost=80,Limit=12,Damage=10,Cooldown=.8,Description="Walkable trap. Damages enemies on it every 0.8 game seconds."},
 Teleporter={Cost=120,Limit=8,Cooldown=3,Description="Place two endpoints to link them. Royal troops use the pair as a shortcut."},
 Road={Cost=15,Limit=30,Speed=1.3,Description="Walkable road. Royal troops move 30% faster on it."},
 },
}
