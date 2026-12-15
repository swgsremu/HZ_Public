--[[
	Squill Cave Safety Net
	-----------------------------------------------------------------
	The squill cave is a snapshot building with ~145 mountain squills
	spawned across 17+ cells. Players sometimes aggro a pack, run out
	of the cave, and the engine's leash code path (outdoor zone back
	into a specific cell via portal traversal) has a latent crash.

	This screenplay catches the symptom by preventing squills from
	being outdoors at all: when a squill exits the cave building,
	clear its combat state and teleport it back to the entrance cell.
	The squill's natural homeLocation is still its original spawn
	(somewhere deeper in the cave), so it will leash back internally
	via cell-to-cell pathing — bypassing the dangerous portal leash.

	Player exits are ignored (this is not a player-rescue screenplay).
	Mitigates the crash regardless of which exact null deref is
	triggering it.
--]]

SquillCaveSafetyNet = ScreenPlay:new {
	name = "SquillCaveSafetyNet",

	-- Known cell OID from tatooine_squill_cave.lua's spawn list. Used to
	-- discover the parent building at startup. Snapshot cell OIDs are
	-- stable across restarts.
	KNOWN_CAVE_CELL_ID = 7125560,

	-- Where to teleport runaway squills. Cell 7125560 is the entry
	-- chamber; coords picked to land safely on the floor inside it.
	RESCUE_CELL_ID = 7125560,
	RESCUE_X = 0,
	RESCUE_Z = -15,
	RESCUE_Y = -5,
}

registerScreenPlay("SquillCaveSafetyNet", true)

function SquillCaveSafetyNet:start()
	if not isZoneEnabled("tatooine") then return end

	-- Delay so snapshot loading is complete before we try to resolve
	-- the cell + building. 30s matches the pattern used elsewhere
	-- (Acklay arena init).
	createEvent(30 * 1000, "SquillCaveSafetyNet", "wireUp", nil, "")
end

function SquillCaveSafetyNet:wireUp(pObj, args)
	local pCell = getSceneObject(self.KNOWN_CAVE_CELL_ID)
	if pCell == nil then
		printf("SquillCaveSafetyNet: cell %d not found; not armed\n", self.KNOWN_CAVE_CELL_ID)
		return
	end

	local pBuilding = SceneObject(pCell):getParent()
	if pBuilding == nil then
		printf("SquillCaveSafetyNet: cell %d has no parent building; not armed\n", self.KNOWN_CAVE_CELL_ID)
		return
	end

	createObserver(EXITEDBUILDING, "SquillCaveSafetyNet", "onObjectExitedCave", pBuilding)
	printf("SquillCaveSafetyNet: armed on building %d\n", SceneObject(pBuilding):getObjectID())
end

function SquillCaveSafetyNet:onObjectExitedCave(pBuilding, pObject)
	if pObject == nil then return 0 end

	-- Ignore players exiting normally.
	if SceneObject(pObject):isPlayerCreature() then return 0 end

	-- Guard against non-AI scene objects (e.g. a vehicle a player is
	-- riding) — isPlayerCreature() returns false for vehicles, but
	-- they aren't AiAgents either, so the cast below would deref nil.
	if not SceneObject(pObject):isAiAgent() then return 0 end

	-- Only intervene on squills. The cave can be transited by quest
	-- mobs (hero of tatooine) or other social groups we shouldn't
	-- disturb.
	local socialGroup = AiAgent(pObject):getSocialGroup()
	if socialGroup ~= "squill" then return 0 end

	-- Drop combat first so any aggro chain unwinds cleanly, then
	-- teleport back inside the entrance cell. The squill's existing
	-- homeLocation (deeper in the cave) still applies; it will leash
	-- back to home via cell-to-cell pathing rather than across the
	-- outdoor-to-cell portal.
	CreatureObject(pObject):clearCombatState(1)

	SceneObject(pObject):switchZone("tatooine",
		self.RESCUE_X, self.RESCUE_Z, self.RESCUE_Y, self.RESCUE_CELL_ID)

	return 0
end
