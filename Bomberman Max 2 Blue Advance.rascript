// Bomberman Max 2: Blue Advance
// #ID = 5984

// $0021EC: [8-Bits] Game State
//          0x00 = Logos
//          0x01 = Intro Sequence 1
//          0x02 = Intro Sequence 2
//          0x03 = Main Menu
//          0x04 = Battle Menu
//          0x05 = Pitch Menu
//          0x06 = Zone/Stage Select
//          0x07 = In-Stage
//          0x08 = Ending
//          0x0b = Minigame
function GameState() => byte(0x0021EC)

// $002248: [8-Bits] Screen State
//          0x0e = Merge Screen
//          0x13 = Selecting Players
//          0x15 = Selecting Charabom
//          0x16 = Enemy Selecting
//          0x17 = Vs Screen
//          0x18 = Pick Tactic Screen
//          0x19 = Choosing Tactic
//          0x29 = Extra Minigames
//          0x1a = Battle Ongoing
//          0x1b = Results Screen

function ScreenState() => byte(0x002248)

// $00DCA0: [8-Bits] KameKing Unlocked
//          0x00 = Not Unlocked
//          0x01 = Unlocked
function KameKingUnlocked() => byte(0x00DCA0)

// True on the frame one of the given boss stage "Cleared" flags goes 0 -> 1
function BossFlagSet(flags) => any_of(flags, f => prev(byte(f)) == 0x00 && byte(f) == 0x01)

// $002322: [8-Bits] Damage Animation
//          0x00 = Idle
//          0x01+ = Damaged
function DamageAnimation() => byte(0x002322)

function JumpRace() => GameState() == 0x07 && ScreenState() == 0x29 && Minigame() == 0x03
function JumpRaceStarted() => JumpRace() && (prev(ScreenState()) != 0x29 || prev(Minigame()) != 0x03)
function Damaged() => DamageAnimation() != 0x00
function BattleDefeatScreen() => GameState() == 0x04 && ScreenState() == 0x1b && BattleModeResults() == 0x02

// $008090: [8-Bits] Player Charabom List
function PlayerCharabom() => byte(0x008090)

//stages 1-2 to 1-19 not cleared 1-1 is pre-cleared with save
function Zone1Fresh() => all_of(
    [0x00DA13, 0x00DA15, 0x00DA17, 0x00DA19, 0x00DA1B, 0x00DA1D, 0x00DA1F, 0x00DA21, 0x00DA23,
     0x00DA25, 0x00DA27, 0x00DA29, 0x00DA2B, 0x00DA2D, 0x00DA2F, 0x00DA31, 0x00DA33, 0x00DA35],
    f => byte(f) == 0x00)
    
// Boss stage "Cleared" flags some set now, none set on the previous frame
function BossFlagsSetNow(flags) => sum_of(flags, f => byte(f)) > 0
function BossFlagsClearBefore(flags) => sum_of(flags, f => prev(byte(f))) == 0
GardenBossFlags = [0x00DA31, 0x00DA33, 0x00DA35]

function StageClearedFlag(zone, stage) => byte(0x00da11 + (zone - 1) * 0x30 + (stage - 1) * 0x02)


// $00DA00: [8-Bits] Zone 1 First-Clear Flag
//          Zones 2-5 use $00DA01-$00DA04
//          0x00 = First stage not cleared yet
//          0x01 = First stage cleared
function FirstClearFlag(zone) => byte(0x00da00 + zone - 1)

function ZoneClearedNow(zone, stage_count) =>
    GameState() == 0x07 &&
    FirstClearFlag(zone) == 1 &&
    all_of(range(2, stage_count), stage => StageClearedFlag(zone, stage) == 1) &&
    (prev(FirstClearFlag(zone)) == 0
        || any_of(range(2, stage_count), stage => prev(StageClearedFlag(zone, stage)) == 0))

GardenStages   = 19
LibraryStages  = 19
DiningStages   = 19
ToolshopStages = 19
LabStages      = 24

// Zone 2 to 5 first-stage persistent flag (DA01-DA04) and every later stage "Cleared" flag are 0
function ZoneFresh(persistentFlag, stageFlags) => byte(persistentFlag) == 0x00 && all_of(stageFlags, f => byte(f) == 0x00)

LibraryBossFlags  = [0x00DA61, 0x00DA63, 0x00DA65]
DiningBossFlags   = [0x00DA91, 0x00DA93, 0x00DA95]
ToolshopBossFlags = [0x00DAC1, 0x00DAC3, 0x00DAC5]
LabBossFlags      = [0x00DAFB, 0x00DAFD, 0x00DAFF]

