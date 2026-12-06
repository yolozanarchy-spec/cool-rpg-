-- Equal-cost collections, not power rarities. Later batches cannot drop before implemented.
return {
 Slots=6,InventoryLimit=200,CrateCost=100,RecruitCost=100,ChartCost=75,
 Active={"Brawler","Sniper","Summoner","Banker","Engineer","Pyromancer","Cryomancer","Tesla","Artillery","King"},
 Catalogue={
  {id="Brawler",role="Melee / tank",mechanic="Armoured fists and frontline health",batch=0},
  {id="Sniper",role="Long range",mechanic="Critical precision shots and penetration",batch=0},
  {id="Summoner",role="Summoning",mechanic="Creates friendly sentinels",batch=0},
  {id="Banker",role="Economy",mechanic="Generates combat income",batch=0},
  {id="Engineer",role="Support",mechanic="Repairs nearby injured towers",batch=0},
  {id="Pyromancer",role="Area damage",mechanic="Area fire with nonstacking per-source burns",batch=1},
  {id="Cryomancer",role="Crowd control",mechanic="Chill stacks briefly freeze enemies",batch=1},
  {id="Tesla",role="Chain damage",mechanic="Lightning jumps between distinct targets",batch=1},
  {id="Artillery",role="Explosives",mechanic="Area shells with a minimum firing range",batch=1},
  {id="King",role="Core army",mechanic="Guards, Swordsmen and Archers march from the Core",batch=1},
  {id="Guardian",role="Defense",mechanic="Redirects damage from nearby ground towers",batch=2},
  {id="Necromancer",role="Summoning",mechanic="Raises allies from nearby defeated enemies",batch=2},
  {id="Alchemist",role="Debuff / support",mechanic="Weakens enemies with potions",batch=2},
  {id="Trapper",role="Path control",mechanic="Deploys a limited set of route traps",batch=3},
  {id="Chronomancer",role="Local time",mechanic="Tower haste and occasional enemy rewinds",batch=3},
  {id="Mimic",role="Adaptability",mechanic="Copies a nearby base role at reduced strength",batch=3},
 },
}
