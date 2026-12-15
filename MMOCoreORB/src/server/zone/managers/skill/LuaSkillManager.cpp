#include "SkillManager.h"
#include "LuaSkillManager.h"

const char LuaSkillManager::className[] = "LuaSkillManager";

Luna<LuaSkillManager>::RegType LuaSkillManager::Register[] = {
		{ "fulfillsSkillPrerequisitesAndXp", &LuaSkillManager::fulfillsSkillPrerequisitesAndXp },
		{ "fulfillsSkillPrerequisites", &LuaSkillManager::fulfillsSkillPrerequisites },
		{ "getSkill", &LuaSkillManager::getSkill },
		{ "awardSkill", &LuaSkillManager::awardSkill },
		{ "canLearnSkill", &LuaSkillManager::canLearnSkill },
		{ 0, 0 }
};

LuaSkillManager::LuaSkillManager(lua_State* L) {
	realObject = SkillManager::instance();
}

LuaSkillManager::~LuaSkillManager() {
}

int LuaSkillManager::fulfillsSkillPrerequisitesAndXp(lua_State* L) {
	if (lua_gettop(L) - 1 < 2) {
		Logger::console.error("incorrect number of arguments for LuaSkillManager::fulfillsSkillPrerequisitesAndXp");
		return 0;
	}

	CreatureObject* player = (CreatureObject*) lua_touserdata(L, 2);
	String skillName = lua_tostring(L, 3);

	lua_pushboolean(L, realObject->fulfillsSkillPrerequisitesAndXp(skillName, player));

	return 1;
}

int LuaSkillManager::fulfillsSkillPrerequisites(lua_State* L) {
	if (lua_gettop(L) - 1 < 2) {
		Logger::console.error("incorrect number of arguments for LuaSkillManager::fulfillsSkillPrerequisites");
		return 0;
	}

	CreatureObject* player = (CreatureObject*) lua_touserdata(L, 2);
	String skillName = lua_tostring(L, 3);

	lua_pushboolean(L, realObject->fulfillsSkillPrerequisites(skillName, player));

	return 1;
}

int LuaSkillManager::getSkill(lua_State* L) {
	if (lua_gettop(L) - 1 < 1) {
		Logger::console.error("incorrect number of arguments for LuaSkillManager::getSkill");
		return 0;
	}

	String skillName = lua_tostring(L, 2);
	Skill* skill = realObject->getSkill(skillName);

	if (skill == nullptr) {
		lua_pushnil(L);
	} else {
		lua_pushlightuserdata(L, skill);
	}

	return 1;
}

int LuaSkillManager::awardSkill(lua_State* L) {
	if (lua_gettop(L) - 1 < 2) {
		Logger::console.error("incorrect number of arguments for LuaSkillManager::awardSkill");
		return 0;
	}

	CreatureObject* player = (CreatureObject*) lua_touserdata(L, 2);
	String skillName = lua_tostring(L, 3);

	lua_pushboolean(L, realObject->awardSkill(skillName, player));

	return 1;
}

int LuaSkillManager::canLearnSkill(lua_State* L) {
	int argCount = lua_gettop(L) - 1;

	if (argCount < 2 || argCount > 3) {
		Logger::console.error("incorrect number of arguments for LuaSkillManager::canLearnSkill");
		return 0;
	}

	CreatureObject* player = (CreatureObject*) lua_touserdata(L, 2);
	String skillName = lua_tostring(L, 3);
	bool noXpRequired = false;

	if (argCount == 3) {
		noXpRequired = lua_toboolean(L, 4);
	}

	lua_pushboolean(L, realObject->canLearnSkill(skillName, player, noXpRequired));

	return 1;
}