LibraryStageFlags = [0x00DA43, 0x00DA45, 0x00DA47, 0x00DA49, 0x00DA4B, 0x00DA4D, 0x00DA4F, 0x00DA51, 0x00DA53,
                     0x00DA55, 0x00DA57, 0x00DA59, 0x00DA5B, 0x00DA5D, 0x00DA5F, 0x00DA61, 0x00DA63, 0x00DA65]
DiningStageFlags  = [0x00DA73, 0x00DA75, 0x00DA77, 0x00DA79, 0x00DA7B, 0x00DA7D, 0x00DA7F, 0x00DA81, 0x00DA83,
                     0x00DA85, 0x00DA87, 0x00DA89, 0x00DA8B, 0x00DA8D, 0x00DA8F, 0x00DA91, 0x00DA93, 0x00DA95]
ToolshopStageFlags = [0x00DAA3, 0x00DAA5, 0x00DAA7, 0x00DAA9, 0x00DAAB, 0x00DAAD, 0x00DAAF, 0x00DAB1, 0x00DAB3,
                      0x00DAB5, 0x00DAB7, 0x00DAB9, 0x00DABB, 0x00DABD, 0x00DABF, 0x00DAC1, 0x00DAC3, 0x00DAC5]
LabStageFlags     = [0x00DAD3, 0x00DAD5, 0x00DAD7, 0x00DAD9, 0x00DADB, 0x00DADD, 0x00DADF, 0x00DAE1, 0x00DAE3,
                     0x00DAE5, 0x00DAE7, 0x00DAE9, 0x00DAEB, 0x00DAED, 0x00DAEF, 0x00DAF1, 0x00DAF3, 0x00DAF5,
                     0x00DAF7, 0x00DAF9, 0x00DAFB, 0x00DAFD, 0x00DAFF]

// $008091: [8-Bits] Enemy Charabom List
//          Same IDs as the Player Charabom List
function EnemyCharabom() => byte(0x008091)

StageCharaboms = [
    0x0a, // Pommy (1-1)
    0x05, // Sibaloon (1-5)
    0x01, // Ceedrun (2-6)
    0x10, // Rhinon (2-7)
    0x0c, // Animal Pommy (3-2)
    0x07, // Kai-man (3-3)
    0x03, // Pteradon (4-5)
    0x12, // ToughGuy (4-6)
    0x09, // Anglar (5-2)
    0x0e  // Beast Pommy (5-3)
]

function StageCharabomsFound() {
    found = 0
    for id in StageCharaboms {
        found = found + CharabomUnlocked(id)
    }
    return found
}

function CharabomUnlocked(id) => byte(0x00db00 + id * 0x10)
//10 single-type, 6 dual-type (merge) and KameKing (Jump Rope)
BlueCharabomIds = [0x01, 0x03, 0x05, 0x07, 0x09, 0x0a, 0x0c, 0x0e, 0x10, 0x12, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x1a]

function StageCharabomsDelta() {
    delta = 0
    for id in StageCharaboms {
        delta = delta + CharabomUnlocked(id) - prev(CharabomUnlocked(id))
    }
    return delta
}

function StageCharabomJustFound() =>
    GameState() == 0x07 &&
    StageCharabomsDelta() == 1
    
function SoloCharabomsFound() {
    found = 0
    for id in SoloCharabomIds {
        found = found + CharabomUnlocked(id)
    }
    return found
}

function PrevSoloCharabomsFound() {
    found = 0
    for id in SoloCharabomIds {
        found = found + prev(CharabomUnlocked(id))
    }
    return found
}                    

FireSingles    = [0x01, 0x03]        // Ceedrun, Pteradon
WaterSingles   = [0x05, 0x07, 0x09]  // Sibaloon, Kai-man, Anglar
ThunderSingles = [0x0a, 0x0c, 0x0e]  // Pommy, Animal Pommy, Beast Pommy
GroundSingles  = [0x10, 0x12]        // Rhinon, ToughGuy

function IsOneOf(charabom, ids) => any_of(ids, id => charabom == id)

// Both sides must be single-type. Fire > Ground > Thunder > Water > Fire
function ElementAdvantage(attacker, defender) =>
       (IsOneOf(attacker, FireSingles)    && IsOneOf(defender, GroundSingles))
    || (IsOneOf(attacker, WaterSingles)   && IsOneOf(defender, FireSingles))
    || (IsOneOf(attacker, ThunderSingles) && IsOneOf(defender, WaterSingles))
    || (IsOneOf(attacker, GroundSingles)  && IsOneOf(defender, ThunderSingles))

// $00807C: [8-Bits] Tactic List
//          0x00 = First Move
//          0x01 = Raid/Guard
//          0x02 = Get Wild!
//          0x03 = Skillfully
//          0x04 = Defensive
//          0x05 = Supremacy
function TacticList() => byte(0x00807c)

function TacticUsed(tactic) => GameState() == 0x04 && ScreenState() == 0x1a && TacticList() == tactic

// $00BA04: [8-Bits] Balloms Enemies Killed (Full of Balloms)
function BalloomsKilled() => byte(0x00BA04)

// $010098: [8-Bits] Lives Count
//          0x00 = Game Over
//          0x04 = 3 lives
//          0x06 = 5 lives
function LivesCount() => byte(0x010098)

function StageClearedNow() =>
    GameState() == 0x07
    && prev(PortalGates()) == 0x02
    && PortalGates() == 0x03
    
function PortalGates() => byte(0x00AB85)


// $0022DC: [8-Bits] Block Kick Timer
//          0x1E = Starts at 30 seconds and counts down
function BlockKickTimer() => byte(0x0022DC)

function BlockKick() => GameState() == 0x07 && ScreenState() == 0x29 && Minigame() == 0x04

function FullOfBalloms() => GameState() == 0x07 && ScreenState() == 0x29 && Minigame() == 0x01
function LifeGained() => LivesCount() == prev(LivesCount()) + 1
function BalloomsWrapped() => BalloomsKilled() < prev(BalloomsKilled())

// $0104EC: [8-Bits] Hop Scotch Minigame Jump Circles
//          0x32 = 50 Jumps (Perfect)
//          Every 10 Jumps = 1 Item
//          Not reset after the minigame, only when entering the minigame door again
function HopScotchJumpCircles() => byte(0x0104EC)

// $0055A8: [16-Bits] Stage Timer
//          0x3840 = 4:00 (Stage Start)
//          0x0000 = Game Over
function StageTimer() => word(0x0055a8)

// $00DA11: [8-Bits] Stage Cleared Flags
//          Stage 1-1 = 0x00DA11, Stage 2-1 = 0x00DA41
function CurrentStageCleared() => byte(0x00da11 + Zones() * 0x30 + CurrentStage() * 0x02)

// $00DB02: [8-Bits] Charabom Level
//          Table of 30 slots, 0x10 bytes apart (Dorako = slot 0, Elemouse = slot 29)
//          0x3c = Level 60
function CharabomLevel(slot) => byte(0x00db02 + slot * 0x10)

SoloCharabomIds = [0x01, 0x03, 0x05, 0x07, 0x09, 0x0a, 0x0c, 0x0e, 0x10, 0x12,
                   0x14, 0x15, 0x16, 0x17, 0x18,
                   0x1a]

// $0081CC: [8-Bits] Rope Jump Count & Hop Scotch Timer
//          0x28 = 40 Seconds (Hop Scotch start)
//          0x0a = 10 Seconds
//          0x00 = Time Over (Hop Scotch)
//          0x63 = 99 Jumps
//          0x64 = 100 Jumps (unlocks KameKing)
function RopeJumpCount() => byte(0x0081CC)
function HopScotchTimer() => byte(0x0081CC)

// $008051: [8-Bits] Bomb Count
function BombCount() => byte(0x008051)

// $008053: [8-Bits] Fire Count
function FireCount() => byte(0x008053)

// $008184: [8-Bits] Find & Keep' Items Found
//          0x00 = 0 Items Found
//          0x01 = 1 Item Found
//          0x02 = 2 Items Found
//          0x03 = 3 Items Found
//          0x04 = 4 Items Found
//          0x05 = 5 Items Found
//          0x06 = 6 Items Found
function FindKeepItems() => byte(0x008184)

// $00BA18: [8-Bits] Minigame
//          0x00 = No Minigame
//          0x01 = Jump the Jump Rope! | Full of Balloms
//          0x02 = Bomb Kick Target Game! | Pierce Attack!
//          0x03 = Hop Scotch! | Jump Race
//          0x04 = Find & Keep'! | Block Kick
function Minigame() => byte(0x00BA18)

function PierceAttack() => ScreenState() == 0x29 && GameState() == 0x07 && Minigame() == 0x02

function BattleVictoryScreen() => GameState() == 0x04 && ScreenState() == 0x1b && BattleModeResults() == 0x01

function BattleWon() => BattleVictoryScreen() && (prev(ScreenState()) != 0x1b || prev(BattleModeResults()) != 0x01)

// $00819C: [8-Bits] Bomb Kick Minigame Animation
//          0x00 = Idle
//          0x01 = Kicking Bomb
//          0x02 = Happy
//          0x03 = Sad
function BombKickAnimation() => byte(0x00819C)

CharabomLookup = {
    0: "Dorako",
    1: "Ceedrun",
    2: "TwinDrag",
    3: "Pteradon",
    4: "Stegodon",
    5: "Sibaloon",
    6: "Sharkun",
    7: "Kai-man",
    8: "Seapony",
    9: "Anglar",
    10: "Pommy",
    11: "Claw  Pommy",
    12: "Animal  Pommy",
    13: "Hen  Pommy",
    14: "Beast  Pommy",
    15: "Elephan",
    16: "Rhinon",
    17: "Youno",
    18: "ToughGuy",
    19: "Big  Ox",
    20: "Shargon",
    21: "Dragon  Pommy",
    22: "Fangs  Pommy",
    23: "Sparkun",
    24: "Rhinaus",
    25: "Elefandon",
    26: "KameKing",
    27: "Thunder  Liger",
    28: "Fly  Shark",
    29: "Elemouse"
}

// $008224: [8-Bits] Battle Mode Results
//          0x00 = Selecting Charabom
//          0x01 = Victory
//          0x02 = Defeat
function BattleModeResults() => byte(0x008224)

// $00DE78: [8-bit] Zones
//          
//          0x00 = Zone 1
//          0x01 = Zone 2
//          0x02 = Zone 3
//          0x03 = Zone 4
//          0x04 = Zone 5
function Zones() => byte(0x00DE78)

LivesLookup = {
    0: "Game  Over",
    1: "0",
    2: "1",
    3: "2",
    4: "3",
    5: "4",
    6: "5",
    7: "6",
    8: "7",
    9: "8",
    10: "9",
}

// $01009C: [8-Bits] Current Stage
function CurrentStage() => byte(0x01009C)

RideLookup = { 0: "" }
for id in CharabomLookup {
    RideLookup[id + 1] = " • 🐾 " + CharabomLookup[id]
}

rich_presence_conditional_display(ScreenState() == 0x29, "🎪 Playing bonus games")

rich_presence_conditional_display(GameState() == 0x0b, "🎪 Playing minigames")

rich_presence_conditional_display(GameState() == 0x07, "🎮 Clearing Stage {0}-{1} • 💣 {2} • 🔥 {3} • 🛼 {4} • ❤️ {5} {6}",
    rich_presence_value("Zone", Zones() + 1),
    rich_presence_value("Stage", CurrentStage() + 1),
    rich_presence_value("Bombs", BombCount()),
    rich_presence_value("Fire", FireCount()),
    rich_presence_value("Boots", byte(0x00804D)),             // $00804D: Boots Count
    rich_presence_lookup("Lives", LivesCount(), LivesLookup),
    rich_presence_lookup("Ride", byte(0x008063), RideLookup)  // $008063: Charaboms
)

rich_presence_conditional_display(GameState() == 0x06, "🗺️ Choosing stage")

rich_presence_conditional_display(GameState() == 0x05, "🎯 In the pitch menu")

rich_presence_conditional_display(ScreenState() >= 0x15 && ScreenState() <= 0x17, "⚔️ Selecting charabom for battle!")

rich_presence_conditional_display(ScreenState() >= 0x18 && ScreenState() <= 0x19, "⚔️ Choosing tactic for battle!")

rich_presence_conditional_display(ScreenState() == 0x1a, "👤 {0} VS. 👾 {1}",
    rich_presence_lookup("Charabom", PlayerCharabom(), CharabomLookup),
    rich_presence_lookup("Charabom", EnemyCharabom(), CharabomLookup)
)

rich_presence_conditional_display(BattleModeResults() == 0x01, "🏆 Player has won the battle!")

rich_presence_conditional_display(BattleModeResults() == 0x02, "💀 Opponent was victorious!")

rich_presence_conditional_display(GameState() == 0x04, "⚔️ In the battle menu")

rich_presence_conditional_display(GameState() == 0x03, "🧭 In the main menu")

rich_presence_conditional_display(GameState() == 0x01 || GameState() == 0x02, "🎬 Watching the intro sequence")

rich_presence_conditional_display(GameState() == 0x00, "🎬 Watching the logos")

rich_presence_display("🎮 Playing Bomberman Max 2: Blue Advance")

//LEADERBOARDS

leaderboard(
    id = 165226,
    title = "Fastest Zone 1 Clear",
    description = "Fastest time from the beginning of Zone 1 to the first boss defeat",
    start = GameState() == 0x07 && prev(GameState()) != 0x07 && Zones() == 0x00 && CurrentStage() == 0x00 && byte(0x00DA00) == 0x01 && byte(0x00DA11) == 0x01 && byte(0x00DA13) == 0x00,
    cancel = GameState() == 0x01 || GameState() == 0x02 || GameState() == 0x03 || GameState() == 0x00,
    submit = byte(0x00DA31) == 0x01 && prev(byte(0x00DA31) == 0x00) || byte(0x00DA33) == 0x01 && prev(byte(0x00DA33) == 0x00) || byte(0x00DA35) == 0x01 && prev(byte(0x00DA35) == 0x00),
    value = always_true(),
    format = "FRAMES",
    lower_is_better = true
)

leaderboard(
    id = 165227,
    title = "Fastest Zone 2 Clear",
    description = "Fastest time from the beginning of Zone 2 to the second boss defeat",
    start = GameState() == 0x07 && prev(Zones() == 0x00) && Zones() == 0x01 && CurrentStage() == 0x00 && byte(0x00DA01) == 0x00,
    cancel = GameState() == 0x01 || GameState() == 0x02 || GameState() == 0x03 || GameState() == 0x00,
    submit = byte(0x00DA61) == 0x01 && prev(byte(0x00DA61) == 0x00) || byte(0x00DA63) == 0x01 && prev(byte(0x00DA63) == 0x00) || byte(0x00DA65) == 0x01 && prev(byte(0x00DA65) == 0x00),
    value = always_true(),
    format = "FRAMES",
    lower_is_better = true
)

leaderboard(
    id = 165228,
    title = "Fastest Zone 3 Clear",
    description = "Fastest time from the beginning of Zone 3 to the third boss defeat",
    start = GameState() == 0x07 && prev(Zones() == 0x01) && Zones() == 0x02 && CurrentStage() == 0x00 && byte(0x00DA02) == 0x00,
    cancel = GameState() == 0x01 || GameState() == 0x02 || GameState() == 0x03 || GameState() == 0x00,
    submit = byte(0x00DA91) == 0x01 && prev(byte(0x00DA91) == 0x00) || byte(0x00DA93) == 0x01 && prev(byte(0x00DA93) == 0x00) || byte(0x00DA95) == 0x01 && prev(byte(0x00DA95) == 0x00),
    value = always_true(),
    format = "FRAMES",
    lower_is_better = true
)

leaderboard(
    id = 165229,
    title = "Fastest Zone 4 Clear",
    description = "Fastest time from the beginning of Zone 4 to the fourth boss defeat",
    start = GameState() == 0x07 && prev(Zones() == 0x02) && Zones() == 0x03 && CurrentStage() == 0x00 && byte(0x00DA03) == 0x00,
    cancel = GameState() == 0x01 || GameState() == 0x02 || GameState() == 0x03 || GameState() == 0x00,
    submit = byte(0x00DAC1) == 0x01 && prev(byte(0x00DAC1) == 0x00) || byte(0x00DAC3) == 0x01 && prev(byte(0x00DAC3) == 0x00) || byte(0x00DAC5) == 0x01 && prev(byte(0x00DAC5) == 0x00),
    value = always_true(),
    format = "FRAMES",
    lower_is_better = true
)

leaderboard(
    id = 165230,
    title = "Fastest Zone 5 Clear",
    description = "Fastest time from the beginning of Zone 5 to the fifth boss defeat",
    start = GameState() == 0x07 && prev(Zones() == 0x03) && Zones() == 0x04 && CurrentStage() == 0x00 && byte(0x00DA04) == 0x00,
    cancel = GameState() == 0x01 || GameState() == 0x02 || GameState() == 0x03 || GameState() == 0x00,
    submit = byte(0x00DAFB) == 0x01 && prev(byte(0x00DAFB) == 0x00) || byte(0x00DAFD) == 0x01 && prev(byte(0x00DAFD) == 0x00) || byte(0x00DAFF) == 0x01 && prev(byte(0x00DAFF) == 0x00),
    value = always_true(),
    format = "FRAMES",
    lower_is_better = true
)


//ACHIEVEMENTS

achievement(
    id = 660670,
    badge = "758228",
    title = "Garden Pest Control",
    description = "Defeat Oodrey, the Garden boss in Zone 1",
    points = 5,
    type = "progression",
    trigger = GameState() == 0x07
        && Zones() == 0x00
        && BossFlagSet([0x00DA31, 0x00DA33, 0x00DA35])
)

achievement(
    id = 660671,
    badge = "758229",
    title = "Overdue Return",
    description = "Defeat Imiderth, the Library boss in Zone 2",
    points = 5,
    type = "progression",
    trigger = GameState() == 0x07
        && Zones() == 0x01
        && BossFlagSet([0x00DA61, 0x00DA63, 0x00DA65])
)

achievement(
    id = 660672,
    badge = "758230",
    title = "Dinner Is Served",
    description = "Defeat Oven Range, the Dining boss in Zone 3",
    points = 5,
    type = "progression",
    trigger = GameState() == 0x07
        && Zones() == 0x02
        && BossFlagSet([0x00DA91, 0x00DA93, 0x00DA95])
)

achievement(
    id = 660673,
    badge = "758231",
    title = "Tool Time's Over",
    description = "Defeat Kombine3, the Toolshop boss in Zone 4",
    points = 5,
    type = "progression",
    trigger = GameState() == 0x07
        && Zones() == 0x03
        && BossFlagSet([0x00DAC1, 0x00DAC3, 0x00DAC5])
)

achievement(
    id = 660674,
    badge = "758232",
    title = "Lab Shutdown",
    description = "Defeat Mad Brain, the final boss in Zone 5",
    points = 10,
    type = "win_condition",
    trigger = GameState() == 0x07
        && Zones() == 0x04
        && BossFlagSet([0x00DAFB, 0x00DAFD, 0x00DAFF])
)

achievement(
    id = 660675,
    badge = "758233",
    title = "Bloom and Doom",
    description = "Complete all stages in the Garden Zone",
    points = 5,
    trigger = ZoneClearedNow(1, GardenStages)
)

achievement(
    id = 660676,
    badge = "758234",
    title = "Read Between the Blasts",
    description = "Complete all stages in the Library Zone",
    points = 5,
    trigger = ZoneClearedNow(2, LibraryStages)
)

achievement(
    id = 660677,
    badge = "758235",
    title = "Bomb Appétit",
    description = "Complete all stages in the Dining Zone",
    points = 5,
    trigger = ZoneClearedNow(3, DiningStages)
)

achievement(
    id = 660678,
    badge = "758236",
    title = "Blown to Bolts",
    description = "Complete all stages in the Toolshop Zone",
    points = 5,
    trigger = ZoneClearedNow(4, ToolshopStages)
)

achievement(
    id = 660679,
    badge = "758237",
    title = "Volatile Results",
    description = "Complete all stages in the Lab Zone",
    points = 5,
    trigger = ZoneClearedNow(5, LabStages)
)

achievement(
    id = 660702,
    badge = "758252",
    title = "Small Spark",
    description = "Clear a stage while carrying the minimum amount of bomb and fire power",
    points = 1,
    trigger = StageClearedNow()
        && FireCount() == 0x01
        && BombCount() == 0x01
)

achievement(
    id = 660703,
    badge = "758253",
    title = "Full Blast",
    description = "Clear a stage while carrying the maximum amount of bomb and fire power",
    points = 2,
    trigger = StageClearedNow()
        && FireCount() == 0x04
        && BombCount() == 0x04
)

achievement(
    id = 660704,
    badge = "758254",
    title = "Glass Cannon",
    description = "Clear a stage with maximum fire power and the minimum bomb count",
    points = 3,
    trigger = StageClearedNow()
        && FireCount() == 0x04
        && BombCount() == 0x01
)

achievement(
    id = 660680,
    badge = "758257",
    title = "Battle Rookie",
    description = "Win five battles in Battle Mode using any Charabom in a single session",
    points = 3,
    trigger = measured(tally(5, BattleWon()), when = GameState() == 0x04)
    && never(GameState() == 0x00)
)

achievement(
    id = 660681,
    badge = "758244",
    title = "Mystery Jumper",
    description = "Jump 100 times and obtain the mysterious prize in the Jump the Jump Rope minigame",
    points = 10,
    trigger = GameState() == 0x0b
        && Minigame() == 0x01
        && prev(KameKingUnlocked()) == 0x00
        && trigger_when(KameKingUnlocked() == 0x01)
        && trigger_when(RopeJumpCount() == 0x64)
)

achievement(
    id = 660682,
    badge = "758243",
    title = "Master Explorer",
    description = "Find all ten Charaboms scattered across the zones",
    points = 5,
    trigger = measured(StageCharabomsFound() == 10, when = StageCharabomJustFound())
)

achievement(
    id = 660683,
    badge = "758262",
    title = "Charabom Collector", type = "missable",
    description = "Obtain all 16 Charaboms available without trading. Choose your merges carefully!",
    points = 10,
    trigger = SoloCharabomsFound() == 16
        && PrevSoloCharabomsFound() == 15
        && any_of([0x04, 0x07, 0x0b], state => GameState() == state)
)

achievement(
    id = 660684,
    badge = "758263",
    title = "Fully Evolved",
    description = "Level up any Charabom until it reaches Level 60",
    points = 25,
    trigger = any_of(BlueCharabomIds, slot =>
        prev(CharabomLevel(slot)) == 0x3b
        && CharabomLevel(slot) == 0x3c
    )
)

achievement(
    id = 660685,
    badge = "758255",
    title = "Mission Complete",
    description = "Achieve an area clear rate of 80% or higher and unlock the good ending",
    points = 10,
    trigger = GameState() == 0x08
        && prev(GameState()) != 0x08
        && word(0x00802C) >= 0x50
)

achievement(
    id = 660688,
    badge = "758238",
    title = "Thornless Triumph", type = "missable",
    description = "In a single session, start the Garden Zone and defeat its boss without losing a life",
    points = 10,
    trigger = once(GameState() >= 0x06 && GameState() <= 0x07 && Zones() == 0x00 && FirstClearFlag(1) == 0x01 && Zone1Fresh())
        && disable_when(Zones() == 0x00 && LivesCount() < prev(LivesCount()), until = GameState() <= 0x03)
        && never(Zones() != 0x00)
        && never(GameState() <= 0x03)
        && trigger_when(GameState() == 0x07)
        && trigger_when(BossFlagsSetNow(GardenBossFlags))
        && trigger_when(BossFlagsClearBefore(GardenBossFlags))
)

achievement(
    id = 660686,
    badge = "758239",
    title = "Silent Victory", type = "missable",
    description = "In a single session, start the Library Zone and defeat its boss without losing a life",
    points = 10,
    trigger = once(GameState() >= 0x06 && GameState() <= 0x07 && Zones() == 0x01 && ZoneFresh(0x00DA01, LibraryStageFlags))
        && disable_when(Zones() == 0x01 && LivesCount() < prev(LivesCount()), until = GameState() <= 0x03)
        && never(Zones() != 0x01)
        && never(GameState() <= 0x03)
        && trigger_when(GameState() == 0x07)
        && trigger_when(BossFlagsSetNow(LibraryBossFlags))
        && trigger_when(BossFlagsClearBefore(LibraryBossFlags))
)

achievement(
    id = 660687,
    badge = "758240",
    title = "Clean Plate Club", type = "missable",
    description = "In a single session, start the Dining Zone and defeat its boss without losing a life",
    points = 10,
    trigger = once(GameState() >= 0x06 && GameState() <= 0x07 && Zones() == 0x02 && ZoneFresh(0x00DA02, DiningStageFlags))
        && disable_when(Zones() == 0x02 && LivesCount() < prev(LivesCount()), until = GameState() <= 0x03)
        && never(Zones() != 0x02)
        && never(GameState() <= 0x03)
        && trigger_when(GameState() == 0x07)
        && trigger_when(BossFlagsSetNow(DiningBossFlags))
        && trigger_when(BossFlagsClearBefore(DiningBossFlags))
)

achievement(
    id = 660689,
    badge = "758241",
    title = "Unscathed and Unbolted", type = "missable",
    description = "In a single session, start the Toolshop Zone and defeat its boss without losing a life",
    points = 10,
    trigger = once(GameState() >= 0x06 && GameState() <= 0x07 && Zones() == 0x03 && ZoneFresh(0x00DA03, ToolshopStageFlags))
        && disable_when(Zones() == 0x03 && LivesCount() < prev(LivesCount()), until = GameState() <= 0x03)
        && never(Zones() != 0x03)
        && never(GameState() <= 0x03)
        && trigger_when(GameState() == 0x07)
        && trigger_when(BossFlagsSetNow(ToolshopBossFlags))
        && trigger_when(BossFlagsClearBefore(ToolshopBossFlags))
)

achievement(
    id = 660690,
    badge = "758242",
    title = "Flawless Experiment", type = "missable",
    description = "In a single session, start the Lab Zone and defeat its boss without losing a life",
    points = 25,
    trigger = once(GameState() >= 0x06 && GameState() <= 0x07 && Zones() == 0x04 && ZoneFresh(0x00DA04, LabStageFlags))
        && disable_when(Zones() == 0x04 && LivesCount() < prev(LivesCount()), until = GameState() <= 0x03)
        && never(Zones() != 0x04)
        && never(GameState() <= 0x03)
        && trigger_when(GameState() == 0x07)
        && trigger_when(BossFlagsSetNow(LabBossFlags))
        && trigger_when(BossFlagsClearBefore(LabBossFlags))
)

achievement(
    id = 660691,
    badge = "758245",
    title = "Picture Perfect",
    description = "Get all 6 items in the Find and Keep minigame",
    points = 5,
    trigger = GameState() == 0x0b
        && Minigame() == 0x04
        && trigger_when(FindKeepItems() == 0x06)
        && trigger_when(prev(FindKeepItems()) == 0x05)
)

achievement(
    id = 660692,
    badge = "758246",
    title = "Three for Three",
    description = "Get all 3 good items in the Bomb Kick minigame",
    points = 4,
    trigger = GameState() == 0x0b
        && Minigame() == 0x02
        && never(GameState() != 0x0b)
        && never(Minigame() != 0x02)
        && trigger_when(tally(4, BombKickAnimation() == 0x02 && prev(BombKickAnimation()) != 0x02))
)

achievement(
    id = 660693,
    badge = "758247",
    title = "Hop, Skip, and Win",
    description = "Get all 50 jumps in the Hop Scotch minigame with at least 10 seconds remaining",
    points = 5,
    trigger = GameState() == 0x0b
        && Minigame() == 0x03
        && HopScotchTimer() >= 0x0a
        && never(HopScotchJumpCircles() < prev(HopScotchJumpCircles()))
        && trigger_when(HopScotchJumpCircles() == 0x32)
        && trigger_when(tally(50, HopScotchJumpCircles() > prev(HopScotchJumpCircles())))
)

achievement(
    id = 660694,
    badge = "758248",
    title = "Balloom Sweep",
    description = "Destroy 40 Balloms in a single attempt at Full of Balloms",
    points = 4,
    trigger = FullOfBalloms() &&
              never(ScreenState() != 0x29) &&
              (measured(BalloomsKilled() >= 40, when = FullOfBalloms() && once(BalloomsKilled() > prev(BalloomsKilled()))) ||
               measured(BalloomsKilled() + 20 >= 40, when = FullOfBalloms() && once(once(BalloomsKilled() > prev(BalloomsKilled())) && BalloomsWrapped())) ||
               tally(2, once(BalloomsKilled() > prev(BalloomsKilled())) && BalloomsWrapped()))
)

achievement(
    id = 660695,
    badge = "758249",
    title = "Piercing Success",
    description = "Increase your life count in the Pierce Attack minigame",
    points = 4,
    trigger = PierceAttack() &&
              trigger_when(LifeGained())
)

achievement(
    id = 660696,
    badge = "758250",
    title = "Watch Your Step",
    description = "Increase your life count in Jump Race minigame without stepping on a damaged floor",
    points = 4,
    trigger = JumpRace() &&
              once(JumpRaceStarted()) &&
              never(Damaged()) &&
              never(ScreenState() != 0x29) &&
              trigger_when(LifeGained())
)

achievement(
    id = 660697,
    badge = "758251",
    title = "Quick Kicks",
    description = "Increase your life count in the Block Kick minigame while at least 25 seconds remain",
    points = 5,
    trigger = BlockKick() &&
              BlockKickTimer() >= 0x19 &&
              trigger_when(LifeGained())
)

achievement(
    id = 660698,
    badge = "758258",
    title = "Tactical Mastery",
    description = "Use three different tactics in a single battle and win in Battle Mode",
    points = 5,
    trigger = measured(tally_of(range(0, 5), 3, tactic => once(TacticUsed(tactic))))
    && BattleWon()
    && never(GameState() != 0x04)
    && never(ScreenState() == 0x17)
    // Defeat: reset right away
    && never(BattleDefeatScreen())
    // Victory: the first frame can still unlock, the second one clears the progress
    && never(repeated(2, BattleVictoryScreen()))
)

achievement(
    id = 660699,
    badge = "758259",
    title = "Elemental Edge",
    description = "Win a single-type Battle Mode matchup where you have the elemental advantage",
    points = 2,
    trigger = BattleWon()
    && ElementAdvantage(PlayerCharabom(), EnemyCharabom())
)

achievement(
    id = 660700,
    badge = "758260",
    title = "Defying Nature",
    description = "Win a single-type Battle Mode matchup where the enemy has the elemental advantage",
    points = 3,
    trigger = BattleWon()
    && ElementAdvantage(EnemyCharabom(), PlayerCharabom())
)

achievement(
    id = 660701,
    badge = "758261",
    title = "Mix and Match",
    description = "Merge two Charaboms to create a new one",
    points = 2,
    trigger = GameState() == 0x04
    && ScreenState() == 0x0e
    && any_of(range(0x14, 0x1d), id =>
        prev(CharabomUnlocked(id)) == 0x00
        && CharabomUnlocked(id) == 0x01
    )
)

achievement(
    id = 660705,
    badge = "758256",
    title = "No Time to Waste",
    description = "Clear a brand new stage before the game clock reaches 3:00",
    points = 5,
    type = "missable",
    trigger = prev(CurrentStageCleared()) == 0 &&
              CurrentStageCleared() == 1 &&
              StageTimer() >= 0x2a70 &&
              (Zones() != 0x00 || CurrentStage() != 0x00) &&
              // Last 3 stages of each zone are bosses: 17-19 (indexes 0x10+), Lab 22-24 (0x15+)
              (CurrentStage() < 0x10 || (Zones() == 0x04 && CurrentStage() < 0x15))
)
